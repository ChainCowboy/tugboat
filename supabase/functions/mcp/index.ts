// Tugboat's Claude connector: the way builds get into Tugboat.
//
// A builder adds this as a custom connector in Claude, with their own connector link from the Build page:
//   https://<project>.supabase.co/functions/v1/mcp/<tugboat key>
// Then Claude can publish games to a Voyage in batches, read the crew's fixes, open a Voyage (or a fork) to keep
// building it, and ask for a launch. Everything is scrubbed for secrets here, as ingest does.
//
// Deploy with JWT checks off (the link carries a Tugboat key, not a Supabase login):
//   supabase functions deploy mcp --no-verify-jwt     (or paste supabase/dashboard/mcp.ts in the dashboard)
import { createClient, type SupabaseClient } from 'npm:@supabase/supabase-js@2';
import { scrub } from '../_shared/filter.ts';
import { mateReady, runMate } from '../ingest/mate.ts';
import { answer, fail, Oops, type Rpc, type Tool, type ToolResult } from './protocol.ts';

const SITE = (Deno.env.get('SITE_URL') ?? 'https://tugboat-topaz.vercel.app').replace(/\/$/, '');
const MAX_BODY = 1_200_000;
const MAX_FILE = 200_000;
const MAX_FILES = 10;
const MAX_NOTE = 2_000;
/** A builder's updates to one Voyage within this long land on the same leg. */
const LEG_GAP_MS = 6 * 3_600_000;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

