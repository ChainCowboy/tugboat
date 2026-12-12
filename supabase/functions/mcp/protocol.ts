// The Model Context Protocol, just enough of it: a stateless JSON-RPC endpoint over HTTP ("Streamable HTTP"),
// answering with plain JSON. No sessions, no server-sent events: every tool call stands on its own.

export const VERSIONS = ['2025-06-18', '2025-03-26', '2024-11-05'];

export type Rpc = { jsonrpc?: string; id?: string | number | null; method?: string; params?: Record<string, unknown> };
export type Tool = {
  name: string;
  title: string;
  description: string;
  inputSchema: Record<string, unknown>;
  annotations?: Record<string, unknown>;
};
/** What a tool hands back: text for Claude to read. `error` marks it as a failed call Claude should react to. */
export type ToolResult = { text: string; error?: boolean };
export type CallTool = (name: string, args: Record<string, unknown>) => Promise<ToolResult>;

/** Thrown inside a tool for a problem the builder (or Claude) can fix: shown to Claude as the tool's answer. */
export class Oops extends Error {}

export const ok = (id: Rpc['id'], result: unknown) => ({ jsonrpc: '2.0', id: id ?? null, result });
export const fail = (id: Rpc['id'], code: number, message: string) => ({ jsonrpc: '2.0', id: id ?? null, error: { code, message } });

export async function answer(msg: Rpc, tools: Tool[], instructions: string, call: CallTool): Promise<unknown | null> {
  if (!msg || typeof msg !== 'object' || typeof msg.method !== 'string') return fail(msg?.id, -32600, 'Invalid request');
  const isNote = msg.id === undefined || msg.id === null;
  switch (msg.method) {
    case 'initialize': {
      const asked = String((msg.params as { protocolVersion?: string } | undefined)?.protocolVersion ?? '');
      return ok(msg.id, {
        protocolVersion: VERSIONS.includes(asked) ? asked : VERSIONS[0],
        capabilities: { tools: { listChanged: false } },
        serverInfo: { name: 'tugboat', title: 'Tugboat', version: '1.0.0' },
        instructions,
      });
    }
    case 'ping':
      return ok(msg.id, {});
    case 'tools/list':
      return ok(msg.id, { tools });
    case 'tools/call': {
      const p = (msg.params ?? {}) as { name?: string; arguments?: Record<string, unknown> };
      const name = String(p.name ?? '');
      if (!tools.some((t) => t.name === name)) return fail(msg.id, -32602, `No tool called ${name}`);
      let r: ToolResult;
      try {
        r = await call(name, p.arguments && typeof p.arguments === 'object' ? p.arguments : {});
      } catch (e) {
        r = { text: e instanceof Oops ? e.message : 'Tugboat hit a snag doing that. Try again in a moment.', error: true };
        if (!(e instanceof Oops)) console.log('tool failed:', name, e instanceof Error ? e.message : 'unknown');
      }
      return ok(msg.id, { content: [{ type: 'text', text: r.text }], isError: !!r.error });
    }
    default:
      if (msg.method.startsWith('notifications/') || isNote) return null; // nothing to say back
      return fail(msg.id, -32601, `Method not found: ${msg.method}`);
  }
}
