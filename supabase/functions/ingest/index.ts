// Tugboat ingest: the only way prompts, answers and artifacts get into Tugboat.
//
// The Claude Code hook on a builder's machine POSTs here with their Tugboat key.
// Nothing is broadcast unless the builder has gone live on the Tugboat site.
// Every text is scrubbed again here, because a filter that only runs on the
// builder's machine can be bypassed.
//
// Deploy with JWT checks off (the hook uses a Tugboat key, not a Supabase login):
//   supabase functions deploy ingest --no-verify-jwt
import { createClient } from 'npm:@supabase/supabase-js@2';
import { scrub } from '../_shared/filter.ts';
import { liveText } from '../_shared/live.ts';
import { usedSuggestion } from '../_shared/match.ts';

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
  event: 'prompt' | 'response' | 'artifact' | 'ping' | 'draft' | 'dark' | 'activity';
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
  artifact?: { path?: string; content?: string };
  /** Live typing (Mac helper). Already delayed and masked on the builder's machine; masked again here. */
  draft?: { text?: string; pasting?: boolean };
  dark?: boolean;
  /** Claude's status line while it works, e.g. "Reviewing the tests · 11s" (Mac helper). */
  activity?: string;
};

/** Live typing goes out over a private Realtime broadcast: nothing is stored. */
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

const json = (status: number, data: unknown) =>
  new Response(JSON.stringify(data), { status, headers: { 'Content-Type': 'application/json' } });

async function sha256Hex(s: string) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s));
  return [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');
}

function cleanPath(p: string) {
  // The hook already sends paths relative to the project. Strip anything that still names a person.
  return scrub(p.replace(/\\/g, '/').replace(/^\.\//, ''), { disable: ['high-entropy'] }).text.slice(0, 300);
}

Deno.serve(async (req) => {
  if (req.method !== 'POST') return json(405, { error: 'POST only' });

  const auth = req.headers.get('authorization') ?? '';
  const key = auth.startsWith('Bearer ') ? auth.slice(7).trim() : '';
  if (!/^tug_[0-9a-f]{48}$/.test(key)) return json(401, { error: 'missing or malformed Tugboat key' });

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

  const { data: keyRow } = await db
    .from('builder_keys')
    .select('id, user_id, revoked_at')
    .eq('key_hash', await sha256Hex(key))
    .maybeSingle();
  if (!keyRow || keyRow.revoked_at) return json(401, { error: 'unknown or revoked key' });
  await db.from('builder_keys').update({ last_used_at: new Date().toISOString() }).eq('id', keyRow.id);

  // The builder's live session. Not live = nothing is shown to anyone.
  const { data: session } = await db
    .from('sessions')
    .select('id, prompt_count, held_count, wpm, wpm_source, claude_session_id, dark')
    .eq('builder_id', keyRow.user_id)
    .eq('live', true)
    .order('started_at', { ascending: false })
    .limit(1)
    .maybeSingle();

  if (body.event === 'ping') return json(200, { ok: true, live: !!session, session_id: session?.id ?? null });
  if (!session) return json(202, { ok: true, live: false, note: 'not live on Tugboat; nothing was shown' });

  const now = new Date().toISOString();

  if (body.event === 'draft') {
    if (session.dark) return json(200, { ok: true, live: true, dark: true });
    const pasting = !!body.draft?.pasting;
    const text = pasting ? '' : liveText(String(body.draft?.text ?? '').slice(-2000));
    await broadcast(session.id, 'draft', { text, pasting, at: Date.now() });
    return json(200, { ok: true, live: true });
  }

  if (body.event === 'activity') {
    const text = liveText(String(body.activity ?? '').slice(0, 200));
    await broadcast(session.id, 'activity', { text, at: Date.now() });
    return json(200, { ok: true, live: true });
  }

  if (body.event === 'dark') {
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
    await broadcast(session.id, 'draft', { text: '', pasting: false, sent: true, at: Date.now() });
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
    const { data: last } = await db
      .from('prompts')
      .select('id')
      .eq('session_id', session.id)
      .order('n', { ascending: false })
      .limit(1)
      .maybeSingle();
    if (last) {
      const done = !body.partial;
      await db
        .from('prompts')
        .update(done ? { response: f.text, model, status: 'done', responded_at: now } : { response: f.text, ...(model ? { model } : {}) })
        .eq('id', last.id)
        // A partial reply that arrives late must not overwrite the finished one.
        .in('status', done ? ['working', 'done'] : ['working']);
    }
    await db.from('sessions').update({ model: model ?? undefined, updated_at: now }).eq('id', session.id);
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
});
