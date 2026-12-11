// Tugboat ingest: the only way prompts, answers and artifacts get into Tugboat.
//
// The Claude Code hook on a builder's machine POSTs here with their Tugboat key.
// Nothing is broadcast unless the builder has gone live (on the site, or from the helper's ferry menu).
// Every text is scrubbed again here, because a filter that only runs on the
// builder's machine can be bypassed.
//
// Deploy with JWT checks off (the hook uses a Tugboat key, not a Supabase login):
//   supabase functions deploy ingest --no-verify-jwt
import { createClient } from 'npm:@supabase/supabase-js@2';
import { scrub } from '../_shared/filter.ts';
import { liveText } from '../_shared/live.ts';
import { usedSuggestion } from '../_shared/match.ts';
import { mateReady, runMate } from './mate.ts';

const MAX_BODY = 600_000;
const MAX_PROMPT = 20_000;
const MAX_RESPONSE = 16_000;
const MAX_ARTIFACT = 200_000;

// Files that should never be shown, whatever they contain.
const BLOCKED_PATHS = [
  /(^|\/)\.env(\.|$)/i,
  /\.(pem|key|p12|pfx|keystore|jks|der|crt)$/i,
  /(^|\/)id_(rsa|dsa|ecdsa|ed25519)(\.pub)?$/i,
  /(^|\/)\.(npmrc|pypirc|netrc|git-credentials|aws\/credentials)$/i,
  /(^|\/)(credentials|secrets?)(\.[a-z]+)?$/i,
  /(^|\/)\.ssh\//i,
];

const LANG: Record<string, string> = {
  ts: 'typescript', tsx: 'typescript', js: 'javascript', jsx: 'javascript', mjs: 'javascript', cjs: 'javascript',
  py: 'python', rb: 'ruby', go: 'go', rs: 'rust', java: 'java', kt: 'kotlin', swift: 'swift', cs: 'csharp',
  c: 'c', h: 'c', cpp: 'cpp', hpp: 'cpp', php: 'php', sql: 'sql', sh: 'bash', bash: 'bash', zsh: 'bash',
  html: 'html', htm: 'html', css: 'css', scss: 'scss', json: 'json', yaml: 'yaml', yml: 'yaml', toml: 'ini',
  md: 'markdown', mdx: 'markdown', xml: 'xml', svg: 'xml', vue: 'xml', svelte: 'xml', txt: 'plaintext',
};

type Body = {
  event: 'prompt' | 'response' | 'artifact' | 'ping' | 'draft' | 'dark' | 'activity' | 'sending' | 'pair' | 'go_live' | 'end' | 'music' | 'listen' | 'pull' | 'nudges_seen' | 'mate';
  claude_session_id?: string;
  /** Where it came from: the Claude Code hook, or the Mac helper reading the Claude app or claude.ai. */
  source?: 'claude-code' | 'claude-app' | 'claude-web';
  prompt?: string;
  held?: boolean;
  wpm?: number | null;
  /** 'keystrokes' when the Mac helper measured real typing speed. */
  wpm_source?: 'estimate' | 'keystrokes';
  response?: string;
  /** true while Claude is still writing; the final version comes without it. */
  partial?: boolean;
  model?: string;
  artifact?: { path?: string; content?: string; link?: string; title?: string };
  /** Live typing (Mac helper). Already delayed and masked on the builder's machine; masked again here. */
  draft?: { text?: string; pasting?: boolean };
  /** Live frames carry the helper's sequence number and clock, so viewers can drop late, out-of-order frames. */
  seq?: number;
  t?: number;
  /** "sending": the prompt as it left the message box, before Claude has it. */
  text?: string;
  dark?: boolean;
  /** Claude's status line while it works, e.g. "Reviewing the tests · 11s" (Mac helper). */
  activity?: string;
  /** Pairing: the code shown on the Build page. Without confirm, only says whose code it is. */
  code?: string;
  confirm?: boolean;
  label?: string;
  /** Going live from the Mac helper. */
  title?: string;
  visibility?: 'public' | 'private';
  /** Private sessions: let everyone in this Swarm watch. */
  swarm?: string;
  /** A Build to go live into, or to pull (pick it up). */
  build?: string;
  /** Ping: alerts since this time (ISO). */
  since?: string;
  /** Nudges the helper has shown. */
  ids?: string[];
  /** Listen along: what the builder's Spotify is playing. */
  music?: { track?: string; name?: string; artist?: string; playing?: boolean; position?: number; duration?: number } | null;
};

