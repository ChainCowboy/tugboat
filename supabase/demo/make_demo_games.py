#!/usr/bin/env python3
"""Writes demo_games.sql: a busy Boardwalk for the demo crew.

Run demo_crew.sql first (the 12 demo builders), then demo_games.sql. It adds 36 demo players, ~22 real playable
games (games_kit.py), their Voyages, prompts, launches (signed off by people who played them), hundreds of runs,
high scores, stars, forks, sea-trial notes and follows. Everything is dated relative to when you run it.
Every account is @tugboat-demo.invalid, so demo_crew_remove.sql removes all of it. Safe to run again: it clears its own rows first.
"""
import json, os, random, re, uuid
import games_kit as kit

random.seed(42)
NS = uuid.UUID('6f1c1b8e-0d4a-4f43-9a52-7d1de6a0b1a1')
U = lambda *parts: str(uuid.uuid5(NS, '/'.join(map(str, parts))))
q = lambda s: "'" + str(s).replace("'", "''") + "'"
ago = lambda hours: f"now() - interval '{round(hours, 2)} hours'"
HERE = os.path.dirname(os.path.abspath(__file__))

BUILDERS = ['mara', 'dev', 'priya', 'theo', 'june', 'sam', 'ines', 'kofi', 'lena', 'rafa', 'aiko', 'cole']
PLAYERS = [
    ('nina', 'Nina Alvarez'), ('omar', 'Omar Haddad'), ('bea', 'Bea Lindgren'), ('jules', 'Jules Moreau'), ('tariq', 'Tariq Nasser'),
    ('wren', 'Wren Calloway'), ('ike', 'Ike Obi'), ('maya', 'Maya Chen'), ('luca', 'Luca Romano'), ('zoe', 'Zoe Hart'),
    ('ravi', 'Ravi Menon'), ('tess', 'Tess Doyle'), ('kai', 'Kai Nakamura'), ('ada', 'Ada Brooks'), ('felix', 'Felix Wagner'),
    ('sofia', 'Sofía Reyes'), ('ben', 'Ben Adler'), ('iris', 'Iris Vance'), ('mo', 'Mo Farouk'), ('hana', 'Hana Sato'),
    ('eli', 'Eli Stone'), ('greta', 'Greta Holm'), ('dante', 'Dante Ruiz'), ('pia', 'Pia Kowalski'), ('noah', 'Noah Fischer'),
    ('lila', 'Lila Grant'), ('sven', 'Sven Berg'), ('amara', 'Amara Eze'), ('quinn', 'Quinn Avery'), ('rosa', 'Rosa Bianchi'),
    ('yuki', 'Yuki Mori'), ('caleb', 'Caleb West'), ('nell', 'Nell Fraser'), ('oscar', 'Oscar Lindh'), ('vera', 'Vera Novak'), ('jay', 'Jay Patel'),
]
BIOS = ['Here for the high scores.', 'Weekend game jammer.', 'I break games so you don’t have to.', 'Speedrunner, mostly of my lunch break.',
        'Collects pennants. Ask me about Reef Hopper.', 'Playtester at heart.', 'Making tiny games with friends.', 'Retro everything.',
        'Will fork your game and make it harder.', 'I sea-trial everything once.', 'Pixel art enjoyer.', 'Casual. Competitive about Crate Stack.']

