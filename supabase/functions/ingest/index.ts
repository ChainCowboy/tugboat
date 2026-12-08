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
  event: 'prompt' | 'response' | 'artifact' | 'ping';
  claude_session_id?: string;
  prompt?: string;
  held?: boolean;
  wpm?: number | null;
  response?: string;
  model?: string;
  artifact?: { path?: string; content?: string };
};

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
    .select('id, prompt_count, held_count, wpm, claude_session_id')
    .eq('builder_id', keyRow.user_id)
    .eq('live', true)
    .order('started_at', { ascending: false })
    .limit(1)
    .maybeSingle();

  if (body.event === 'ping') return json(200, { ok: true, live: !!session, session_id: session?.id ?? null });
  if (!session) return json(202, { ok: true, live: false, note: 'not live on Tugboat; nothing was shown' });

  const now = new Date().toISOString();

  if (body.event === 'prompt') {
    const text = String(body.prompt ?? '').slice(0, MAX_PROMPT);
    const f = scrub(text);
    const held = !!body.held || f.hold;
    const n = session.prompt_count + 1;
    // Close any answer still marked working (e.g. the builder interrupted Claude).
    await db.from('prompts').update({ status: 'done' }).eq('session_id', session.id).eq('status', 'working');
    const { error } = await db.from('prompts').insert({
      session_id: session.id,
      n,
      text: held ? '' : f.text,
      held,
      redactions: f.redactions,
      status: 'working',
    });
    if (error) return json(500, { error: 'could not save prompt' });
    let wpm = session.wpm;
    if (typeof body.wpm === 'number' && body.wpm > 5 && body.wpm < 220) {
      wpm = wpm ? Math.round(wpm * 0.5 + body.wpm * 0.5) : Math.round(body.wpm);
    }
    await db
      .from('sessions')
      .update({
        prompt_count: n,
        held_count: session.held_count + (held ? 1 : 0),
        wpm,
        updated_at: now,
        claude_session_id: body.claude_session_id?.slice(0, 100) ?? session.claude_session_id,
      })
      .eq('id', session.id);
    return json(200, { ok: true, live: true, n, held, redactions: f.redactions.length });
  }

  if (body.event === 'response') {
    const f = scrub(String(body.response ?? '').slice(0, MAX_RESPONSE));
    const model = body.model ? String(body.model).slice(0, 60) : null;
    const { data: last } = await db
      .from('prompts')
      .select('id')
      .eq('session_id', session.id)
      .order('n', { ascending: false })
      .limit(1)
      .maybeSingle();
    if (last) {
      await db
        .from('prompts')
        .update({ response: f.text, model, status: 'done', responded_at: now })
        .eq('id', last.id);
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
