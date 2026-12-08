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
7. **Live typing** (for the Mac helper): run `supabase/migrations/20261208100000_live_typing.sql` in the SQL Editor
   too. It's safe to run more than once.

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

### 4. Stream from the Claude app or claude.ai (Mac helper, optional)

The hooks cover Claude Code. To stream from the **Claude desktop app** or **claude.ai in Chrome, Arc, Brave,
Edge or Safari**, including live typing, each builder installs the Tugboat Helper (Mac only for now):

```bash
git clone https://github.com/ChainCowboy/tugboat.git && cd tugboat/helper && ./install.sh
```

It builds on your Mac (macOS asks once to install Apple's free command line tools), puts **Tugboat Helper** in
`~/Applications`, and shows a ferry icon in the menu bar. Turn it on under System Settings → Privacy & Security →
Accessibility. Teammates who'd rather not build it can download the app from this repo's **Actions** tab
("Mac helper" → latest run → TugboatHelper) and approve the "unidentified developer" warning once.

- Reads only the front Claude window: the message box as you type and the conversation as Claude replies.
- Sends nothing unless you're live on the site.
- **Live, with no added delay.** Scrubbing happens on your Mac before anything is sent, a word that could be the start of a key or password shows as `▒▒▒` until it is complete, and the server scrubs again. To add a cushion, raise `DELAY` in `helper/Sources/TugboatHelper/main.swift`.
  Half-typed keys and passwords show as `▒▒▒`; pasted text never streams live.
- **Go dark: ⌃⌥D** (or the menu). Typing stops streaming and viewers see a "Dark" badge until you press it again.
- Typing speed is measured from real keystrokes (pastes excluded).
- If it stops picking things up after a Claude app update, choose **Save window layout for troubleshooting** in its
  menu. It saves the window's structure, with button labels but no conversation text, to `~/.tugboat/ax-outline.txt`.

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