const BLOCKED_PATHS = [
  /(^|\/)\.env(\.|$)/i,
  /\.(pem|key|p12|pfx|keystore|jks|der|crt)$/i,
  /(^|\/)id_(rsa|dsa|ecdsa|ed25519)(\.pub)?$/i,
  /(^|\/)\.(npmrc|pypirc|netrc|git-credentials|aws\/credentials)$/i,
  /(^|\/)(credentials|secrets?)(\.[a-z]+)?$/i,
  /(^|\/)\.ssh\//i,
];
const LANG: Record<string, string> = {
  html: 'html', htm: 'html', js: 'javascript', mjs: 'javascript', ts: 'typescript', css: 'css', json: 'json',
  md: 'markdown', txt: 'plaintext', svg: 'xml', py: 'python',
};
const GAME_CALL = /Tugboat\s*\??\.\s*(score|died|over|event|room)\s*\(/;

// ---------------------------------------------------------------------------------------------------------------
// What Claude is told when it connects, and the tools it gets.

const INSTRUCTIONS = `Tugboat is where this person's friends (their crew) play the games they build with you, while you build them.

How to work with Tugboat:
- Build each game as ONE self-contained HTML file (inline CSS and JS, no external libraries). It runs inside Tugboat, which provides window.Tugboat; there is no server to write.
- Publish in batches: call tugboat_publish after each playable step, not after every tiny edit. Each publish shows up in the Voyage's feed with your note, and the crew can play it straight away.
- Before a new round of changes, call tugboat_crew_fixes to see what the crew asked for. When you use one, pass its id in fixes_used, so that crewmate is credited.
- To keep building an existing Voyage, or a fork the person made on Tugboat, call tugboat_open first and start from the files it returns.
- When the person says it's ready, call tugboat_launch. Two crewmates who played it sign off, then it launches.

Make games talk to Tugboat (a page counts as a game on Tugboat when it calls these):
- Tugboat.score(points) whenever the score changes; Tugboat.score(secs, { lowerIsBetter: true }) for times.
- Tugboat.died("where and why") when the player loses a life; Tugboat.over(finalScore) when a game ends.
- Tugboat.event(kind, note) for moments worth showing the crew (a level cleared, a boss beaten). Tugboat.onReady(fn) runs fn once Tugboat is connected.
- Multiplayer with rooms: const room = Tugboat.room(); room.on("players", list => …) gives [{ id, name, color, host }] on join and leave; room.me is you. room.isHost() is true on exactly one player, who runs the shared logic (rounds, timers, scoring) and sends results with room.send(type, data); others receive room.on(type, (data, from) => …). room.setState(obj) shares your own position or move up to 20 times a second, received with room.on("state", (state, from) => …). Keep messages under 8 KB. Rooms hold 4 players.
- Show each player in their own color with their name. A game must still work alone, with simple bots if it needs opponents.
Guard calls with optional chaining (Tugboat?.score(10)) so the page also works outside Tugboat.

Never put API keys, passwords or personal details in a game.`;

const VOYAGE = { type: 'string', description: 'The Voyage id (from tugboat_voyages or an earlier publish).' };

const TOOLS: Tool[] = [
  {
    name: 'tugboat_voyages',
    title: 'My Voyages',
    description: 'List the Voyages (game projects) this person is crew on, newest first, including forks they made on Tugboat. Use it to find the Voyage to publish to or open.',
    inputSchema: { type: 'object', properties: {}, additionalProperties: false },
    annotations: { readOnlyHint: true },
  },
  {
    name: 'tugboat_open',
    title: 'Open a Voyage',
    description: 'Open a Voyage to keep building it: its title, notes, the latest version of each file, and recent updates. Use it to pick up a Voyage, or a fork of someone else\'s game, before changing it.',
    inputSchema: { type: 'object', properties: { voyage: VOYAGE }, required: ['voyage'], additionalProperties: false },
    annotations: { readOnlyHint: true },
  },
  {
    name: 'tugboat_publish',
    title: 'Publish to Tugboat',
    description: 'Send the current version of the game to Tugboat, where the crew can play it right away. Call after each playable step. Without a voyage, starts a new Voyage named by title.',
    inputSchema: {
      type: 'object',
      properties: {
        voyage: { ...VOYAGE, description: 'The Voyage to publish to. Leave out to start a new Voyage.' },
        title: { type: 'string', description: 'Name for a new Voyage (needed when voyage is left out), e.g. "Space Pong".' },
        private: { type: 'boolean', description: 'New Voyages only: true keeps it to invited crew. Default false (anyone can watch and play).' },
        note: { type: 'string', description: 'One or two plain sentences for the crew: what changed in this version.' },
        files: {
          type: 'array',
          description: 'The files, complete (not diffs). Usually one HTML file, e.g. space-pong.html.',
          items: {
            type: 'object',
            properties: { path: { type: 'string' }, content: { type: 'string' } },
            required: ['path', 'content'],
            additionalProperties: false,
          },
          minItems: 1,
          maxItems: MAX_FILES,
        },
        fixes_used: { type: 'array', items: { type: 'string' }, description: 'Ids of crew fixes (from tugboat_crew_fixes) this version uses, so those crewmates are credited.' },
      },
      required: ['note', 'files'],
      additionalProperties: false,
    },
  },
  {
    name: 'tugboat_crew_fixes',
    title: 'Crew fixes',
    description: 'What the crew asked for on a Voyage: fixes and ideas not used yet (with ids to credit), and recent chat from people playing it.',
    inputSchema: { type: 'object', properties: { voyage: VOYAGE }, required: ['voyage'], additionalProperties: false },
    annotations: { readOnlyHint: true },
  },
  {
    name: 'tugboat_launch',
    title: 'Launch a game',
    description: 'Ask to launch the game as a release (v1, v2...). Launches the latest published version of the file. Two crewmates who played it must sign off; this returns the link to send them.',
    inputSchema: {
      type: 'object',
      properties: {
        voyage: VOYAGE,
        title: { type: 'string', description: 'The game\'s name as it should appear on the Boardwalk.' },
        description: { type: 'string', description: 'Optional: one line about the game.' },
        path: { type: 'string', description: 'Optional: which file to launch, if the Voyage has more than one game.' },
        private: { type: 'boolean', description: 'true: only people who can see the Voyage can see the launch. Default false.' },
      },
      required: ['voyage', 'title'],
      additionalProperties: false,
    },
  },
];

// ---------------------------------------------------------------------------------------------------------------
// Helpers

declare const EdgeRuntime: { waitUntil(p: Promise<unknown>): void } | undefined;
const later = (p: PromiseLike<unknown>) => {
  const safe = Promise.resolve(p).catch((e) => console.log('background task failed:', e instanceof Error ? e.message : 'unknown'));
  if (typeof EdgeRuntime !== 'undefined') EdgeRuntime.waitUntil(safe);
};
const json = (status: number, data: unknown, extra: Record<string, string> = {}) =>
  new Response(data === null ? null : JSON.stringify(data), { status, headers: { 'Content-Type': 'application/json', ...extra } });

async function sha256Hex(s: string) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
}
const str = (v: unknown, max: number) => (typeof v === 'string' ? v : '').trim().slice(0, max);
const voyageId = (v: unknown) => {
  const id = str(v, 60);
  if (!UUID.test(id)) throw new Oops('That isn’t a Voyage id. Call tugboat_voyages to see the Voyages and their ids.');
  return id.toLowerCase();
};
const clean = (t: string) => scrub(t).text;
const cleanPath = (p: string) => scrub(p.replace(/\\/g, '/').replace(/^\.?\//, ''), { disable: ['high-entropy'] }).text.slice(0, 300);

type Who = { id: string; name: string };
type Db = SupabaseClient;

async function isCrew(db: Db, bid: string, user: string) {
  const { data } = await db.from('build_members').select('user_id').eq('build_id', bid).eq('user_id', user).maybeSingle();
  return !!data;
}
async function canSee(db: Db, bid: string, user: string) {
  const { data } = await db.rpc('user_can_view_build', { p_build: bid, p_user: user });
  if (!data) throw new Oops('No Voyage with that id that you can see. Call tugboat_voyages for yours.');
}
async function legs(db: Db, bid: string) {
  const { data } = await db.from('sessions').select('id, builder_id, profiles(display_name)').eq('build_id', bid).order('started_at');
  const rows = (data ?? []) as unknown as { id: string; builder_id: string; profiles: { display_name: string } | null }[];
  return { ids: rows.map((r) => r.id), names: new Map(rows.map((r) => [r.id, r.profiles?.display_name ?? 'Someone'])) };
}
/** The latest version of each file in a Voyage. */
async function latestFiles(db: Db, sessionIds: string[]) {
  if (!sessionIds.length) return [];
  const { data } = await db.from('artifacts').select('id, path, language, content, updated_at, session_id').in('session_id', sessionIds)
    .neq('language', 'link').order('updated_at', { ascending: false }).limit(300);
  const seen = new Set<string>();
  return ((data ?? []) as { id: string; path: string; language: string; content: string; updated_at: string; session_id: string }[])
    .filter((a) => { const k = a.path.split('/').pop()!.toLowerCase(); return seen.has(k) ? false : (seen.add(k), true); });
}

// ---------------------------------------------------------------------------------------------------------------
// The tools

async function voyages(db: Db, me: Who): Promise<ToolResult> {
  const { data } = await db.from('build_members')
    .select('builds(id, title, visibility, status, updated_at, forked_from_file, forked_from_release, forked_from)')
    .eq('user_id', me.id);
  const list = ((data ?? []) as unknown as { builds: { id: string; title: string; visibility: string; status: string; updated_at: string; forked_from_file: string | null; forked_from_release: string | null; forked_from: string | null } | null }[])
    .map((r) => r.builds).filter((b): b is NonNullable<typeof b> => !!b && b.status === 'open')
    .sort((a, b) => b.updated_at.localeCompare(a.updated_at)).slice(0, 25);
  if (!list.length) return { text: 'No Voyages yet. Call tugboat_publish with a title to start one.' };
  const lines = list.map((b) => {
    const fork = b.forked_from_file || b.forked_from_release || b.forked_from ? ' · a fork' : '';
    return `- ${b.title} (id ${b.id})${fork}${b.visibility === 'private' ? ' · private' : ''} · updated ${b.updated_at.slice(0, 10)}`;
  });
  return { text: `${me.name}'s Voyages, newest first:\n${lines.join('\n')}` };
}

async function open(db: Db, me: Who, args: Record<string, unknown>): Promise<ToolResult> {
  const bid = voyageId(args.voyage);
  await canSee(db, bid, me.id);
  const { data: b } = await db.from('builds').select('id, title, description, note').eq('id', bid).single();
  const { ids, names } = await legs(db, bid);
  const files = await latestFiles(db, ids);
  const { data: ps } = ids.length
    ? await db.from('prompts').select('session_id, text, held, created_at').in('session_id', ids).order('created_at', { ascending: false }).limit(12)
    : { data: [] };
  const updates = ((ps ?? []) as { session_id: string; text: string; held: boolean }[]).reverse().filter((p) => !p.held && p.text)
    .map((p) => `- ${names.get(p.session_id) ?? 'Someone'}: ${p.text.slice(0, 400)}`);
  const crew = await isCrew(db, bid, me.id);

  let budget = 600_000;
  const parts = files.map((f) => {
    const body = f.content.length <= budget ? f.content : '(too long to include here)';
    budget -= Math.min(f.content.length, budget);
    return `=== ${f.path} (last changed ${f.updated_at.slice(0, 16).replace('T', ' ')}) ===\n${body}`;
  });
  const text = [
    `Voyage: ${b?.title ?? 'Untitled'} (id ${bid})`,
    `Page: ${SITE}/v/${bid}`,
    b?.description ? `About: ${b.description}` : '',
    b?.note ? `Captain's note: ${b.note}` : '',
    crew ? '' : 'You are not crew on this Voyage, so you can read it but not publish to it. To build your own version, fork it on Tugboat (the Fork button on the game), then open the fork.',
    updates.length ? `Recent updates:\n${updates.join('\n')}` : 'No updates yet.',
    files.length ? `Files (latest version of each):\n\n${parts.join('\n\n')}` : 'No files yet.',
  ].filter(Boolean).join('\n\n');
  return { text };
}

async function crewFixes(db: Db, me: Who, args: Record<string, unknown>): Promise<ToolResult> {
  const bid = voyageId(args.voyage);
  await canSee(db, bid, me.id);
  const { ids } = await legs(db, bid);
  const where = ids.length ? `build_id.eq.${bid},session_id.in.(${ids.join(',')})` : `build_id.eq.${bid}`;
  const { data } = await db.from('chat_messages').select('id, user_id, body, is_suggestion, used, source, created_at, profiles(display_name)')
    .or(where).order('created_at', { ascending: false }).limit(80);
  const rows = (data ?? []) as unknown as { id: string; user_id: string; body: string; is_suggestion: boolean; used: boolean; source: string | null; created_at: string; profiles: { display_name: string } | null }[];
  const who = (r: (typeof rows)[number]) => (r.user_id === me.id ? 'you' : r.profiles?.display_name ?? 'A crewmate');
  const fixes = rows.filter((r) => r.is_suggestion && !r.used).slice(0, 30).reverse();
  const chat = rows.filter((r) => !r.is_suggestion).slice(0, 15).reverse();
  const out: string[] = [];
  out.push(fixes.length
    ? `Fixes and ideas not used yet (pass the ids you use in tugboat_publish's fixes_used):\n${fixes.map((f) => `- [${f.id}] ${who(f)}: ${f.body}`).join('\n')}`
    : 'No unused fixes from the crew right now.');
  if (chat.length) out.push(`Recent chat${chat.some((c) => c.source === 'playtest') ? ' (🎮 = said while playing)' : ''}:\n${chat.map((c) => `- ${c.source === 'playtest' ? '🎮 ' : ''}${who(c)}: ${c.body}`).join('\n')}`);
  return { text: out.join('\n\n') };
}

async function publish(db: Db, me: Who, args: Record<string, unknown>): Promise<ToolResult> {
  const note = clean(str(args.note, MAX_NOTE));
  if (!note) throw new Oops('Add a note for the crew: one or two sentences on what changed.');
  const raw = Array.isArray(args.files) ? args.files.slice(0, MAX_FILES) : [];
  const files: { path: string; content: string; language: string }[] = [];
  const skipped: string[] = [];
  for (const f of raw as { path?: unknown; content?: unknown }[]) {
    const path = str(f?.path, 300);
    const content = typeof f?.content === 'string' ? f.content : '';
    if (!path || BLOCKED_PATHS.some((re) => re.test(path))) { skipped.push(`${path || '(no name)'}: not a file Tugboat shows`); continue; }
    if (content.length > MAX_FILE) { skipped.push(`${path}: too large (over 200 KB)`); continue; }
    const p = cleanPath(path);
    files.push({ path: p, content: clean(content), language: LANG[p.split('.').pop()?.toLowerCase() ?? ''] ?? 'plaintext' });
  }
  if (!files.length) throw new Oops(`Nothing to publish.${skipped.length ? ` ${skipped.join('; ')}.` : ''}`);

  // Which Voyage: the one named, or a new one.
  let bid: string;
  let title: string;
  let visibility: string;
  if (args.voyage) {
    bid = voyageId(args.voyage);
    const { data: b } = await db.from('builds').select('id, title, visibility').eq('id', bid).maybeSingle();
    if (!b || !(await isCrew(db, bid, me.id))) {
      throw new Oops('You’re not crew on that Voyage, so you can’t publish to it. Fork the game on Tugboat to build your own version, or leave out voyage to start a new one.');
    }
    title = b.title; visibility = b.visibility;
  } else {
    title = clean(str(args.title, 120));
    if (!title) throw new Oops('Name the new Voyage: pass a title (or a voyage id to publish to an existing one).');
    visibility = args.private === true ? 'private' : 'public';
    const { data: b, error } = await db.from('builds').insert({ title, created_by: me.id, visibility }).select('id').single();
    if (error || !b) throw new Error('could not start the Voyage');
    bid = b.id;
    await db.from('build_members').insert({ build_id: bid, user_id: me.id, role: 'owner' });
  }

  // The leg: this builder's recent leg of the Voyage, or a fresh one. Legs from Claude aren't "on deck" streams.
  const now = new Date().toISOString();
  const since = new Date(Date.now() - LEG_GAP_MS).toISOString();
  const { data: recent } = await db.from('sessions').select('id, prompt_count').eq('build_id', bid).eq('builder_id', me.id)
    .gte('updated_at', since).order('updated_at', { ascending: false }).limit(1).maybeSingle();
  let leg = recent as { id: string; prompt_count: number } | null;
  if (!leg) {
    const { data, error } = await db.from('sessions')
      .insert({ builder_id: me.id, title, visibility, build_id: bid, live: false, ended_at: now, model: 'Claude' })
      .select('id, prompt_count').single();
    if (error || !data) throw new Error('could not start a leg');
    leg = data;
  }

  // The update, as an entry in the feed.
  const n = leg.prompt_count + 1;
  const { data: entry, error: pe } = await db.from('prompts')
    .insert({ session_id: leg.id, n, text: note, status: 'done', responded_at: now }).select('id').single();
  if (pe || !entry) throw new Error('could not save the update');

  // The files: a new version of each.
  const saved: { id: string; path: string; game: boolean }[] = [];
  for (const f of files) {
    const { data: existing } = await db.from('artifacts').select('id, edits').eq('session_id', leg.id).eq('path', f.path).maybeSingle();
    const row = { content: f.content, bytes: new TextEncoder().encode(f.content).length, language: f.language, last_prompt_n: n, updated_at: now };
    const { data: a, error } = existing
      ? await db.from('artifacts').update({ ...row, edits: (existing.edits ?? 0) + 1 }).eq('id', existing.id).select('id').single()
      : await db.from('artifacts').insert({ ...row, session_id: leg.id, path: f.path }).select('id').single();
    if (error || !a) throw new Error('could not save a file');
    saved.push({ id: a.id, path: f.path, game: /\.html?$/i.test(f.path) && GAME_CALL.test(f.content) });
  }
  await db.from('sessions').update({ prompt_count: n, updated_at: now }).eq('id', leg.id);
  await db.from('builds').update({ updated_at: now }).eq('id', bid);

  // Credit the crew whose fixes went in.
  const credited: string[] = [];
  const fixIds = (Array.isArray(args.fixes_used) ? args.fixes_used : []).filter((x): x is string => typeof x === 'string' && UUID.test(x)).slice(0, 30);
  if (fixIds.length) {
    const { ids } = await legs(db, bid);
    const { data: msgs } = await db.from('chat_messages').select('id, user_id, session_id, build_id, is_suggestion, profiles(display_name)').in('id', fixIds);
    for (const m of (msgs ?? []) as unknown as { id: string; user_id: string; session_id: string | null; build_id: string | null; is_suggestion: boolean; profiles: { display_name: string } | null }[]) {
      const here = m.build_id === bid || (m.session_id !== null && ids.includes(m.session_id));
      if (!here || !m.is_suggestion) continue;
      await db.from('chat_messages').update({ used: true }).eq('id', m.id);
      if (m.user_id === me.id) continue;
      await db.from('assists').upsert(
        { suggestion_id: m.id, viewer_id: m.user_id, builder_id: me.id, session_id: leg.id, confirmed: true, prompt_id: entry.id, confirmed_at: now },
        { onConflict: 'suggestion_id', ignoreDuplicates: true },
      );
      credited.push(m.profiles?.display_name ?? 'a crewmate');
    }
  }

  if (mateReady()) later(runMate(db, bid, 4)); // the First Mate's log catches up

  const games = saved.filter((s) => s.game);
  const lines = [
    `Published to "${title}". The crew can see it now: ${SITE}/v/${bid}`,
    `Voyage id: ${bid}`,
    ...saved.map((s) => `- ${s.path}${s.game ? ` · play it: ${SITE}/play/a/${s.id}` : ''}`),
    credited.length ? `Credited: ${[...new Set(credited)].join(', ')}.` : '',
    skipped.length ? `Skipped: ${skipped.join('; ')}.` : '',
    !games.length && saved.some((s) => /\.html?$/i.test(s.path))
      ? 'Note: this page doesn’t call Tugboat yet (Tugboat?.score, died, over, event or room), so Tugboat won’t treat it as a game: no scores, sea trials or Boardwalk booth. Add those calls next time.'
      : '',
  ];
  return { text: lines.filter(Boolean).join('\n') };
}

async function launch(db: Db, me: Who, args: Record<string, unknown>): Promise<ToolResult> {
  const bid = voyageId(args.voyage);
  if (!(await isCrew(db, bid, me.id))) throw new Oops('You’re not crew on that Voyage, so you can’t launch it.');
  const title = clean(str(args.title, 120));
  if (!title) throw new Oops('Give the launch a title.');
  const { ids } = await legs(db, bid);
  const files = (await latestFiles(db, ids)).filter((f) => /\.html?$/i.test(f.path));
  const want = str(args.path, 300).split('/').pop()?.toLowerCase();
  const f = want ? files.find((x) => x.path.split('/').pop()!.toLowerCase() === want) : files[0];
  if (!f) throw new Oops(want ? `No file called ${want} in that Voyage.` : 'That Voyage has no page to launch yet. Publish the game first.');
  const { data, error } = await db.from('launch_requests').insert({
    builder_id: me.id, session_id: f.session_id, title, description: clean(str(args.description, 500)) || null,
    kind: 'file', path: f.path, language: f.language, content: f.content, visibility: args.private === true ? 'private' : 'public',
  }).select('id').single();
  if (error || !data) throw new Error('could not ask for a launch');
  const game = GAME_CALL.test(f.content);
  return {
    text: [
      `Launch requested for "${title}" (${f.path}, as published ${f.updated_at.slice(0, 16).replace('T', ' ')}).`,
      game ? 'Two crewmates who have played it need to sign off, then it launches onto the Boardwalk.' : 'Two other people need to sign off, then it launches.',
      `Send them this link: ${SITE}/launch/${data.id}`,
    ].join('\n'),
  };
}

// ---------------------------------------------------------------------------------------------------------------
// The endpoint

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: { Allow: 'POST, OPTIONS' } });
  // Stateless: no event stream to open, and no session to end.
  if (req.method === 'GET') return json(405, { error: 'This is Tugboat’s Claude connector. Add it in Claude under Settings → Connectors.' }, { Allow: 'POST' });
  if (req.method === 'DELETE') return json(405, null, { Allow: 'POST' });
  if (req.method !== 'POST') return json(405, { error: 'POST only' }, { Allow: 'POST' });

  // The key rides in the connector link (…/mcp/tug_…), or as a bearer token.
  const path = new URL(req.url).pathname.split('/').filter(Boolean);
  const auth = req.headers.get('authorization') ?? '';
  const key = path.find((p) => p.startsWith('tug_')) ?? (auth.startsWith('Bearer ') ? auth.slice(7).trim() : '');
  if (!/^tug_[0-9a-f]{48}$/.test(key)) return json(401, fail(null, -32001, 'This connector link is missing its Tugboat key. Get your link on the Build page.'));

  const raw = await req.text();
  if (raw.length > MAX_BODY) return json(413, fail(null, -32600, 'Too large: Tugboat takes up to about 1 MB per call.'));
  let body: Rpc | Rpc[];
  try { body = JSON.parse(raw); } catch { return json(400, fail(null, -32700, 'Parse error')); } // never echo the body

  const db = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!, { auth: { persistSession: false } });
  const { data: k } = await db.from('builder_keys').select('id, user_id, revoked_at').eq('key_hash', await sha256Hex(key)).maybeSingle();
  if (!k || k.revoked_at) return json(401, fail(null, -32001, 'This connector link was disconnected or never existed. Get a new one on the Build page.'));
  later(db.from('builder_keys').update({ last_used_at: new Date().toISOString() }).eq('id', k.id).then(() => {}));
  const { data: prof } = await db.from('profiles').select('display_name').eq('id', k.user_id).maybeSingle();
  const me: Who = { id: k.user_id, name: (prof as { display_name?: string } | null)?.display_name ?? 'You' };

  const call = (name: string, args: Record<string, unknown>) => {
    switch (name) {
      case 'tugboat_voyages': return voyages(db, me);
      case 'tugboat_open': return open(db, me, args);
      case 'tugboat_publish': return publish(db, me, args);
      case 'tugboat_crew_fixes': return crewFixes(db, me, args);
      case 'tugboat_launch': return launch(db, me, args);
      default: throw new Oops(`No tool called ${name}`);
    }
  };
  const one = (m: Rpc) => answer(m, TOOLS, INSTRUCTIONS, call);
  if (Array.isArray(body)) {
    const out = (await Promise.all(body.slice(0, 20).map(one))).filter((x) => x !== null);
    return out.length ? json(200, out) : json(202, null);
  }
  const out = await one(body);
  return out === null ? json(202, null) : json(200, out);
});
