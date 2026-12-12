# Tugboat handoff

Everything a fresh Claude needs to keep building Tugboat with Evan. Read this first, then `CLAUDE.md`.
Written 2026-12-11, at commit `9bc515b` and after. The repo is the source of truth; this file explains it.

---

## 1. What Tugboat is (in one breath)

**A game-first multiplayer site where friends build games with Claude, play them while they're being built, and
launch them.** A builder works in Claude as usual, with **the Tugboat connector** added (since 2026-12-12; it replaced
the Mac menu-bar "tug"). Claude publishes each playable version to the builder's Voyage in batches, where their crew
plays the half-built game ("sea trials"), leaves fixes, and gets credited when Claude uses them and when it launches.

The core loop, which every new feature should strengthen and never break:
**watch it being built → play it half-finished → tell the captain what to fix → see your name in the credits → fork it.**

**The connector** (`supabase/functions/mcp`, a stateless MCP server): a builder gets a connector link on the Build page
(`…/functions/v1/mcp/<tug_ key>`), adds it in Claude under Settings → Connectors → Add custom connector, and Claude
gets five tools: `tugboat_voyages`, `tugboat_open` (also how forks get picked up), `tugboat_publish` (files + a note
for the crew + `fixes_used` ids to credit), `tugboat_crew_fixes`, `tugboat_launch`. Its `initialize` instructions teach
Claude the game SDK. Connector legs are sessions with `live = false` (updates come in batches, not streams); a
builder's publishes within 6 hours share a leg. Decided with Evan: **the connector is the only way in**. The Mac
helper, the `ingest` function, ON AIR and the tug onboarding are retired (code still in the repo; remove gradually).

## 2. Who you're working with

- **Evan Kirkham**, CEO of Outlier (outlier.bet), Austin. Tugboat is his own project.
- Big-picture thinker, not detail-oriented. **Likes analogies** and **being asked clarifying questions**.
- **Standing rule: always give a hyperlink to any file, page or place you ask him to open** (repo files as
  commit-pinned GitHub links, the Supabase SQL editor, dashboards).
- He tests on the live site and sends screenshots. He says what feels wrong in plain words; fix the feeling,
  not just the pixel. He likes things that feel alive (motion, sound, pixel art, nautical charm).
- Keep replies short: what changed, what he needs to do (with links), one question if useful.

## 3. Where things live

| What | Where |
|---|---|
| Repo | https://github.com/ChainCowboy/tugboat (branch `main`; every push deploys) |
| Live site | https://tugboat-topaz.vercel.app (Vercel, auto-deploy from `main`) |
| Supabase project | `fvgyrguqeclcaqfkfjkx` |
| SQL editor | https://supabase.com/dashboard/project/fvgyrguqeclcaqfkfjkx/sql/new |
| Auth providers | https://supabase.com/dashboard/project/fvgyrguqeclcaqfkfjkx/auth/providers |
| Edge Functions | https://supabase.com/dashboard/project/fvgyrguqeclcaqfkfjkx/functions |
| Google sign-in setup | https://console.cloud.google.com/auth/audience (currently **Testing**, friends added as test users) |
| Claude connector | Edge function `mcp`; deployed by pasting `supabase/dashboard/mcp.ts` (Verify JWT **off**) |
| Mac helper (retired) | `helper/` (Swift). Was installed at `~/Applications/Tugboat Helper.app` |

## 4. Stack and layout

- **Next.js 15 App Router + React 19**, TypeScript, one big `app/globals.css` (no CSS framework).
- **Supabase**: Postgres with RLS everywhere, security-definer RPCs for anything cross-user, Realtime
  (postgres_changes + private broadcast/presence channels), Storage (`avatars` bucket), anonymous auth (guests).
- **Edge function `ingest`** (`supabase/functions/ingest`, Deno): the helper and the Claude Code hook post here
  with a Tugboat key; it scrubs secrets and writes prompts/answers/artifacts. `ANTHROPIC_API_KEY` lives only in
  Edge Function secrets (used for the First Mate log).
- **Helper** (`helper/Sources/TugboatHelper/main.swift`): reads only the Claude window via Accessibility, streams
  typing/prompts/replies; log at `~/.tugboat/helper.log` holds no conversation text. Hotkeys ⌃⌥L attach/detach,
  ⌃⌥D go dark. Single-instance guard.
