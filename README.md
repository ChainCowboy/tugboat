# Tugboat

Watch teammates build with Claude Code, live. Builders work in Claude Code as usual; Tugboat shows their
prompts, Claude's answers and the files Claude writes ("artifacts") to teammates, who chat and suggest the
next prompt. Builders rank by **verified ships**; viewers earn **assists** when a builder uses their suggestion.

```
Builder's machine                         Supabase                               Vercel
Claude Code ──hooks──> tugboat.mjs ──HTTPS──> ingest function ──> Postgres ──realtime──> Tugboat web app
                       (scrubs secrets)       (checks key, scrubs     (row-level           (Watch, Team, Build,
                                               again, saves)           security)            Leaderboard)
```

Nothing is shown unless the builder has pressed **Go live** on the site, and `node ~/.tugboat/tugboat.mjs off` pauses sending at any time.

---

## Set it up (about 20 minutes, once)

### 1. Supabase

1. Create a project at supabase.com.
2. **Database:** open **SQL Editor**, paste all of `supabase/migrations/20261208000000_init.sql`, and run it.
   (Or with the CLI: `npx supabase link --project-ref <ref>` then `npx supabase db push`.)
3. **Limit sign-ups to your company** (run in SQL Editor, with your domain):
   ```sql
   update app_config set allowed_email_domain = 'yourcompany.com';
   ```
4. **Google sign-in:** Authentication → Sign In / Providers → Google → enable. It needs an OAuth client from
   Google Cloud Console (APIs & Services → Credentials → OAuth client ID, type "Web application") with this
   authorized redirect URI: `https://<your-project-ref>.supabase.co/auth/v1/callback`.
5. **Redirects:** Authentication → URL Configuration. Set **Site URL** to your Vercel URL and add
   `https://<your-vercel-domain>/auth/callback` under Redirect URLs. (Add `http://localhost:3000/auth/callback` for local dev.)
6. **Deploy the ingest function** (the hook posts here; it uses Tugboat keys, so JWT checks are off):
   ```bash
   npm install
   npx supabase login
   npx supabase link --project-ref <your-project-ref>
   npm run deploy:ingest
   ```
   `deploy:ingest` copies the privacy filter into the function, then deploys it with JWT checks off.

   **No terminal?** Paste it in the browser instead: Supabase → Edge Functions → Deploy a new function →
   Via Editor. Name it `ingest`, replace the starter code with all of `supabase/dashboard/ingest.ts`
   (a one-file build of the same function), deploy, then open the function's **Details** and turn **off**
   "Verify JWT". After changing the function or the filter, run `npm run bundle:ingest` and commit.

### 2. Vercel

1. Import this GitHub repo as a new project (framework: Next.js; defaults are fine).
2. Add two environment variables from Supabase → Project Settings → API:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY` (the **anon / publishable** key, never the service-role key)
3. Deploy. Then finish step 1.5 with the real Vercel URL.

### 3. Each builder (two minutes)

On the site, go to **Build → Connect Claude Code**, press **Make a key**, and run the command shown. It
downloads `tugboat.mjs` from your Tugboat site, asks for the key, and adds three hooks to `~/.claude/settings.json`
(a backup is saved next to it). Restart Claude Code. Then press **Go live**.

| Command | What it does |
|---|---|
| `node ~/.tugboat/tugboat.mjs status` | Says whether you're connected and live |
| `node ~/.tugboat/tugboat.mjs off` / `on` | Pause / resume sending |
| `node ~/.tugboat/tugboat.mjs uninstall` | Removes the hooks |

---

## What gets sent, and what doesn't

| Hook | Sends |
|---|---|
| `UserPromptSubmit` | The prompt, scrubbed, and an estimated typing speed |
| `Stop` | Claude's final answer for that turn (text only), scrubbed, and the model name, read from the local transcript |
| `PostToolUse` on `Write`, `Edit`, `MultiEdit`, `NotebookEdit` | The file Claude changed, scrubbed, with a project-relative path |

- **Privacy filter** (`packages/filter`, 88 tests): API keys and tokens for the major providers, JWTs, auth
  headers, passwords in URLs, `SECRET=…` style assignments, private keys, unknown high-entropy tokens, emails,
  phone numbers, card numbers, SSNs, IP addresses and home folders (`/Users/you` → `~`). It runs on the
  builder's machine **and again** in the ingest function. Prompts with a private key, card number, SSN or an
  unknown token are **held**: viewers see "Private prompt".
- **Files never shown:** `.env*`, keys and certificates, `id_rsa` and friends, `.npmrc`/`.netrc`/credentials files, anything over 200 KB, binaries.
- **Limits:** it can't catch a secret with no recognizable shape (a plain-English password, say), encoded or
  split-up secrets, people's names or street addresses. Add client or project names to `denylist` in
  `~/.tugboat/config.json` to always redact them. Tool output (terminal results) is never sent.
- **Private projects** are enforced by Postgres row-level security: people who weren't invited can't read them,
  even with the API directly. Leaderboards count private ships as totals only.
- **Typing speed** is an estimate (prompt length over the time since Claude last finished); hooks can't see keystrokes.
- **HTML artifacts** can be previewed in a sandboxed frame with no access to Tugboat, cookies or the parent page.

## Rankings

- **Builders:** "Ship it" on the Build page (or <kbd>K</kbd>) records what works now. It counts as **verified**
  once two people other than the builder vouch for it on the Leaderboard.
- **Viewers:** an **assist** when a builder hits "Use prompt" on their suggestion: 1 point, or 3 if that session
  goes on to a verified ship.

## Keyboard

`1` Watch · `2` Team · `3` Build · `4` Leaderboard · `N`/`→` next build · `F` feed · `A` artifacts ·
`[` `]` previous/next file · `P` preview HTML · `/` chat · `S` suggest · `U` use newest suggestion ·
`K` ship it · `E` end session · `?` all shortcuts

## Develop

```bash
cp .env.example .env.local   # fill in the two values
npm install
npm run dev                  # http://localhost:3000
npm test                     # privacy filter + hook tests
npm run build                # also rebuilds public/tugboat.mjs from hooks/src
```

The filter lives once in `packages/filter/filter.ts`. After changing it, run `npm run sync:filter` to copy it
into the edge function, then redeploy the function.

```
app/                      Next.js pages (watch, team, session, build, leaderboard, login)
components/               Session view, artifacts viewer, chat, data hooks
hooks/src/tugboat.ts      Claude Code hook + setup CLI (built to public/tugboat.mjs)
packages/filter/          Privacy filter and its tests
supabase/migrations/      Schema, row-level security, functions, realtime
supabase/functions/ingest The only way prompts, answers and artifacts get in
```
