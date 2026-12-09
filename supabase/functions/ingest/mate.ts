// The First Mate: Claude keeps each Vessel's log. After the crew's exchanges with Claude (and when someone leaves
// the deck), it rewrites a short "where it stands" and adds one line to the ship's log about what just happened.
// Everything it reads has already been through the privacy filter; held (private) prompts are never sent.
// Needs the Supabase secret ANTHROPIC_API_KEY. Without it, the First Mate simply stays ashore.
import type { SupabaseClient } from 'npm:@supabase/supabase-js@2';

const MODEL = 'claude-sonnet-5-5';
const MAX_PROMPTS = 24;

type P = { session_id: string; n: number; text: string; held: boolean; response: string | null; created_at: string };

export function mateReady() {
  return !!Deno.env.get('ANTHROPIC_API_KEY');
}

/** Run the First Mate for one Vessel. gapMinutes: skip if it wrote more recently than this (0 = force). */
export async function runMate(db: SupabaseClient, buildId: string, gapMinutes: number): Promise<{ ok: boolean; reason?: string }> {
  const key = Deno.env.get('ANTHROPIC_API_KEY');
  if (!key) return { ok: false, reason: 'no ANTHROPIC_API_KEY secret' };
  const { data: claimed } = await db.rpc('mate_claim', { p_build: buildId, p_min_gap: `${gapMinutes} minutes` });
  if (!claimed) return { ok: false, reason: 'ran recently' };
  try {
    const { data: b } = await db.from('builds').select('id, title, description, note, mate_standing, mate_at').eq('id', buildId).single();
    if (!b) return { ok: false, reason: 'no such Vessel' };
    const { data: ss } = await db.from('sessions').select('id, builder_id, title, live, profiles(display_name)').eq('build_id', buildId);
    const sids = (ss ?? []).map((s) => s.id as string);
    if (!sids.length) return { ok: false, reason: 'no voyages yet' };
    const who = new Map((ss ?? []).map((s) => [s.id as string, ((s as unknown as { profiles: { display_name: string } | null }).profiles?.display_name) ?? 'Someone']));
    const since = b.mate_at ?? '1970-01-01';
    const [{ data: fresh }, { data: todos }, { data: flags }, { data: files }] = await Promise.all([
      db.from('prompts').select('session_id, n, text, held, response, created_at').in('session_id', sids).gt('responded_at', since).eq('status', 'done').order('created_at').limit(MAX_PROMPTS),
      db.from('todos').select('text, done').eq('build_id', buildId).order('created_at').limit(40),
      db.from('flags').select('note').eq('build_id', buildId).eq('resolved', false).limit(10),
      db.from('artifacts').select('path, updated_at').in('session_id', sids).gt('updated_at', since).limit(30),
    ]);
    const list = (fresh as P[] | null) ?? [];
    if (!list.length) return { ok: false, reason: 'nothing new' };

    const exchanges = list.map((p) => {
      const q = p.held ? '(a private prompt, hidden by the privacy filter)' : p.text.slice(0, 1500);
      const a = (p.response ?? '').slice(0, 2500);
      return `[${who.get(p.session_id)}] PROMPT: ${q}\nCLAUDE: ${a}`;
    }).join('\n\n---\n\n');

    const context = [
      `Vessel (project): ${b.title}${b.description ? ` — ${b.description}` : ''}`,
      b.note ? `The crew's own note on where it stands:\n${b.note}` : '',
      b.mate_standing ? `Your previous "where it stands":\n${b.mate_standing}` : '(This is your first log entry for this Vessel.)',
      todos?.length ? `To-do list:\n${todos.map((t) => `- [${t.done ? 'x' : ' '}] ${t.text}`).join('\n')}` : '',
      flags?.length ? `Open flags from spotters:\n${flags.map((f) => `- ${f.note ?? 'look here'}`).join('\n')}` : '',
      files?.length ? `Files written since last time: ${files.map((f) => f.path).join(', ')}` : '',
    ].filter(Boolean).join('\n\n');

    const system = `You are the First Mate aboard a Tugboat Vessel: a small team building something together with Claude.
You keep the ship's log so anyone can catch up in ten seconds. Be concrete and plain; name people; no fluff, no emoji, no praise.
Reply with ONLY a JSON object: {"standing": string, "entry": string}
- "standing": where the project stands now, as 3-6 short markdown bullets, each starting with one of "Works:", "Next:", "Open question:", or "Watch out:". Carry forward what's still true from the previous standing; drop what's done or stale.
- "entry": one or two sentences (max 280 characters) on what happened in the exchanges below, e.g. "Ben got the Slack post working; the cron still runs in UTC."`;

    const res = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-api-key': key, 'anthropic-version': '2023-06-01' },
      body: JSON.stringify({
        model: MODEL,
        max_tokens: 900,
        system,
        messages: [{ role: 'user', content: `${context}\n\nNew exchanges since your last entry (oldest first):\n\n${exchanges}` }],
      }),
    });
    if (!res.ok) {
      console.log('first mate: anthropic status', res.status);
      return { ok: false, reason: `Claude API ${res.status}` };
    }
    const out = await res.json();
    const text: string = (out?.content ?? []).filter((c: { type: string }) => c.type === 'text').map((c: { text: string }) => c.text).join('');
    const m = text.match(/\{[\s\S]*\}/);
    let parsed: { standing?: string; entry?: string } = {};
    try { parsed = m ? JSON.parse(m[0]) : {}; } catch { /* fall through */ }
    const standing = String(parsed.standing ?? '').trim().slice(0, 4000);
    const entry = String(parsed.entry ?? '').trim().slice(0, 1200);
    if (!standing && !entry) return { ok: false, reason: 'unreadable reply' };
    const stamp = new Date().toISOString();
    if (entry) await db.from('mate_entries').insert({ build_id: buildId, text: entry, prompts_covered: list.length });
    await db.from('builds').update({ ...(standing ? { mate_standing: standing } : {}), mate_at: stamp }).eq('id', buildId);
    return { ok: true };
  } finally {
    await db.from('builds').update({ mate_claim: null }).eq('id', buildId);
  }
}