- `app/` routes: `/` Explore (home), `/harbors`, `/build`, `/v/[id]` Voyage room, `/s/[id]` session, `/a/[id]`
  launch page, `/play/[kind]/[id]` full-window game, `/u/[handle]` profile, `/new` What's New, `/shop` Chandlery,
  `/launch/[id]` sign-off, `/map/[id]` Voyage Map, `/login`, `/auth/callback`, `/api/card/[handle]`
  (GitHub README SVG), `/api/badge/[id]` (repo badge SVG), `/api/version` (refresh banner).
- `components/` (~56 files). The big ones: `Explore.tsx` (home), `BuildRoom.tsx` (Voyage room),
  `SessionView.tsx` (feed), `SeaTrial.tsx` (play, scores, rooms, credits, the game SDK), `Arcade.tsx`
  (Boardwalk), `ShippedSea.tsx` (launch parade), `CrowsNest.tsx`, `Profile.tsx`, `WhatsNew.tsx`,
  `TugIntro.tsx` (onboarding + ON AIR pill), `ui.tsx` (Providers, `useMe`, toasts/modals, `guestBlocked`).
- `lib/changelog.ts`: the What's New log (see the rule in `CLAUDE.md`).
- `supabase/demo/`: demo crew and 22 demo games (`games_kit.py` = 8-bit engine + 11 games,
  `make_demo_games.py` → `demo_games.sql`), `demo_crew_remove.sql` removes them. **Evan is keeping the demo crew
  for now** and has told his friend; don't remove them unprompted.

## 5. Vocabulary (use these words in the UI)

- **Tug**: the Mac helper. **Attach / detach** (not "go live"). **ON AIR / Docked · private** pill in the top bar.
- **Voyage**: a project (a build). **Harbor**: a group/crew space. **Captain**: whoever's building.
  **Crew**: people on a Voyage. **On deck**: live right now.
- **Sea trials**: playing a game while it's being built. **Launch / launched**: a finished game release
  (v1, v2…), signed off by crew who actually played it. **Shipyard**: games still being built.
- **The Boardwalk**: the pier of game booths on the home page. **Just launched**: the launch parade.
- **Crow's Nest** (K): the lookout. **Chandlery**: the shop. **Pennants**: achievements.
- Retired: "Vessel" in the UI (still in some code/table names), "Release" (now "Launched"), "Boardwalk Arcade".

## 6. The game SDK (injected into every game page)

`withSdk` in `SeaTrial.tsx` injects `window.Tugboat`: `score(n)`, `died(note)`, `event(kind, note)`, `over()`,
`onReady(fn)`, and `room(name?)` for multiplayer. A page counts as **a game** when its content matches
`Tugboat\s*\??\.\s*(score|died|over|event|room)\s*\(` (`is_game()` in SQL, `isGame` in TS).
Rooms relay through the parent page (`useGameRooms`) on topic `game:a|p:<id>:<room>`; presence picks the host
(first in); limits 30 msg/s, 8 KB; state every 50 ms. Free rooms hold 4 players (`FREE_ROOM`); a Boardwalk night
(`/play/...?night=<id>` while it's on) allows 50. Boardwalk booth previews run an **autopilot** (random key
presses) so they show real play; Evan likes that as is.

## 7. Database: every migration is applied

All 36 files in `supabase/migrations/` have been run on the live project (Evan confirmed on 2026-12-11, no errors),
through `20261212300000_guests.sql`. Anonymous sign-ins are switched **on**. Evan runs migrations himself by
pasting them into the SQL editor, so:
- Write every migration to be **safe to run twice** (`if not exists`, `create or replace`, `drop policy if exists`).
- Give him the commit-pinned GitHub link and the SQL editor link, in order.
- New write paths must respect guests: the guests migration adds **restrictive** "guests cannot add/change/remove"
  policies to every table except `plays`, `session_views`, `nest_cleared`, `nudge_seen`. A new table that guests
  shouldn't write needs the same three policies. Security-definer RPCs bypass RLS: add
  `if public.is_guest() then raise exception ...` inside any that write.
- Useful queries live in migration comments (purchase interest in `purchase_intents`, feedback in
  `log_feedback`).

## 8. How to work (conventions that matter)

- **Commit** as `Tugboat <tugboat@localhost>`, push with `git -c push.negotiate=true push -q origin main`. End
  commit messages with the attribution lines the session asks for.
- **What's New**: every user-visible push gets an entry at the top of `lib/changelog.ts` (plain words, what
  people can now do; `big: true` for headline releases; never change an existing `id`).