# The games: (id, kit key, title, builder, overrides, launches, players, launched hours ago, score range, lower is better)
GAMES = [
    ('harbor-tag', None, 'Harbor Tag', 'kofi', {}, 2, 34, 140, (8, 55)),
    ('gull-dodge', 'gull-dodge', 'Gull Dodge', 'june', {}, 2, 41, 300, (80, 920)),
    ('buoy-breaker', 'buoy-breaker', 'Buoy Breaker', 'kofi', {}, 1, 27, 230, (60, 640)),
    ('reef-hopper', 'reef-hopper', 'Reef Hopper', 'mara', {}, 3, 52, 410, (1, 38)),
    ('crate-stack', 'crate-stack', 'Crate Stack', 'sam', {}, 1, 30, 180, (3, 31)),
    ('kraken-snake', 'kraken-snake', 'Kraken Snake', 'theo', {}, 2, 36, 260, (3, 44)),
    ('tide-racer', 'tide-racer', 'Tide Racer', 'cole', {}, 1, 22, 90, (120, 1600)),
    ('fish-frenzy', 'fish-frenzy', 'Fish Frenzy', 'aiko', {}, 1, 25, 120, (9, 47)),
    ('signal-flags', 'signal-flags', 'Signal Flags', 'ines', {}, 1, 14, 70, (3, 16)),
    ('pirate-pong', 'pirate-pong', 'Pirate Pong', 'dev', {}, 1, 18, 200, (1, 7)),
    ('cannon-cove', 'cannon-cove', 'Cannon Cove', 'rafa', {}, 2, 20, 150, (1, 13)),
    ('lighthouse-beam', 'lighthouse-timing', 'Lighthouse Beam', 'lena', {}, 1, 16, 50, (2, 26)),
]
# Forks: a player's own version of a launched game (a tuned variant), still in their shipyard or launched themselves.
FORKS = [
    ('reef-hopper', 'jules', 'Reef Hopper Midnight', {'title': 'Reef Hopper Midnight', 'sea': '#0c2236', 'wave': '#15324c', 'reef': '#8a6bd6', 'gravity': 600, 'gap': 84}, True),
    ('reef-hopper', 'maya', 'Reef Hopper Easy Mode', {'title': 'Reef Hopper Easy', 'gravity': 440, 'gap': 110}, False),
    ('gull-dodge', 'tariq', 'Gull Dodge Hurricane', {'title': 'Gull Dodge: Hurricane', 'sea': '#2d3b46', 'wave': '#465866', 'speed': 1.5}, True),
    ('kraken-snake', 'kai', 'Kraken Snake Turbo', {'title': 'Kraken Turbo', 'tick': 0.075, 'body': '#24744a'}, False),
    ('tide-racer', 'zoe', 'Iceberg Slalom', {'title': 'Iceberg Slalom', 'sea': '#9fd3ee', 'wave': '#c9e9f8', 'foe': '#f2f2f2', 'boat': '#e0533f', 'speed': 1.2}, False),
    ('crate-stack', 'felix', 'Crate Stack Night Shift', {'title': 'Crate Stack: Night Shift', 'sea': '#14233a', 'wave': '#1f3350', 'crate': '#e0533f', 'speed': 1.3}, False),
]
# Games still being built (never launched), with a few sea trials.
SHIPYARD = [
    ('pirate-pong', 'priya', 'Pirate Pong Doubles', {'title': 'Pirate Pong Doubles', 'bot': 1.1}, 5),
    ('fish-frenzy', 'rafa', 'Fish Frenzy Night Market', {'title': 'Fish Frenzy: Night Market', 'sea': '#1c2b44', 'fish': '#ff7a8f', 'time': 40}, 3),
    ('signal-flags', 'lena', 'Semaphore School', {'title': 'Semaphore School'}, 2),
    ('cannon-cove', 'ben', 'Cannon Cove Storm', {'title': 'Cannon Cove: Storm', 'sea': '#6f8fa6'}, 4),
]
PROMPTS = {
    'default': [('Make a little 8-bit {t} game in one HTML file. Keyboard and touch.', 'Done: one HTML file with a canvas, keyboard and touch controls, and a title screen.'),
                ('Make it harder the longer you survive, and add a best score.', 'It now speeds up over time, and keeps your best score for the session.'),
                ('Hook it up to Tugboat: report score, deaths and game over.', 'Added Tugboat.score, Tugboat.died with where it happened, and Tugboat.over at the end.'),
                ('Add little sound effects and a game over screen.', 'Added beeps for points and a buzz on game over, plus a game over screen with your score.')],
}
NOTES = ['The first {x} feels a bit too hard. Can it ease in?', 'Love it. Could the {x} be easier to see on a phone?', 'Add a combo bonus for streaks!',
         'Got stuck at the same {x} three times, maybe randomize it more?', 'Sound is great. Can we get a mute button?', 'Please add a two-player mode!']