/** Live typing goes out over a private Realtime broadcast: nothing is stored. */
// Lets work finish after the reply is sent (the First Mate writes the log in the background).
declare const EdgeRuntime: { waitUntil(p: Promise<unknown>): void } | undefined;
const later = (p: PromiseLike<unknown>) => {
  const safe = Promise.resolve(p).catch((e) => console.log('background task failed:', e instanceof Error ? e.message : 'unknown'));
  if (typeof EdgeRuntime !== 'undefined') EdgeRuntime.waitUntil(safe);
};

async function broadcast(sessionId: string, event: string, payload: Record<string, unknown>) {
  const url = Deno.env.get('SUPABASE_URL')!;
  const key = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
  const topic = encodeURIComponent(`typing:${sessionId}`);
  try {
    await fetch(`${url}/realtime/v1/api/broadcast/${topic}/events/${event}?private=true`, {
      method: 'POST',
      headers: { apikey: key, Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
  } catch {
    // Typing is best-effort; a dropped frame is fine.
  }
}

// The site may call this too (First Mate "update now"). Only from the Tugboat site itself.
const SITES = (Deno.env.get('SITE_ORIGINS') ?? 'https://tugboat-topaz.vercel.app,http://localhost:3000').split(',').map((x) => x.trim());
const json = (status: number, data: unknown) =>
  new Response(JSON.stringify(data), { status, headers: { 'Content-Type': 'application/json' } });

// The fast lane. Live frames (typing, Claude's answer as it's written, what Claude is doing) shouldn't wait on
// the database: who a key belongs to and which stream is live are remembered for a few seconds per instance, and
// the broadcast goes out after the helper has its reply.
type KeyHit = { id: string; user_id: string; at: number; stamped: number };
type LiveHit = { session: Record<string, unknown> | null; at: number };
const keyCache = new Map<string, KeyHit>();
const liveCache = new Map<string, LiveHit>();
const lastPartialWrite = new Map<string, number>();
const KEY_TTL = 60_000, LIVE_TTL = 4_000;
const FAST = new Set(['draft', 'activity', 'sending']);
const forgetLive = (userId: string) => liveCache.delete(userId);

async function sha256Hex(s: string) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

function cleanPath(p: string) {
  // The hook already sends paths relative to the project. Strip anything that still names a person.
  return scrub(p.replace(/\\/g, '/').replace(/^\.\//, ''), { disable: ['high-entropy'] }).text.slice(0, 300);
}

Deno.serve(async (req) => {
  const origin = req.headers.get('origin') ?? '';
  const cors: Record<string, string> = SITES.includes(origin)
    ? { 'Access-Control-Allow-Origin': origin, 'Access-Control-Allow-Headers': 'authorization, content-type, apikey, x-client-info', 'Access-Control-Allow-Methods': 'POST, OPTIONS', Vary: 'Origin' }
    : {};
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors });
  const res = await handle(req);
  for (const [k, v] of Object.entries(cors)) res.headers.set(k, v);
  return res;
});

async function handle(req: Request): Promise<Response> {
  if (req.method !== 'POST') return json(405, { error: 'POST only' });

  const raw = await req.text();
  if (raw.length > MAX_BODY) return json(413, { error: 'too large' });
  let body: Body;
  try {
    body = JSON.parse(raw);
  } catch {
    return json(400, { error: 'bad JSON' }); // never echo the body: it may hold a prompt
  }

  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, {
    auth: { persistSession: false },
  });

  // One-click setup: trade a pairing code from the Build page for a key. No key needed yet.
  if (body.event === 'pair') {
    const code = String(body.code ?? '').replace(/[^A-Za-z0-9]/g, '').toUpperCase();
    if (code.length !== 8) return json(400, { error: 'that code doesn’t look right' });
    if (!body.confirm) {
      const { data } = await db.rpc('pairing_code_owner', { p_code: code });
      const who = (data as { display_name: string; handle: string }[] | null)?.[0];
      return who ? json(200, { ok: true, name: who.display_name, handle: who.handle }) : json(404, { error: 'code expired or already used' });
    }
    const { data } = await db.rpc('redeem_pairing_code', { p_code: code, p_label: String(body.label ?? 'Mac').slice(0, 60) });
    const got = (data as { key: string; display_name: string; handle: string }[] | null)?.[0];
    return got ? json(200, { ok: true, key: got.key, name: got.display_name, handle: got.handle }) : json(404, { error: 'code expired or already used' });
  }

  const auth = req.headers.get('authorization') ?? '';
  const key = auth.startsWith('Bearer ') ? auth.slice(7).trim() : '';

  // From the site: "First Mate, update the log now." Signed in with the person's own Supabase session.
  if (body.event === 'mate' && key && !key.startsWith('tug_')) {
    const { data: u } = await db.auth.getUser(key);
    const bid = typeof body.build === 'string' && /^[0-9a-f-]{36}$/.test(body.build) ? body.build : '';
    if (!u?.user || !bid) return json(401, { error: 'sign in first' });
    const { data: can } = await db.rpc('user_can_view_build', { p_build: bid, p_user: u.user.id });
    if (!can) return json(403, { error: 'you can’t see that Voyage' });
    if (!mateReady()) return json(503, { error: 'The First Mate isn’t aboard yet: add the ANTHROPIC_API_KEY secret in Supabase.' });
    const r = await runMate(db, bid, 1);
    return json(200, r.ok ? { ok: true } : { ok: false, reason: r.reason });
  }

  if (!/^tug_[0-9a-f]{48}$/.test(key)) return json(401, { error: 'missing or malformed Tugboat key' });

  const hash = await sha256Hex(key);
  let keyRow: { id: string; user_id: string } | null = null;
  const kc = keyCache.get(hash);
  if (kc && Date.now() - kc.at < KEY_TTL) keyRow = kc;
  else {
    const { data } = await db.from('builder_keys').select('id, user_id, revoked_at').eq('key_hash', hash).maybeSingle();
    if (!data || data.revoked_at) { keyCache.delete(hash); return json(401, { error: 'unknown or revoked key' }); }
    keyRow = { id: data.id, user_id: data.user_id };
    keyCache.set(hash, { ...keyRow, at: Date.now(), stamped: kc?.stamped ?? 0 });
  }
  // "Last used" only needs to be roughly right: stamp it at most every five minutes.
  const kh = keyCache.get(hash)!;
  if (Date.now() - kh.stamped > 300_000) {
    kh.stamped = Date.now();
    later(db.from('builder_keys').update({ last_used_at: new Date().toISOString() }).eq('id', keyRow.id).then(() => {}));
  }

  // The builder's live session. Not live = nothing is shown to anyone. Live frames may use a few-seconds-old answer.
  const lc = liveCache.get(keyRow.user_id);
  let session: any = null; // eslint-disable-line @typescript-eslint/no-explicit-any
  if (FAST.has(body.event) && lc && Date.now() - lc.at < LIVE_TTL) session = lc.session;
  else {
    const { data } = await db
      .from('sessions')
      .select('id, title, visibility, build_id, prompt_count, held_count, wpm, wpm_source, claude_session_id, dark')
      .eq('builder_id', keyRow.user_id)
      .eq('live', true)
      .order('started_at', { ascending: false })
      .limit(1)
      .maybeSingle();
    session = data;
    liveCache.set(keyRow.user_id, { session: data, at: Date.now() });
  }

  if (body.event === 'ping') {
    // The helper's menu offers "Private: <Swarm>" for each Swarm you're in.
    const { data: sw } = await db.from('swarm_members').select('swarms(slug, name)').eq('user_id', keyRow.user_id);
    const swarms = ((sw ?? []) as unknown as { swarms: { slug: string; name: string } | null }[]).map((x) => x.swarms).filter(Boolean);
    const since = typeof body.since === 'string' && !isNaN(Date.parse(body.since)) ? body.since : null;
    const [{ data: bl }, { data: nd }, { data: al }] = await Promise.all([
      db.rpc('my_builds', { p_user: keyRow.user_id }),
      db.rpc('nudges_for', { p_user: keyRow.user_id }), // spotters' nudges pop up in the menu bar
      // Crew going on deck, for the Mac alert. Only when the helper says since when.
      since ? db.rpc('deck_alerts', { p_user: keyRow.user_id, p_since: since }) : Promise.resolve({ data: [] }),
    ]);
    return json(200, {
      builds: bl ?? [],
      nudges: nd ?? [],
      alerts: al ?? [],
      server_time: new Date().toISOString(),
      ok: true, live: !!session, session_id: session?.id ?? null, title: session?.title ?? null, build_id: session?.build_id ?? null,
      visibility: session?.visibility ?? null, dark: session?.dark ?? false, swarms,
    });
  }

  // The helper showed these nudges.
  if (body.event === 'nudges_seen') {
    const ids = (Array.isArray(body.ids) ? body.ids : []).filter((x): x is string => typeof x === 'string' && /^[0-9a-f-]{36}$/.test(x)).slice(0, 20);
    if (ids.length) await db.rpc('mark_nudges_seen', { p_user: keyRow.user_id, p_ids: ids });
    return json(200, { ok: true });
  }

  // Listen along, viewer side: what should my Spotify play? (The stream I'm watching on the site, if any.)
  if (body.event === 'listen') {
    const { data } = await db.rpc('listen_target', { p_user: keyRow.user_id });
    const t = (data as { session_id: string; builder_name: string; now_playing: Record<string, unknown>; age_ms: number }[] | null)?.[0];
    return json(200, t ? { ok: true, session_id: t.session_id, builder: t.builder_name, ...t.now_playing, age_ms: t.age_ms } : { ok: true, session_id: null });
  }

  // Go live, or end, from the Mac helper's menu.
  if (body.event === 'go_live') {
    const title = scrub(String(body.title ?? '').trim()).text.slice(0, 120);
    if (!title) return json(400, { error: 'say what you are building' });
    let buildId = typeof body.build === 'string' && /^[0-9a-f-]{36}$/.test(body.build) ? body.build : null;
    let visibility: 'public' | 'private' = body.visibility === 'private' ? 'private' : 'public';
    if (buildId) {
      // Continue a Build (joins its crew). Who can watch follows the Build.
      const { data: vis } = await db.rpc('join_build_as', { p_build: buildId, p_user: keyRow.user_id });
      if (!vis) return json(403, { error: 'you can’t see that Voyage' });
      visibility = vis as 'public' | 'private';
      // One helm per Voyage: someone else streaming here (or taking the helm) means not now.
      const { data: blocked } = await db.rpc('helm_blocked', { p_build: buildId, p_user: keyRow.user_id });
      if (blocked) return json(409, { error: String(blocked) });
      await db.from('builds').update({ helm_held_for: null, helm_held_until: null }).eq('id', buildId);
    } else {
      // A new Build, private to a Swarm if one was picked.
      let swarmId: string | null = null;
      if (visibility === 'private' && body.swarm) {
        const { data: s } = await db.from('swarms').select('id').eq('slug', String(body.swarm)).maybeSingle();
        if (!s) return json(404, { error: 'no such Crew' });
        const { data: m } = await db.from('swarm_members').select('user_id').eq('swarm_id', s.id).eq('user_id', keyRow.user_id).maybeSingle();
        if (!m) return json(403, { error: 'you are not in that Crew' });
        swarmId = s.id;
      }
      const { data: b, error: be } = await db.from('builds').insert({ title, created_by: keyRow.user_id, visibility, swarm_id: swarmId }).select('id').single();
      if (be || !b) return json(500, { error: 'could not launch the Voyage' });
      buildId = b.id;
      await db.from('build_members').insert({ build_id: buildId, user_id: keyRow.user_id, role: 'owner' });
    }
    const stamp = new Date().toISOString();
    await db.from('sessions').update({ live: false, ended_at: stamp, updated_at: stamp }).eq('builder_id', keyRow.user_id).eq('live', true);
    forgetLive(keyRow.user_id);
    const { data: made, error } = await db.from('sessions').insert({ builder_id: keyRow.user_id, title, visibility, build_id: buildId }).select('id').single();
    if (error || !made) return json(500, { error: 'could not go on deck' });
    return json(200, { ok: true, live: true, session_id: made.id, build_id: buildId, title, visibility });
  }

  // Pick it up (Claude Code): the Build's note, recent prompts and latest files, to write into a folder.
  if (body.event === 'pull') {
    const bid = typeof body.build === 'string' && /^[0-9a-f-]{36}$/.test(body.build) ? body.build : '';
    const { data: vis } = await db.rpc('join_build_as', { p_build: bid, p_user: keyRow.user_id });
    if (!vis) return json(404, { error: 'no Voyage with that id that you can see' });
    const { data: b } = await db.from('builds').select('id, title, description, note').eq('id', bid).single();
    const { data: ss } = await db.from('sessions').select('id, builder_id, title, profiles(display_name)').eq('build_id', bid).order('started_at');
    const sids = (ss ?? []).map((x) => x.id as string);
    const names = new Map((ss ?? []).map((x) => [x.id as string, ((x as unknown as { profiles: { display_name: string } | null }).profiles?.display_name) ?? 'Someone']));
    const [{ data: ps }, { data: arts }] = sids.length
      ? await Promise.all([
          db.from('prompts').select('session_id, text, held, response, created_at').in('session_id', sids).order('created_at', { ascending: false }).limit(40),
          db.from('artifacts').select('path, language, content, updated_at').in('session_id', sids).order('updated_at', { ascending: false }).limit(300),
        ])
      : [{ data: [] }, { data: [] }];
    const seen = new Set<string>();
    const files = (arts ?? []).filter((a) => (seen.has(a.path) ? false : (seen.add(a.path), true))).map((a) => ({ path: a.path, content: a.content }));
    const prompts = (ps ?? []).reverse().filter((p) => !p.held && p.text).slice(-12).map((p) => ({ who: names.get(p.session_id) ?? 'Someone', text: p.text }));
    const last = (ps ?? []).find((p) => p.response)?.response ?? null;
    return json(200, { ok: true, build: b, chapters: sids.length, prompts, last_answer: last ? String(last).slice(0, 3000) : null, files });
  }
  if (body.event === 'end') {
    forgetLive(keyRow.user_id);
    if (session) {
      if (session.build_id && mateReady()) later(runMate(db, session.build_id, 0)); // a wrap-up entry when someone leaves the deck
      const stamp = new Date().toISOString();
      await db.from('sessions').update({ live: false, ended_at: stamp, updated_at: stamp }).eq('id', session.id);
      await broadcast(session.id, 'draft', { text: '', pasting: false, at: Date.now() });
    }
    return json(200, { ok: true, live: false });
  }
  if (!session) return json(202, { ok: true, live: false, note: 'not live on Tugboat; nothing was shown' });

  const now = new Date().toISOString();

  const seq = typeof body.seq === 'number' && isFinite(body.seq) ? body.seq : undefined;
  const t = typeof body.t === 'number' && isFinite(body.t) ? body.t : undefined;

  if (body.event === 'draft') {
    if (session.dark) return json(200, { ok: true, live: true, dark: true });
    const pasting = !!body.draft?.pasting;
    const text = pasting ? '' : liveText(String(body.draft?.text ?? '').slice(-2000));
    later(broadcast(session.id, 'draft', { text, pasting, seq, t, at: Date.now() }));
    return json(200, { ok: true, live: true });
  }

  if (body.event === 'activity') {
    const text = liveText(String(body.activity ?? '').slice(0, 200));
    later(broadcast(session.id, 'activity', { text, seq, t, at: Date.now() }));
    return json(200, { ok: true, live: true });
  }

  // The moment the message box empties: the prompt is on its way to Claude. Viewers see it land right away;
  // the real prompt (confirmed in the conversation) replaces it a moment later.
  if (body.event === 'sending') {
    if (session.dark) return json(200, { ok: true, live: true, dark: true });
    const f = scrub(String(body.text ?? '').slice(0, MAX_PROMPT));
    later(broadcast(session.id, 'sending', { text: f.hold ? '' : f.text, held: f.hold, seq, t, at: Date.now() }));
    return json(200, { ok: true, live: true });
  }

  // Listen along, builder side: the song, whether it's playing, and where in it.
  if (body.event === 'music') {
    const m = body.music;
    const track = String(m?.track ?? '');
    const now_playing = m && /^spotify:(track|episode):[A-Za-z0-9]{10,40}$/.test(track)
      ? {
          track,
          name: scrub(String(m.name ?? '')).text.slice(0, 120),
          artist: scrub(String(m.artist ?? '')).text.slice(0, 120),
          playing: !!m.playing,
          position: Math.max(0, Math.min(Number(m.position) || 0, 36000)),
          duration: Math.max(0, Math.min(Number(m.duration) || 0, 36000)),
        }
      : null; // nothing playing, or something that can't be shared (a local file)
    // Music switched off on the website: show nothing, and tell the helper.
    const { data: prof } = await db.from('profiles').select('share_music').eq('id', keyRow.user_id).maybeSingle();
    const shared = (prof as { share_music?: boolean } | null)?.share_music !== false;
    await db.from('sessions').update({ now_playing: shared ? now_playing : null, now_playing_at: new Date().toISOString() }).eq('id', session.id);
    return json(200, { ok: true, shared });
  }

  if (body.event === 'dark') {
    forgetLive(keyRow.user_id);
    const dark = !!body.dark;
    await db.from('sessions').update({ dark, updated_at: now }).eq('id', session.id);
    await broadcast(session.id, 'draft', { text: '', pasting: false, dark, at: Date.now() });
    return json(200, { ok: true, live: true, dark });
  }

  if (body.event === 'prompt') {
    const text = String(body.prompt ?? '').slice(0, MAX_PROMPT);
    const f = scrub(text);
    const held = !!body.held || f.hold;
    // The Claude app's Code tab runs Claude Code too, so the hook and the Mac helper can both report
    // the same prompt. Keep the first one.
    const { data: recent } = await db
      .from('prompts')
      .select('text, created_at')
      .eq('session_id', session.id)
      .order('n', { ascending: false })
      .limit(1)
      .maybeSingle();
    if (recent && !held && recent.text === f.text && Date.now() - new Date(recent.created_at).getTime() < 30_000) {
      return json(200, { ok: true, live: true, duplicate: true });
    }
    const n = session.prompt_count + 1;
    // Close any answer still marked working (e.g. the builder interrupted Claude).
    await db.from('prompts').update({ status: 'done' }).eq('session_id', session.id).eq('status', 'working');
    const { data: inserted, error } = await db
      .from('prompts')
      .insert({ session_id: session.id, n, text: held ? '' : f.text, held, redactions: f.redactions, status: 'working' })
      .select('id')
      .single();
    if (error || !inserted) return json(500, { error: 'could not save prompt' });

    // An assist counts once the suggestion shows up in a prompt the builder actually sent (within 30 minutes).
    const { data: pending } = await db
      .from('assists')
      .select('id, created_at, chat_messages(body)')
      .eq('session_id', session.id)
      .eq('confirmed', false)
      .gte('created_at', new Date(Date.now() - 30 * 60_000).toISOString());
    for (const a of pending ?? []) {
      const body = (a as unknown as { chat_messages: { body: string } | null }).chat_messages?.body ?? '';
      if (body && usedSuggestion(body, f.text)) {
        await db.from('assists').update({ confirmed: true, prompt_id: inserted.id, confirmed_at: now }).eq('id', a.id);
      }
    }
    await Promise.all([
      broadcast(session.id, 'draft', { text: '', pasting: false, sent: true, at: Date.now() }),
      broadcast(session.id, 'prompt', { id: inserted.id, n, text: held ? '' : f.text, held, at: Date.now() }),
    ]);
    forgetLive(keyRow.user_id);
    let wpm = session.wpm;
    let wpmSource = session.wpm_source ?? 'estimate';
    if (typeof body.wpm === 'number' && body.wpm > 5 && body.wpm < 220) {
      const measured = body.wpm_source === 'keystrokes';
      // A real measurement replaces estimates; estimates never overwrite a real measurement.
      if (measured || wpmSource !== 'keystrokes') {
        const prev = measured === (wpmSource === 'keystrokes') ? wpm : null;
        wpm = prev ? Math.round(prev * 0.5 + body.wpm * 0.5) : Math.round(body.wpm);
        wpmSource = measured ? 'keystrokes' : 'estimate';
      }
    }
    await db
      .from('sessions')
      .update({
        prompt_count: n,
        held_count: session.held_count + (held ? 1 : 0),
        wpm,
        wpm_source: wpmSource,
        updated_at: now,
        claude_session_id: body.claude_session_id?.slice(0, 100) ?? session.claude_session_id,
      })
      .eq('id', session.id);
    return json(200, { ok: true, live: true, n, held, redactions: f.redactions.length });
  }

  if (body.event === 'response') {
    const raw = String(body.response ?? '').slice(0, MAX_RESPONSE);
    // While Claude is still writing, also hide a trailing fragment that could be the start of a secret.
    const f = body.partial ? { text: liveText(raw) } : scrub(raw);
    const model = body.model ? String(body.model).slice(0, 60) : null;
    // Which prompt this answers: the newest one (the stream's own count can lag a moment behind a new prompt).
    const { data: last } = await db
      .from('prompts')
      .select('id, n')
      .eq('session_id', session.id)
      .order('n', { ascending: false })
      .limit(1)
      .maybeSingle();
    // Viewers get every frame of the answer straight away over the broadcast...
    later(broadcast(session.id, 'reply', { text: f.text, done: !body.partial, model, n: last?.n ?? session.prompt_count, id: last?.id ?? null, seq, t, at: Date.now() }));
    // ...and the database (for replays and late arrivals) keeps up at most every 2 seconds while it's being written.
    if (body.partial) {
      const lw = lastPartialWrite.get(session.id) ?? 0;
      if (Date.now() - lw < 2000) return json(200, { ok: true, live: true });
      lastPartialWrite.set(session.id, Date.now());
    } else lastPartialWrite.delete(session.id);
    if (last) {
      const done = !body.partial;
      await db
        .from('prompts')
        .update(done ? { response: f.text, model, status: 'done', responded_at: now } : { response: f.text, ...(model ? { model } : {}) })
        .eq('id', last.id)
        // A partial reply that arrives late must not overwrite the finished one.
        .in('status', done ? ['working', 'done'] : ['working']);
    }
    later(db.from('sessions').update({ model: model ?? undefined, updated_at: now }).eq('id', session.id).then(() => {}));
    // The First Mate catches up at most every few minutes while the crew works.
    if (!body.partial && session.build_id && mateReady()) later(runMate(db, session.build_id, 4));
    return json(200, { ok: true, live: true });
  }

  if (body.event === 'artifact' && body.artifact?.link) {
    // An artifact made on claude.ai: a title and a link, no contents (those stay on claude.ai).
    const link = String(body.artifact.link).trim().slice(0, 500);
    if (!/^https:\/\/(claude\.ai|claude\.site)\/[\w./?=&%-]+$/.test(link)) return json(200, { ok: true, skipped: 'not a Claude artifact link' });
    const title = scrub(String(body.artifact.title ?? '').replace(/\s+/g, ' ').trim()).text.slice(0, 120) || 'Claude artifact';
    // Same link, or the same title (a new version of it), counts as an edit of one artifact.
    const { data: byLink } = await db.from('artifacts').select('id, edits').eq('session_id', session.id).eq('link', link).maybeSingle();
    const { data: byTitle } = byLink ? { data: null } : await db.from('artifacts').select('id, edits').eq('session_id', session.id).eq('path', title).maybeSingle();
    const existing = byLink ?? byTitle;
    const row = { path: title, language: 'link', link, content: '', bytes: 0, last_prompt_n: session.prompt_count, updated_at: now };
    const { error } = existing
      ? await db.from('artifacts').update({ ...row, edits: existing.edits + 1 }).eq('id', existing.id)
      : await db.from('artifacts').insert({ ...row, session_id: session.id });
    if (error) return json(500, { error: 'could not save artifact' });
    await db.from('sessions').update({ updated_at: now }).eq('id', session.id);
    return json(200, { ok: true, live: true });
  }

  if (body.event === 'artifact') {
    const path = String(body.artifact?.path ?? '');
    if (!path || BLOCKED_PATHS.some((re) => re.test(path))) return json(200, { ok: true, skipped: 'blocked path' });
    const content = String(body.artifact?.content ?? '');
    if (content.length > MAX_ARTIFACT) return json(200, { ok: true, skipped: 'too large' });
    const f = scrub(content);
    const clean = cleanPath(path);
    const ext = clean.split('.').pop()?.toLowerCase() ?? '';
    const { data: existing } = await db
      .from('artifacts')
      .select('id, edits')
      .eq('session_id', session.id)
      .eq('path', clean)
      .maybeSingle();
    const row = {
      content: f.text,
      bytes: new TextEncoder().encode(f.text).length,
      language: LANG[ext] ?? 'plaintext',
      last_prompt_n: session.prompt_count,
      redactions: f.redactions,
      updated_at: now,
    };
    const { error } = existing
      ? await db.from('artifacts').update({ ...row, edits: existing.edits + 1 }).eq('id', existing.id)
      : await db.from('artifacts').insert({ ...row, session_id: session.id, path: clean });
    if (error) return json(500, { error: 'could not save artifact' });
    await db.from('sessions').update({ updated_at: now }).eq('id', session.id);
    return json(200, { ok: true, live: true });
  }

  return json(400, { error: 'unknown event' });
}