- **Check before pushing**: `npx tsc --noEmit -p .` and `npx next build`.
- **Test the database** in pglite (Node, `@electric-sql/pglite` + pgcrypto): create stub roles (`anon`,
  `authenticated`, `service_role`), an `auth` schema with `users` (include `is_anonymous`), `auth.uid()` and
  `auth.jwt()` reading `request.jwt.claim.sub` / `request.jwt.claims`, a `realtime` schema, a `storage` stub
  (`buckets`, `objects`, `storage.foldername`), `create publication supabase_realtime`; then run every migration
  in order, `demo_crew.sql`, `demo_games.sql`, and `set role authenticated` to test RLS as a user or a guest.
- **Test the UI** by bundling a component into a static page with esbuild (aliasing `@/lib/supabase` to a small
  fake client, `next/link`/`next/navigation` to stubs) and screenshotting with Playwright + Chrome. Look at the
  screenshot before saying it works.
- **Don't** paste or ask for secrets in chat (service_role key, DB password, API keys). Vercel only has the anon key.
- **Don't** draw known/copyrighted characters in game art.
- The helper reads only the Claude window. If you need its log, ask Evan to paste `tail -40 ~/.tugboat/helper.log`.

## 9. Gotchas we've hit

- **CSS name collisions** in the single `globals.css`: `.log` (the feed) broke What's New; two `@keyframes drift`
  broke the footer waves; `.empty` and `blink` collided earlier. Prefix new feature classes (`wn-`, `tugd-`,
  `parade-`, `mbar-`) and give keyframes unique names.
- `published.lines` is a generated column: never insert it.
- The launch parade ships are **side-view sprites** (`public/art/{dinghy,sailboat,tug,ferry,cargo}.svg`), all
  facing right, steered by JS with a canvas foam wake. The `public/art/fleet/*` sprites are isometric and
  point down-right: don't use those for anything that sails across the screen.
- Evan reacts badly to anything that *looks* interactive but isn't (the practice switch had to go).
- Google sign-in is in **Testing**: only Google accounts added as test users can use it (max 100). The email
  sign-in link works for anyone. Making it External + In production is the fix when he's ready.
- Guests get an anonymous account automatically (`ui.tsx`); a guest who signs in starts a fresh account (guest
  scores don't carry over; linking would need Supabase manual identity linking). Use `guestBlocked('do X')` at
  the start of any action guests can't take; it shows the sign-in ask.

## 10. Where things stand (Dec 11, 2026)

Just shipped today, all live: sea trials, multiplayer rooms, the Boardwalk (live autopilot booths), launches with
versions and play-to-sign-off, forks, profile game shelves, the Chandlery (dummy paywalls that log purchase
interest, no Stripe), GitHub/X on profiles with a README card and repo badges, the launch parade, What's New with
reactions and comments, Tonight on the Boardwalk, the ship's bell, credits in the Crow's Nest, welcome-back note,
guests, tug onboarding (diagram, self-ticking checklist with a Mac menu-bar mock-up, ON AIR pill), profile photos,
renaming Voyages. Evan is **about to invite his first friend**.

## 10b. Dec 12, 2026: the pivot

Evan decided builders are people who already pay for Claude, so Tugboat stops reading the Claude window and becomes
a **connector** (see section 1): builders keep typing in Claude; games arrive on Tugboat in batches. Forks, credits,
sea trials and launches all stay. Lost on purpose: live typing, the full prompt log, ON AIR. His plan for the toolkit:
**build a flagship game himself inside Tugboat**, and pull out the reusable pieces (saves, ratings, live data) as his
game needs them, rather than designing generic blocks up front. Still to do for the pivot: remove the remaining tug
words and screens (Voyage room's go-live/helm/docked bits, TugIntro, PickItUp, the helper download), maybe OAuth
sign-in for the connector instead of a key in the link.

## 11. What's next (Evan's direction)

Evan wants users to "graduate beyond cartridge games quickly": rich multiplayer with saved settings, inventories,
ELO ratings, matchmaking, live outside data (he imagines a fantasy-football-style game), and graphically rich games.
The proposed **Tugboat game toolkit**, in order (he hasn't picked the first step yet; ask him):
1. `Tugboat.save()` / `load()`: per-player and per-game saved data.
2. `Tugboat.fetch()`: outside data through a Tugboat proxy (keys hidden, rate-limited, cached).
3. Ratings + matchmaking as a built-in service.
4. Voyages backed by GitHub repos + art/sound uploads, for multi-file, engine-based games (Phaser, three.js).
Each step must keep the loop: playable mid-build, forkable, credited.

Smaller open items: real Stripe behind the Chandlery; a CAPTCHA before sharing guests publicly; carrying guest
progress into a new account; making Google sign-in External; deciding what to do with demo players before
strangers arrive.