def main():
    out = ['-- Tugboat demo games: generated by make_demo_games.py. Run demo_crew.sql first. Remove with demo_crew_remove.sql.', 'begin;']
    # clear our own rows (demo players' accounts cascade; builders' Voyages and launches by id)
    ids_b, ids_s, ids_p = [], [], []
    def reg(lst, x): lst.append(x); return x
    body = []

    # players
    sys_faces = __import__('make_faces')  # draws the builders' faces again (same seed) and gives us face()
    random.seed(42)
    faces_dir = os.path.join(HERE, '..', '..', 'public', 'art', 'faces')
    users = []
    for i, (h, name) in enumerate(PLAYERS):
        uid = U('player', h)
        users.append(uid)
        spec = (random.randrange(6), random.randrange(8), random.choice(['short', 'long', 'bob', 'curly', 'buzz', 'bun', 'bangs']),
                random.sample(['glasses', 'beard', 'earring', 'cap'], random.choice([0, 0, 1, 1, 2])), random.randrange(6))
        open(os.path.join(faces_dir, h + '.svg'), 'w').write(sys_faces.face(*spec))
        joined = 24 * random.randint(3, 30)
        body.append(f"  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) values ({q(uid)}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', {q(h + '@tugboat-demo.invalid')}, '', '{{\"provider\":\"demo\"}}', {q(json.dumps({'full_name': name, 'demo': True}))}, {ago(joined)}, {ago(joined)}, '', '', '', '');")
        body.append(f"  update public.profiles set handle = {q(h)}, bio = {q(random.choice(BIOS))}, avatar_url = {q('/art/faces/' + h + '.svg')}, created_at = {ago(joined)} where id = {q(uid)};")
    out.append('delete from auth.users where email in (' + ', '.join(q(h + '@tugboat-demo.invalid') for h, _ in PLAYERS) + ');')
    out.append('do $demo$\ndeclare dom text;\nbegin\n  select allowed_email_domain into dom from public.app_config where id = 1;\n  update public.app_config set allowed_email_domain = null where id = 1;')
    out += body
    out.append('  update public.app_config set allowed_email_domain = dom where id = 1;\nend $demo$;')

    B = lambda h: f"(select id from public.profiles where handle = {q(h)})"
    P = lambda h: q(U('player', h)) if h in dict(PLAYERS) else B(h)
    rows = []
    everyone = BUILDERS + [h for h, _ in PLAYERS]

    def voyage(key, title, owner, hours, description):
        bid = reg(ids_b, U('build', key)); sid = reg(ids_s, U('session', key))
        rows.append(f"insert into public.builds (id, title, description, created_by, visibility, status, created_at, updated_at) values ({q(bid)}, {q(title)}, {q(description)}, {owner}, 'public', 'open', {ago(hours + 6)}, {ago(max(1, hours - 3))});")
        rows.append(f"insert into public.build_members (build_id, user_id, role, joined_at) values ({q(bid)}, {owner}, 'owner', {ago(hours + 6)}) on conflict do nothing;")
        rows.append(f"insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, prompt_count, build_id) values ({q(sid)}, {owner}, {q(title)}, 'public', false, {ago(hours + 5)}, {ago(hours + 1)}, {ago(hours + 1)}, 'claude-opus-5-5', 4, {q(bid)});")
        for n, (pt, rt) in enumerate(PROMPTS['default'], 1):
            rows.append(f"insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ({q(U('prompt', key, n))}, {q(sid)}, {n}, {q(pt.format(t=title))}, {q(rt)}, 'claude-opus-5-5', 'done', {ago(hours + 5 - n * .7)}, {ago(hours + 5 - n * .7 - .05)});")
        return bid, sid

    runs = []  # (handle, artifact id or None, launch id or None, score, seconds, deaths, hours ago)
    def plays_for(target_col, target_id, players, runs_hi, rng, hours, sid_note=''):
        lo, hi = rng
        for h in players:
            for r in range(random.randint(1, runs_hi)):
                skill = random.random() ** 1.6
                score = int(round(lo + (hi - lo) * skill * random.uniform(.55, 1.0)))
                runs.append((h, target_id if target_col == 'artifact_id' else None, target_id if target_col == 'published_id' else None,
                             score, random.randint(20, 240), random.randint(0, 4), round(random.uniform(1, max(2, hours)), 2)))

    harbor_tag = open(os.path.join(HERE, 'harbor-tag.html')).read()  # the real multiplayer Harbor Tag

    launched = {}
    for gid, key, title, owner_h, over, launches, nplayers, hours, rng in GAMES:
        owner = B(owner_h)
        content = harbor_tag if key is None else kit.html(key, over)
        if content is None: continue
        bid, sid = voyage(gid, title, owner, hours, f'Building {title} with the crew.')
        file = gid + '.html'
        aid = U('art', gid)
        rows.append(f"insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ({q(aid)}, {q(sid)}, {q(file)}, 'html', {q(content)}, {len(content.encode())}, {3 + launches * 2}, 4, {ago(hours + 4)}, {ago(hours - 1)});")
        pool = random.sample(everyone, k=min(len(everyone), nplayers + 2))
        pool = [h for h in pool if h != owner_h][:nplayers]
        # sea trials before launch (these are the people who can sign off)
        testers = pool[:4]
        plays_for('artifact_id', aid, testers, 3, rng, hours + 4)
        pubs = []
        for v in range(launches):
            pid = reg(ids_p, U('pub', gid, v))
            at = hours - v * (hours / (launches + .5))
            lines = content.count('\n') + 1
            rows.append(f"insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ({q(pid)}, {owner}, {q(sid)}, {q(title)}, 'file', {q(file)}, 'html', (select content from public.artifacts where id = {q(aid)}), 'public', {ago(at)});")
            for j, h in enumerate(testers[:2]):
                rows.append(f"insert into public.inspections (published_id, user_id, captain_id, captain_stars, note, created_at) values ({q(pid)}, {P(h)}, {owner}, 0, {q(random.choice(['Played it, ship it!', 'So good. Launch!', 'Smooth now. Go.', None]))}, {ago(at + .2)}) on conflict do nothing;".replace("'None'", 'null'))
            pubs.append((pid, at))
        launched[gid] = (pubs[-1][0], content, rng)
        # runs on the launches, mostly the newest
        for pid, at in pubs:
            share = pool if pid == pubs[-1][0] else pool[: max(3, len(pool) // 3)]
            plays_for('published_id', pid, share, 5, rng, at)
        for h in random.sample(pool, k=min(len(pool), max(2, nplayers // 3))):
            rows.append(f"insert into public.stars (published_id, user_id, created_at) values ({q(pubs[-1][0])}, {P(h)}, {ago(random.uniform(1, pubs[-1][1]))}) on conflict do nothing;")
        # sea-trial notes in the crew chat, some used
        for k in range(random.randint(1, 3)):
            h = random.choice(testers)
            used = random.random() < .5
            note = random.choice(NOTES).format(x=random.choice(['level', 'jump', 'wave', 'gap', 'turn']))
            rows.append(f"insert into public.chat_messages (id, build_id, user_id, body, is_suggestion, used, source, artifact_id, created_at) values ({q(U('note', gid, k))}, {q(bid)}, {P(h)}, {q('Sea-trial note on ' + file + ': ' + note)}, true, {str(used).lower()}, 'playtest', {q(aid)}, {ago(hours + 2 - k * .3)});")

    # forks
    for src, h, title, over, launch in FORKS:
        if src not in launched: continue
        src_pid, _, rng = launched[src]
        key = next(g[1] for g in GAMES if g[0] == src)
        hours = random.uniform(10, 60)
        fid = 'fork-' + h + '-' + src
        bid, sid = voyage(fid, title, P(h), hours, f'Forked from {next(g[2] for g in GAMES if g[0] == src)}.')
        rows.append(f"update public.builds set forked_from_release = {q(src_pid)} where id = {q(bid)};")
        content = kit.html(key, over)
        file = re.sub(r'[^a-z0-9]+', '-', title.lower()).strip('-') + '.html'
        aid = U('art', fid)
        rows.append(f"insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ({q(aid)}, {q(sid)}, {q(file)}, 'html', {q(content)}, {len(content.encode())}, {random.randint(2, 6)}, 4, {ago(hours + 4)}, {ago(hours - .5)});")
        friends = random.sample(everyone, 6)
        plays_for('artifact_id', aid, friends[:3], 3, rng, hours)
        if launch:
            pid = reg(ids_p, U('pub', fid))
            at = hours * .5
            rows.append(f"insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ({q(pid)}, {P(h)}, {q(sid)}, {q(over.get('title', title))}, 'file', {q(file)}, 'html', (select content from public.artifacts where id = {q(aid)}), 'public', {ago(at)});")
            for f in friends[:2]:
                rows.append(f"insert into public.inspections (published_id, user_id, captain_id, captain_stars, note, created_at) values ({q(pid)}, {P(f)}, {P(h)}, 0, null, {ago(at + .1)}) on conflict do nothing;")
            plays_for('published_id', pid, friends, 3, rng, at)

    # games still in the shipyard
    for src, h, title, over, n in SHIPYARD:
        key = next(g[1] for g in GAMES if g[0] == src)
        rng = next(g[8] for g in GAMES if g[0] == src)
        hours = random.uniform(2, 30)
        yid = 'yard-' + h + '-' + src
        bid, sid = voyage(yid, title, P(h), hours, 'A new game in the shipyard.')
        content = kit.html(key, over)
        aid = U('art', yid)
        rows.append(f"insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ({q(aid)}, {q(sid)}, {q(re.sub(r'[^a-z0-9]+', '-', title.lower()).strip('-') + '.html')}, 'html', {q(content)}, {len(content.encode())}, {random.randint(2, 9)}, 4, {ago(hours + 3)}, {ago(hours - .3)});")
        plays_for('artifact_id', aid, random.sample(everyone, n), 3, rng, hours)

    # every run in a few bulk inserts (the fill trigger is paused so the runs keep their own dates)
    rows.append('alter table public.plays disable trigger plays_fill;')
    for i in range(0, len(runs), 400):
        chunk = runs[i:i + 400]
        vals = ',\n'.join(f"({q(h)},{q(a) if a else 'null'},{q(p) if p else 'null'},{sc},{sec},{d},{hh})" for h, a, p, sc, sec, d, hh in chunk)
        rows.append('insert into public.plays (user_id, artifact_id, published_id, session_id, edits, score, seconds, deaths, playing, created_at, updated_at)\n'
                    'select pr.id, v.a::uuid, v.p::uuid, coalesce((select session_id from public.artifacts where id = v.a::uuid), (select session_id from public.published where id = v.p::uuid)),\n'
                    '  (select edits from public.artifacts where id = v.a::uuid), v.s, v.sec, v.d, false, now() - make_interval(secs => v.hh * 3600), now() - make_interval(secs => v.hh * 3600 - v.sec)\n'
                    f'from (values\n{vals}) v(h, a, p, s, sec, d, hh) join public.profiles pr on pr.handle = v.h;')
    rows.append('alter table public.plays enable trigger plays_fill;')

    # follows: players follow the builders whose games they like, and a few each other
    for h, _ in PLAYERS:
        for b in random.sample(BUILDERS, random.randint(1, 4)):
            rows.append(f"insert into public.follows (follower_id, followee_id, created_at) values ({P(h)}, {B(b)}, {ago(random.uniform(5, 300))}) on conflict do nothing;")
        for o in random.sample([x for x, _ in PLAYERS if x != h], random.randint(0, 3)):
            rows.append(f"insert into public.follows (follower_id, followee_id, created_at) values ({P(h)}, {P(o)}, {ago(random.uniform(5, 300))}) on conflict do nothing;")

    # clear this script's rows from a previous run (builders' Voyages and launches; players cascade with their accounts)
    out.insert(2, 'delete from public.published where id in (' + ', '.join(map(q, ids_p)) + ');')
    out.insert(3, 'delete from public.sessions where id in (' + ', '.join(map(q, ids_s)) + ');')
    out.insert(4, 'delete from public.builds where id in (' + ', '.join(map(q, ids_b)) + ');')
    out += rows
    out.append('commit;')
    open(os.path.join(HERE, 'demo_games.sql'), 'w').write('\n'.join(out) + '\n')
    print('wrote demo_games.sql:', len(rows), 'rows,', len(PLAYERS), 'players,', len(GAMES) + len(FORKS) + len(SHIPYARD), 'games')


if __name__ == '__main__':
    main()
