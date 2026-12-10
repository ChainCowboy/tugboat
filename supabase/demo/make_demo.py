#!/usr/bin/env python3
"""
Builds supabase/demo/demo_crew.sql: a dozen pretend builders with Harbors, Voyages, legs, prompts, Vessels
(launched, with real pages inside), stars, assists, follows and Voyage Maps, so Tugboat looks lived-in.

Every pretend account has an email at tugboat-demo.invalid (a domain that can never receive mail), so nobody can
sign in as one, and demo_crew_remove.sql deletes them all, and everything they made, in one go.

Run:  python3 supabase/demo/make_demo.py
"""
import json, random, uuid, os, datetime as dt

random.seed(7)
NS = uuid.UUID('5f1c0e2a-7b1d-4c39-9f0e-2a1b7c3d9e10')
def uid(*parts): return str(uuid.uuid5(NS, '/'.join(map(str, parts))))
def q(s): return 'null' if s is None else "'" + str(s).replace("'", "''") + "'"
NOW = dt.datetime(2026, 12, 10, 21, 0, tzinfo=dt.timezone.utc)
def ts(t): return q(t.isoformat())
def ago(days=0, hours=0, minutes=0): return NOW - dt.timedelta(days=days, hours=hours, minutes=minutes)
DOMAIN = 'tugboat-demo.invalid'

# ---------------------------------------------------------------------------------------------------------------
# The crew
# ---------------------------------------------------------------------------------------------------------------
PEOPLE = [
  ('mara',    'Mara Lindqvist',  'Design engineer. Ships small tools that make teams faster.'),
  ('dev',     'Devon Okafor',    'Backend by day, toy apps by night. Ask me about queues.'),
  ('priya',   'Priya Raman',     'Product lead. I prompt in bullet points.'),
  ('theo',    'Theo Marchetti',  'Data viz + maps. If it has coordinates, I want it.'),
  ('june',    'June Park',       'Front-end craftsperson. Pixel-perfect or bust.'),
  ('sam',     'Sam Whitfield',   'Ops nerd. Automating my own job, one script at a time.'),
  ('ines',    'Inés Carvalho',   'Writer turned builder. Docs are a product.'),
  ('kofi',    'Kofi Mensah',     'Game jams, physics toys, anything with a frame loop.'),
  ('lena',    'Lena Hoffmann',   'Analyst. Spreadsheets became web apps and I never went back.'),
  ('rafa',    'Rafael Duarte',   'Founder. Building the plane while Claude flies it.'),
  ('aiko',    'Aiko Tanaka',     'Accessibility first. Keyboard shortcuts for everything.'),
  ('cole',    'Cole Brennan',    'Sales engineer who learned to love the terminal.'),
]
P = {h: uid('user', h) for h, _, _ in PEOPLE}
WPM = {h: random.randint(48, 104) for h, _, _ in PEOPLE}

HARBORS = [
  ('night-shift-labs', 'Night Shift Labs', 'Builders who do their best work after dark.', 'mara', ['mara', 'dev', 'kofi', 'june', 'aiko']),
  ('pine-street', 'Pine Street Studio', 'A design-and-data studio that ships every Friday.', 'theo', ['theo', 'lena', 'ines', 'priya']),
  ('gulf-coast-guild', 'Gulf Coast Guild', 'Ops, sales and founders automating the boring parts.', 'rafa', ['rafa', 'sam', 'cole', 'priya']),
]

# ---------------------------------------------------------------------------------------------------------------
# Vessels: real little pages, in sizes from a dinghy to an ocean liner
# ---------------------------------------------------------------------------------------------------------------
def page(title, accent, body, css='', js=''):
    return f'''<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<style>
  :root {{ --accent: {accent}; --ink: #14202b; --mute: #5b6b78; --bg: #f6f8fa; --card: #ffffff; }}
  * {{ box-sizing: border-box; }}
  body {{ margin: 0; font: 16px/1.5 system-ui, -apple-system, Segoe UI, sans-serif; color: var(--ink); background: var(--bg); }}
  main {{ max-width: 760px; margin: 0 auto; padding: 40px 24px; }}
  h1 {{ font-size: 32px; margin: 0 0 6px; letter-spacing: -0.02em; }}
  .sub {{ color: var(--mute); margin: 0 0 24px; }}
  .card {{ background: var(--card); border-radius: 16px; padding: 22px; box-shadow: 0 1px 2px rgba(0,0,0,.06), 0 8px 24px -12px rgba(0,0,0,.18); }}
  button {{ font: inherit; border: 0; border-radius: 10px; padding: 10px 16px; background: var(--accent); color: #fff; cursor: pointer; font-weight: 600; }}
  button.ghost {{ background: transparent; color: var(--accent); box-shadow: inset 0 0 0 2px var(--accent); }}
  input, select {{ font: inherit; padding: 10px 12px; border-radius: 10px; border: 1px solid #d5dde4; width: 100%; }}
{css}
</style>
</head>
<body>
<main>
{body}
</main>
<script>
{js}
</script>
</body>
</html>
'''

def v_tip():
    return page('Tip Splitter', '#0e9f6e', '''<h1>Tip Splitter</h1><p class="sub">Dinner math, done.</p>
<div class="card grid"><label>Bill<input id="b" type="number" value="84"></label><label>Tip %<input id="t" type="number" value="20"></label><label>People<input id="p" type="number" value="3"></label><div class="out" id="o"></div></div>''',
    '  .grid { display: grid; gap: 14px; } .out { font-size: 28px; font-weight: 800; color: var(--accent); }',
    "const $=id=>document.getElementById(id);function go(){const b=+$('b').value,t=+$('t').value,p=Math.max(1,+$('p').value);$('o').textContent='$'+(b*(1+t/100)/p).toFixed(2)+' each'}document.querySelectorAll('input').forEach(i=>i.oninput=go);go();")

def v_dice():
    return page('Dice Tray', '#7c3aed', '<h1>Dice Tray</h1><p class="sub">Click to roll. Shift-click to roll five.</p><div class="card"><div id="d" class="dice"></div><button id="r">Roll</button></div>',
    '  .dice { display: flex; gap: 10px; min-height: 72px; margin-bottom: 16px; } .die { width: 64px; height: 64px; border-radius: 14px; background: var(--accent); color: #fff; display: grid; place-items: center; font-size: 30px; font-weight: 800; animation: pop .3s; } @keyframes pop { from { transform: rotate(-20deg) scale(.6); } }',
    "const F='⚀⚁⚂⚃⚄⚅';document.getElementById('r').onclick=e=>{const n=e.shiftKey?5:2,d=document.getElementById('d');d.innerHTML='';for(let i=0;i<n;i++){const x=document.createElement('div');x.className='die';x.textContent=F[Math.random()*6|0];d.append(x)}};")

def v_pomodoro():
    js = '''const el = document.getElementById('time'), ring = document.getElementById('ring');
let left = 25 * 60, total = left, timer = null, mode = 'Focus';
const modes = { Focus: 25, Short: 5, Long: 15 };
function fmt(s) { return String(Math.floor(s / 60)).padStart(2, '0') + ':' + String(s % 60).padStart(2, '0'); }
function draw() {
  el.textContent = fmt(left);
  ring.style.background = `conic-gradient(var(--accent) ${360 * (1 - left / total)}deg, #e6ebef 0)`;
  document.title = fmt(left) + ' · ' + mode;
}
function tick() {
  if (left <= 0) { clearInterval(timer); timer = null; document.getElementById('go').textContent = 'Start'; return; }
  left--; draw();
}
document.getElementById('go').onclick = (e) => {
  if (timer) { clearInterval(timer); timer = null; e.target.textContent = 'Start'; }
  else { timer = setInterval(tick, 1000); e.target.textContent = 'Pause'; }
};
document.querySelectorAll('[data-mode]').forEach((b) => b.onclick = () => {
  mode = b.dataset.mode; left = total = modes[mode] * 60;
  document.querySelectorAll('[data-mode]').forEach((x) => x.classList.toggle('on', x === b));
  draw();
});
document.addEventListener('keydown', (e) => { if (e.code === 'Space') { e.preventDefault(); document.getElementById('go').click(); } });
draw();'''
    return page('Focus Timer', '#e0533f', '''<h1>Focus Timer</h1>
<p class="sub">Twenty-five on, five off. Space to start and pause.</p>
<div class="card center">
  <div class="modes">
    <button class="ghost on" data-mode="Focus">Focus</button>
    <button class="ghost" data-mode="Short">Short break</button>
    <button class="ghost" data-mode="Long">Long break</button>
  </div>
  <div id="ring" class="ring"><div class="inner"><span id="time">25:00</span></div></div>
  <button id="go">Start</button>
</div>''', '''  .center { text-align: center; }
  .modes { display: flex; gap: 8px; justify-content: center; margin-bottom: 22px; }
  .modes .on { background: var(--accent); color: #fff; }
  .ring { width: 220px; height: 220px; border-radius: 50%; margin: 0 auto 22px; display: grid; place-items: center; }
  .inner { width: 184px; height: 184px; border-radius: 50%; background: #fff; display: grid; place-items: center; }
  #time { font: 800 48px ui-monospace, monospace; }''', js)

def v_palette():
    js = '''const sw = document.getElementById('sw');
function hsl(h, s, l) { return `hsl(${h} ${s}% ${l}%)`; }
function roll() {
  const base = Math.random() * 360, scheme = document.getElementById('scheme').value;
  const offsets = { analogous: [0, 25, 50, -25, -50], complementary: [0, 180, 15, 195, -15], triadic: [0, 120, 240, 60, 300] }[scheme];
  sw.innerHTML = '';
  offsets.forEach((o, i) => {
    const h = (base + o + 360) % 360, l = 38 + i * 9, c = hsl(Math.round(h), 70, l);
    const d = document.createElement('button');
    d.className = 'swatch'; d.style.background = c; d.title = 'Copy ' + c;
    d.innerHTML = `<span>${c}</span>`;
    d.onclick = () => { navigator.clipboard?.writeText(c); d.querySelector('span').textContent = 'Copied!'; setTimeout(() => d.querySelector('span').textContent = c, 900); };
    sw.append(d);
  });
}
document.getElementById('roll').onclick = roll;
document.getElementById('scheme').onchange = roll;
document.addEventListener('keydown', (e) => { if (e.key === ' ') { e.preventDefault(); roll(); } });
roll();'''
    return page('Palette Roller', '#2563eb', '''<h1>Palette Roller</h1>
<p class="sub">Press space for a new palette. Click a colour to copy it.</p>
<div class="card">
  <div class="row"><select id="scheme"><option>analogous</option><option>complementary</option><option>triadic</option></select><button id="roll">Roll</button></div>
  <div id="sw" class="sw"></div>
</div>''', '''  .row { display: flex; gap: 10px; margin-bottom: 18px; }
  .sw { display: grid; grid-template-columns: repeat(5, 1fr); gap: 10px; }
  .swatch { height: 160px; border-radius: 14px; display: flex; align-items: flex-end; padding: 10px; color: #fff; font: 600 12px ui-monospace, monospace; }
  .swatch span { background: rgba(0,0,0,.35); padding: 3px 6px; border-radius: 6px; }''', js)

def v_kanban():
    cols = ['Backlog', 'Doing', 'Review', 'Shipped']
    cards = [('Onboarding email copy', 0), ('Fix flaky login test', 1), ('Pricing page hero', 1), ('Queue retries', 2), ('Dark mode', 3), ('CSV export', 0), ('Billing webhooks', 2), ('Team invites', 3), ('Rate limiter', 0)]
    js = 'const DATA = ' + json.dumps([{'t': t, 'c': c} for t, c in cards]) + ''';
const COLS = ''' + json.dumps(cols) + ''';
const board = document.getElementById('board');
let drag = null;
function render() {
  board.innerHTML = '';
  COLS.forEach((name, ci) => {
    const col = document.createElement('section');
    col.className = 'col';
    col.innerHTML = `<h2>${name} <small>${DATA.filter((d) => d.c === ci).length}</small></h2>`;
    col.ondragover = (e) => e.preventDefault();
    col.ondrop = () => { if (drag) { drag.c = ci; drag = null; render(); } };
    DATA.filter((d) => d.c === ci).forEach((d) => {
      const card = document.createElement('article');
      card.className = 'kcard'; card.draggable = true; card.textContent = d.t;
      card.ondragstart = () => { drag = d; };
      col.append(card);
    });
    board.append(col);
  });
}
document.getElementById('add').onsubmit = (e) => {
  e.preventDefault();
  const v = e.target.t.value.trim();
  if (v) { DATA.push({ t: v, c: 0 }); e.target.reset(); render(); }
};
render();'''
    return page('Sprint Board', '#0891b2', '''<h1>Sprint Board</h1>
<p class="sub">Drag cards between columns. Add one below.</p>
<form id="add" class="add"><input name="t" placeholder="New card…"><button>Add</button></form>
<div id="board" class="board"></div>''', '''  main { max-width: 1040px; }
  .add { display: flex; gap: 10px; margin-bottom: 18px; }
  .board { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; }
  .col { background: #e9eef2; border-radius: 14px; padding: 12px; min-height: 280px; }
  .col h2 { font-size: 14px; text-transform: uppercase; letter-spacing: .06em; margin: 4px 4px 12px; color: var(--mute); }
  .col h2 small { background: #fff; border-radius: 99px; padding: 1px 8px; margin-left: 4px; }
  .kcard { background: #fff; border-radius: 10px; padding: 12px; margin-bottom: 10px; box-shadow: 0 1px 2px rgba(0,0,0,.08); cursor: grab; border-left: 4px solid var(--accent); }''', js)

def v_tides(rows, title='Tide Table', accent='#0369a1'):
    # A long, real table: high and low water for every day, worked out from a simple two-wave model.
    import math
    lines = []
    for d in range(rows):
        day = dt.date(2027, 1, 1) + dt.timedelta(days=d)
        h1 = (d * 50) % 1440
        hi1, lo1 = h1, (h1 + 372) % 1440
        amp = 1.6 + 0.9 * math.cos(2 * math.pi * d / 14.77)
        lines.append(f'      <tr><td>{day:%a %b %d}</td><td>{hi1 // 60:02d}:{hi1 % 60:02d}</td><td>{amp + 2.1:.1f} ft</td><td>{lo1 // 60:02d}:{lo1 % 60:02d}</td><td>{2.1 - amp * .6:.1f} ft</td><td>{"🌕" if d % 30 == 14 else "🌑" if d % 30 == 0 else ""}</td></tr>')
    body = f'''<h1>{title}</h1>
<p class="sub">High and low water for the coming year. Type to filter by date.</p>
<input id="f" placeholder="Filter, e.g. Mar or Sat" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th>Day</th><th>High</th><th>Height</th><th>Low</th><th>Height</th><th>Moon</th></tr></thead>
    <tbody>
''' + '\n'.join(lines) + '''
    </tbody>
  </table>
</div>'''
    return page(title, accent, body, '''  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; }
  tbody tr:nth-child(even) { background: #f8fafb; }''',
    "document.getElementById('f').oninput=e=>{const v=e.target.value.toLowerCase();document.querySelectorAll('#t tbody tr').forEach(r=>r.style.display=r.textContent.toLowerCase().includes(v)?'':'none')};")

def v_registry(rows):
    names = ['Albatross', 'Bluefin', 'Cormorant', 'Dauntless', 'Ember', 'Fathom', 'Gale', 'Halyard', 'Ironside', 'Juniper', 'Kestrel', 'Lodestar', 'Mistral', 'Nautilus', 'Osprey', 'Pelican', 'Quarterdeck', 'Riptide', 'Sextant', 'Tern']
    kinds = ['Tug', 'Ferry', 'Trawler', 'Schooner', 'Barge', 'Pilot boat', 'Container ship', 'Ketch']
    ports = ['Galveston', 'Corpus Christi', 'Mobile', 'Pensacola', 'Tampa', 'New Orleans', 'Biloxi', 'Port Arthur']
    lines = [f'      <tr><td>{names[i % 20]} {i // 20 + 1}</td><td>{kinds[(i * 7) % 8]}</td><td>{ports[(i * 3) % 8]}</td><td>{1958 + (i * 13) % 66}</td><td>{40 + (i * 37) % 900} ft</td></tr>' for i in range(rows)]
    body = '''<h1>Gulf Fleet Registry</h1>
<p class="sub">Every vessel homeported on the Gulf, searchable. Click a header to sort.</p>
<input id="f" placeholder="Search by name, type or port" style="margin-bottom:16px">
<div class="card" style="padding:0;overflow:hidden">
  <table id="t">
    <thead><tr><th data-k="0">Name</th><th data-k="1">Type</th><th data-k="2">Home port</th><th data-k="3">Built</th><th data-k="4">Length</th></tr></thead>
    <tbody>
''' + '\n'.join(lines) + '''
    </tbody>
  </table>
</div>'''
    js = '''const tb = document.querySelector('#t tbody');
document.getElementById('f').oninput = (e) => { const v = e.target.value.toLowerCase(); [...tb.rows].forEach((r) => r.style.display = r.textContent.toLowerCase().includes(v) ? '' : 'none'); };
let dir = 1;
document.querySelectorAll('th').forEach((th) => th.onclick = () => {
  const k = +th.dataset.k; dir = -dir;
  [...tb.rows].sort((a, b) => a.cells[k].textContent.localeCompare(b.cells[k].textContent, undefined, { numeric: true }) * dir).forEach((r) => tb.append(r));
});'''
    return page('Gulf Fleet Registry', '#1e3a8a', body, '''  table { width: 100%; border-collapse: collapse; }
  th, td { padding: 8px 14px; text-align: left; border-bottom: 1px solid #edf1f4; }
  thead th { position: sticky; top: 0; background: var(--accent); color: #fff; cursor: pointer; }''', js)

def v_habits():
    habits = ['Walk 8k steps', 'Read 20 pages', 'No phone after 10', 'Write 300 words', 'Stretch']
    js = 'const H = ' + json.dumps(habits) + ''';
const grid = document.getElementById('g'), days = 28;
const done = H.map(() => Array.from({ length: days }, () => Math.random() < .55));
function render() {
  grid.innerHTML = '';
  H.forEach((h, i) => {
    const row = document.createElement('div'); row.className = 'hrow';
    const streak = (() => { let s = 0; for (let d = days - 1; d >= 0 && done[i][d]; d--) s++; return s; })();
    row.innerHTML = `<span class="name">${h}</span><span class="streak">🔥 ${streak}</span>`;
    const cells = document.createElement('div'); cells.className = 'cells';
    done[i].forEach((on, d) => {
      const c = document.createElement('button'); c.className = 'cell' + (on ? ' on' : ''); c.title = 'Day ' + (d + 1);
      c.onclick = () => { done[i][d] = !done[i][d]; render(); };
      cells.append(c);
    });
    row.append(cells); grid.append(row);
  });
}
render();'''
    return page('Habit Grid', '#16a34a', '<h1>Habit Grid</h1><p class="sub">Four weeks at a glance. Click a square to mark the day.</p><div class="card" id="g"></div>',
    '''  .hrow { display: grid; grid-template-columns: 170px 60px 1fr; align-items: center; gap: 10px; padding: 8px 0; border-bottom: 1px solid #f0f3f5; }
  .name { font-weight: 600; } .streak { color: var(--mute); font-size: 14px; }
  .cells { display: grid; grid-template-columns: repeat(28, 1fr); gap: 3px; }
  .cell { padding: 0; height: 18px; border-radius: 4px; background: #e8edf1; }
  .cell.on { background: var(--accent); }''', js)

def v_converter():
    js = '''const U = { length: { m: 1, km: 1000, mi: 1609.344, ft: 0.3048, nmi: 1852 }, speed: { 'm/s': 1, 'km/h': 1 / 3.6, mph: 0.44704, knots: 0.514444 }, weight: { kg: 1, lb: 0.453592, oz: 0.0283495, t: 1000 } };
const kind = document.getElementById('k'), a = document.getElementById('a'), b = document.getElementById('b'), x = document.getElementById('x'), out = document.getElementById('o');
function fill() { for (const s of [a, b]) s.innerHTML = Object.keys(U[kind.value]).map((u) => `<option>${u}</option>`).join(''); b.selectedIndex = 1; go(); }
function go() { const u = U[kind.value]; out.textContent = (+x.value * u[a.value] / u[b.value]).toLocaleString(undefined, { maximumFractionDigits: 4 }) + ' ' + b.value; }
kind.onchange = fill; [a, b, x].forEach((e) => e.oninput = go); fill();'''
    return page('Sea Converter', '#0f766e', '''<h1>Sea Converter</h1><p class="sub">Knots to miles per hour, nautical miles to kilometres, and the rest.</p>
<div class="card grid"><select id="k"><option>length</option><option>speed</option><option>weight</option></select><input id="x" type="number" value="12"><select id="a"></select><select id="b"></select><div id="o" class="out"></div></div>''',
    '  .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; } .out { grid-column: span 2; font-size: 30px; font-weight: 800; color: var(--accent); }', js)

def v_quotes():
    qs = [('Ship early, ship often.', 'Team motto'), ('Make it work, make it right, make it fast.', 'Old engineering advice'), ('Done is better than perfect.', 'Office poster'), ('The best way to predict the future is to build it.', 'Common saying'), ('Small boats move big ships.', 'Harbor wisdom')]
    return page('Morning Quotes', '#b45309', '<h1>Morning Quotes</h1><p class="sub">One for the stand-up. Click for another.</p><figure class="card" id="q"></figure>',
    '  figure { margin: 0; cursor: pointer; } blockquote { font: italic 600 26px Georgia, serif; margin: 0 0 12px; } figcaption { color: var(--mute); }',
    'const Q=' + json.dumps(qs) + ";let i=0;const f=document.getElementById('q');function s(){const [t,a]=Q[i++%Q.length];f.innerHTML=`<blockquote>“${t}”</blockquote><figcaption>— ${a}</figcaption>`}f.onclick=s;s();")

def v_pixel():
    js = '''const N = 24, grid = document.getElementById('g'), pal = document.getElementById('pal');
const COLORS = ['#14202b', '#ffffff', '#e0533f', '#f6c945', '#16a34a', '#2563eb', '#7c3aed', '#f472b6'];
let color = COLORS[0], down = false;
COLORS.forEach((c, i) => { const b = document.createElement('button'); b.style.background = c; b.className = 'pc' + (i ? '' : ' on'); b.onclick = () => { color = c; document.querySelectorAll('.pc').forEach((x) => x.classList.toggle('on', x === b)); }; pal.append(b); });
for (let i = 0; i < N * N; i++) {
  const c = document.createElement('div'); c.className = 'px';
  c.onmousedown = () => { down = true; c.style.background = color; };
  c.onmouseenter = () => { if (down) c.style.background = color; };
  grid.append(c);
}
document.onmouseup = () => down = false;
document.getElementById('clear').onclick = () => document.querySelectorAll('.px').forEach((p) => p.style.background = '');'''
    return page('Pixel Pad', '#db2777', '<h1>Pixel Pad</h1><p class="sub">Click and drag to paint. Pick a colour below.</p><div class="card"><div id="g" class="g"></div><div class="tools"><div id="pal" class="pal"></div><button id="clear" class="ghost">Clear</button></div></div>',
    '''  .g { display: grid; grid-template-columns: repeat(24, 1fr); width: 100%; max-width: 480px; aspect-ratio: 1; margin: 0 auto 16px; background: #f1f4f6; user-select: none; }
  .px { border: 1px solid #fff; }
  .tools { display: flex; justify-content: space-between; align-items: center; }
  .pal { display: flex; gap: 8px; } .pc { width: 32px; height: 32px; padding: 0; border-radius: 8px; box-shadow: inset 0 0 0 1px rgba(0,0,0,.15); } .pc.on { outline: 3px solid var(--accent); outline-offset: 2px; }''', js)

def v_mortgage():
    js = '''const $ = (id) => document.getElementById(id);
function go() {
  const P = +$('p').value, r = +$('r').value / 1200, n = +$('y').value * 12;
  const m = r ? P * r / (1 - Math.pow(1 + r, -n)) : P / n;
  $('m').textContent = '$' + m.toFixed(0).replace(/\\B(?=(\\d{3})+(?!\\d))/g, ',') + ' / month';
  $('i').textContent = 'Total interest: $' + (m * n - P).toFixed(0).replace(/\\B(?=(\\d{3})+(?!\\d))/g, ',');
  const rows = []; let bal = P;
  for (let yr = 1; yr <= n / 12; yr++) {
    let int = 0, pr = 0;
    for (let k = 0; k < 12; k++) { const ii = bal * r; int += ii; pr += m - ii; bal -= m - ii; }
    rows.push(`<tr><td>${yr}</td><td>$${pr.toFixed(0)}</td><td>$${int.toFixed(0)}</td><td>$${Math.max(0, bal).toFixed(0)}</td></tr>`);
  }
  $('t').innerHTML = rows.join('');
}
document.querySelectorAll('input').forEach((x) => x.oninput = go); go();'''
    return page('Loan Planner', '#4f46e5', '''<h1>Loan Planner</h1><p class="sub">Monthly payment and the year-by-year schedule.</p>
<div class="card"><div class="grid"><label>Amount<input id="p" type="number" value="420000"></label><label>Rate %<input id="r" type="number" value="6.4" step=".1"></label><label>Years<input id="y" type="number" value="30"></label></div>
<p id="m" class="big"></p><p id="i" class="sub"></p>
<table><thead><tr><th>Year</th><th>Principal</th><th>Interest</th><th>Balance</th></tr></thead><tbody id="t"></tbody></table></div>''',
    '''  .grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 12px; }
  .big { font-size: 34px; font-weight: 800; color: var(--accent); margin: 18px 0 0; }
  table { width: 100%; border-collapse: collapse; font-variant-numeric: tabular-nums; font-size: 14px; }
  th, td { text-align: right; padding: 6px 8px; border-bottom: 1px solid #eef2f5; } th:first-child, td:first-child { text-align: left; }''', js)

def v_game():
    js = '''const c = document.getElementById('c'), x = c.getContext('2d');
let bx = 240, by = 300, vx = 3, vy = -3, px = 200, score = 0, bricks = [];
for (let r = 0; r < 5; r++) for (let k = 0; k < 9; k++) bricks.push({ x: 12 + k * 52, y: 40 + r * 22, on: true, c: ['#e0533f', '#f6c945', '#16a34a', '#2563eb', '#7c3aed'][r] });
c.onmousemove = (e) => { const r = c.getBoundingClientRect(); px = (e.clientX - r.left) * (c.width / r.width) - 40; };
function frame() {
  x.fillStyle = '#0b1220'; x.fillRect(0, 0, c.width, c.height);
  bricks.forEach((b) => { if (!b.on) return; x.fillStyle = b.c; x.fillRect(b.x, b.y, 46, 16); if (bx > b.x && bx < b.x + 46 && by > b.y && by < b.y + 16) { b.on = false; vy = -vy; score += 10; } });
  bx += vx; by += vy;
  if (bx < 6 || bx > c.width - 6) vx = -vx;
  if (by < 6) vy = -vy;
  if (by > c.height - 28 && bx > px && bx < px + 80) { vy = -Math.abs(vy); vx += (bx - (px + 40)) / 20; }
  if (by > c.height) { bx = 240; by = 300; vy = -3; score = Math.max(0, score - 30); }
  x.fillStyle = '#fff'; x.fillRect(px, c.height - 22, 80, 8);
  x.beginPath(); x.arc(bx, by, 6, 0, 7); x.fill();
  x.font = '600 14px system-ui'; x.fillText('Score ' + score, 12, 22);
  requestAnimationFrame(frame);
}
frame();'''
    return page('Brick Breaker', '#f59e0b', '<h1>Brick Breaker</h1><p class="sub">Move the mouse to steer the paddle.</p><canvas id="c" width="480" height="360" class="card" style="padding:0;width:100%;background:#0b1220"></canvas>', '', js)

def md_doc(title, sections):
    out = [f'# {title}', '']
    for h, paras in sections:
        out += [f'## {h}', '']
        for p in paras: out += [p, '']
    return '\n'.join(out)

def v_runbook():
    return md_doc('On-call Runbook', [
      ('When the pager goes off', ['Acknowledge within five minutes. Open the incident channel and post what you see, even if it is only "looking".', '- Check the status dashboard first\n- Then the error-rate graph for the last hour\n- Then recent deploys']),
      ('Rolling back', ['Every deploy can be rolled back from the deploy screen with one click. When in doubt, roll back first and investigate second.']),
      ('Who to wake up', ['Database: the platform team. Payments: the billing lead. Anything customer-facing for more than 15 minutes: the head of support.']),
      ('After it is over', ['Write a short postmortem within two days: what happened, how we noticed, what we changed. No blame, just learning.']),
    ])

def v_onboarding():
    return md_doc('New Hire Field Guide', [
      ('Week one', ['Get your laptop, get access, ship one tiny change. The point is to learn the path to production, not the size of the change.']),
      ('How we work', ['We write things down. Decisions live in docs, not in DMs. Meetings end with an owner and a date.', '- Default to async\n- Demo on Fridays\n- Ask in public channels']),
      ('Glossary', ['**Voyage**: a project. **Leg**: one working session. **Vessel**: something we shipped. **Harbor**: a team.']),
    ])

def code_py():
    return '''"""Pull yesterday's signups from the CSV export and post a one-line summary to the team channel."""
import csv
import datetime as dt
import json
import sys
import urllib.request

WEBHOOK = "https://hooks.example.com/team"  # set yours here


def load(path):
    with open(path, newline="") as f:
        return list(csv.DictReader(f))


def summarize(rows, day):
    today = [r for r in rows if r["created"].startswith(day.isoformat())]
    by_plan = {}
    for r in today:
        by_plan[r["plan"]] = by_plan.get(r["plan"], 0) + 1
    parts = ", ".join(f"{n} {p}" for p, n in sorted(by_plan.items(), key=lambda x: -x[1]))
    return f"{len(today)} signups on {day:%a %b %d}: {parts or 'none'}"


def post(text):
    req = urllib.request.Request(WEBHOOK, data=json.dumps({"text": text}).encode(), headers={"Content-Type": "application/json"})
    urllib.request.urlopen(req, timeout=10)


if __name__ == "__main__":
    day = dt.date.today() - dt.timedelta(days=1)
    msg = summarize(load(sys.argv[1]), day)
    print(msg)
    if "--post" in sys.argv:
        post(msg)
'''

def code_ts():
    return '''// Retry with exponential backoff and jitter. Used by every outbound call in the queue worker.
export type RetryOptions = { tries?: number; base?: number; max?: number; onRetry?: (err: unknown, attempt: number) => void };

export async function retry<T>(fn: () => Promise<T>, { tries = 5, base = 200, max = 8000, onRetry }: RetryOptions = {}): Promise<T> {
  let last: unknown;
  for (let attempt = 1; attempt <= tries; attempt++) {
    try {
      return await fn();
    } catch (err) {
      last = err;
      if (attempt === tries || !retryable(err)) break;
      onRetry?.(err, attempt);
      const wait = Math.min(max, base * 2 ** (attempt - 1));
      await sleep(wait / 2 + Math.random() * (wait / 2));
    }
  }
  throw last;
}

function retryable(err: unknown) {
  const status = (err as { status?: number })?.status;
  return status === undefined || status === 429 || status >= 500;
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));
'''

# (builder, voyage title, description, [(vessel title, path, language, content)], crew, prompts)
VOYAGES = [
  ('mara', 'Team rituals toolkit', 'Little tools for stand-ups and focus time.', [('Focus Timer', 'focus-timer.html', 'html', v_pomodoro()), ('Morning Quotes', 'quotes.html', 'html', v_quotes())], ['june'],
    ['Make a pomodoro timer with a ring that fills as time passes', 'Add short and long break modes as buttons', 'Space bar should start and pause', 'Show the time left in the tab title', 'Now a tiny page that shows a quote for stand-up, click for the next one', 'Make the quote font serif and bigger']),
  ('dev', 'Queue worker hardening', 'Retries, backoff and a summary bot.', [('Retry with backoff', 'src/retry.ts', 'typescript', code_ts()), ('Signup summary bot', 'signups.py', 'python', code_py())], ['sam'],
    ['Write a retry helper with exponential backoff and jitter in TypeScript', 'Only retry on 429 and 5xx', 'Add an onRetry callback for logging', 'Now a python script that summarizes yesterday’s signups from a CSV', 'Group by plan, biggest first', 'Add a --post flag that sends it to our webhook']),
  ('priya', 'Sprint board', 'A kanban board the whole team can drag around.', [('Sprint Board', 'board.html', 'html', v_kanban())], ['aiko', 'cole'],
    ['Build a four-column kanban board: Backlog, Doing, Review, Shipped', 'Cards should drag between columns', 'Show a count next to each column name', 'Add a form to create a card at the top', 'Left border on each card in the accent colour']),
  ('theo', 'Tides and charts', 'A year of tides for the harbor, plus a converter.', [('Tide Table 2027', 'tides.html', 'html', v_tides(365)), ('Sea Converter', 'converter.html', 'html', v_converter())], ['lena'],
    ['Make a tide table for every day of 2027 with high and low water', 'Add heights in feet and moon phases', 'Sticky header and zebra rows', 'A filter box to search by day', 'Now a unit converter for knots, nautical miles and so on', 'Make the result big and green']),
  ('june', 'Pixel playground', 'Painting and colour tools.', [('Pixel Pad', 'pixel-pad.html', 'html', v_pixel()), ('Palette Roller', 'palette.html', 'html', v_palette())], ['mara', 'kofi'],
    ['A 24 by 24 pixel painting pad, click and drag to paint', 'Add an eight colour palette and a clear button', 'Outline the selected colour', 'Now a palette generator, space for a new one', 'Let me pick analogous, complementary or triadic', 'Click a swatch to copy its colour']),
  ('sam', 'Ops automations', 'Runbooks and the scripts behind them.', [('On-call Runbook', 'runbook.md', 'markdown', v_runbook())], ['dev'],
    ['Draft an on-call runbook for a small SaaS team', 'Add a section on rolling back', 'Who to wake up for what', 'Finish with a short postmortem section', 'Make it friendlier, less corporate']),
  ('ines', 'Field guide for new hires', 'Everything a new teammate needs in week one.', [('New Hire Field Guide', 'field-guide.md', 'markdown', v_onboarding())], ['priya'],
    ['Write a field guide for new hires: week one, how we work, glossary', 'Use our words: Voyage, Leg, Vessel, Harbor', 'Shorter paragraphs please', 'Bullets for how we work']),
  ('kofi', 'Arcade night', 'A brick breaker and a dice tray for game night.', [('Brick Breaker', 'bricks.html', 'html', v_game()), ('Dice Tray', 'dice.html', 'html', v_dice())], ['june'],
    ['Make a brick breaker on a canvas, mouse moves the paddle', 'Five rows of bricks in rainbow colours', 'Bounce angle depends on where the ball hits the paddle', 'Show a score, lose 30 if you drop the ball', 'Now a dice tray, shift-click rolls five', 'Little pop animation when they land']),
  ('lena', 'Money tools', 'Loans and splitting the bill.', [('Loan Planner', 'loan.html', 'html', v_mortgage()), ('Tip Splitter', 'tip.html', 'html', v_tip())], ['theo'],
    ['Build a loan calculator: amount, rate, years', 'Show the monthly payment big', 'Add a year by year schedule table', 'Total interest under the payment', 'Now the smallest possible tip splitter']),
  ('rafa', 'Gulf fleet registry', 'Every vessel on the Gulf, searchable and sortable.', [('Gulf Fleet Registry', 'registry.html', 'html', v_registry(2150))], ['cole', 'sam'],
    ['Make a registry page of Gulf coast vessels: name, type, home port, year built, length', 'Generate a couple thousand realistic rows', 'Search box across every column', 'Click a header to sort, click again to flip', 'Sticky navy header']),
  ('aiko', 'Habits that stick', 'A four-week habit grid.', [('Habit Grid', 'habits.html', 'html', v_habits())], ['priya'],
    ['A habit tracker grid: five habits, 28 days', 'Click a square to toggle it', 'Show the current streak with a fire emoji', 'Make the squares rounded and green']),
  ('cole', 'Harbor almanac', 'Tides for three years, for the sales demo.', [('Harbor Almanac', 'almanac.html', 'html', v_tides(1100, 'Harbor Almanac', '#9333ea'))], ['rafa'],
    ['Reuse Theo’s tide table but for three years', 'Purple header for the demo', 'Rename it Harbor Almanac']),
]

REPLIES = ['Done. I built it as one HTML file with the styles and script inline.', 'Added. It updates as you type.', 'Changed it; the rest is untouched.', 'Here it is, with keyboard support too.', 'Updated. Let me know if you want it tighter.']

# ---------------------------------------------------------------------------------------------------------------
# SQL
# ---------------------------------------------------------------------------------------------------------------
out = []
w = out.append
w('-- Tugboat demo crew: pretend builders, Harbors, Voyages and launched Vessels so the app looks lived-in.')
w('-- Safe to run more than once: it clears the demo crew first. Remove it all with demo_crew_remove.sql.')
w('-- Every account here uses @' + DOMAIN + ' (a domain that cannot receive mail), so no one can sign in as them.')
w('begin;')
w(f"delete from auth.users where email like '%@{DOMAIN}';")
# One block: lift an email-domain limit (if one is set) just while the demo accounts are made, then put it back.
w('do $demo$')
w('declare dom text;')
w('begin')
w('  select allowed_email_domain into dom from public.app_config where id = 1;')
w('  update public.app_config set allowed_email_domain = null where id = 1;')

for i, (h, name, bio) in enumerate(PEOPLE):
    joined = ago(days=40 - i * 2)
    meta = json.dumps({'full_name': name, 'demo': True})
    w(f"  insert into auth.users (id, instance_id, aud, role, email, encrypted_password, raw_app_meta_data, raw_user_meta_data, created_at, updated_at, confirmation_token, recovery_token, email_change_token_new, email_change) "
      f"values ({q(P[h])}, '00000000-0000-0000-0000-000000000000', 'authenticated', 'authenticated', {q(h + '@' + DOMAIN)}, '', '{{\"provider\":\"demo\"}}', {q(meta)}, {ts(joined)}, {ts(joined)}, '', '', '', '');")
    w(f"  update public.profiles set handle = {q(h)}, bio = {q(bio)}, avatar_url = {q('/art/faces/' + h + '.svg')}, created_at = {ts(joined)} where id = {q(P[h])};")

w('  update public.app_config set allowed_email_domain = dom where id = 1;')
w('end $demo$;')

H = {}
for slug, name, desc, owner, members in HARBORS:
    H[slug] = uid('harbor', slug)
    w(f"insert into public.swarms (id, slug, name, description, created_by, created_at) values ({q(H[slug])}, {q('demo-' + slug)}, {q(name)}, {q(desc)}, {q(P[owner])}, {ts(ago(days=35))});")
    for m in members:
        w(f"insert into public.swarm_members (swarm_id, user_id, role, joined_at) values ({q(H[slug])}, {q(P[m])}, {q('owner' if m == owner else 'member')}, {ts(ago(days=34))});")
harbor_of = {}
for slug, _, _, _, members in HARBORS:
    for m in members: harbor_of.setdefault(m, slug)

pub_ids = []
for vi, (owner, title, desc, vessels, crew, prompts) in enumerate(VOYAGES):
    bid = uid('build', vi)
    start = ago(days=random.randint(1, 20), hours=random.randint(0, 10))
    status = 'done' if vi % 3 == 0 else 'open'
    w(f"insert into public.builds (id, title, description, created_by, visibility, swarm_id, status, created_at, updated_at) values ({q(bid)}, {q(title)}, {q(desc)}, {q(P[owner])}, 'public', {q(H[harbor_of[owner]])}, {q(status)}, {ts(start)}, {ts(start + dt.timedelta(hours=3))});")
    w(f"insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ({q(bid)}, {q(P[owner])}, 'owner', {ts(start)}, false);")
    for k, c in enumerate(crew):
        w(f"insert into public.build_members (build_id, user_id, role, joined_at, spotter) values ({q(bid)}, {q(P[c])}, 'crew', {ts(start + dt.timedelta(minutes=5))}, {'true' if k == 0 else 'false'});")
    # legs: the owner sails the first part, the first crewmate takes the helm for the second
    helms = [owner] + crew[:1]
    split = max(2, len(prompts) * 2 // 3) if len(helms) > 1 else len(prompts)
    t = start
    legs = [(helms[0], prompts[:split])] + ([(helms[1], prompts[split:])] if len(helms) > 1 and prompts[split:] else [])
    prompt_ids = []
    for li, (who, ps) in enumerate(legs):
        sid = uid('session', vi, li)
        s0 = t
        ended = s0 + dt.timedelta(minutes=9 * len(ps) + 4)
        w(f"insert into public.sessions (id, builder_id, title, visibility, live, started_at, ended_at, updated_at, model, wpm, wpm_source, prompt_count, build_id) values ({q(sid)}, {q(P[who])}, {q(title)}, 'public', false, {ts(s0)}, {ts(ended)}, {ts(ended)}, 'claude-opus-5-5', {WPM[who]}, 'keystrokes', {len(ps)}, {q(bid)});")
        for n, text in enumerate(ps, 1):
            at = s0 + dt.timedelta(minutes=9 * (n - 1) + 2)
            pid = uid('prompt', vi, li, n)
            prompt_ids.append((pid, sid, n, at, who))
            w(f"insert into public.prompts (id, session_id, n, text, response, model, status, created_at, responded_at) values ({q(pid)}, {q(sid)}, {n}, {q(text)}, {q(random.choice(REPLIES))}, 'claude-opus-5-5', 'done', {ts(at)}, {ts(at + dt.timedelta(minutes=1, seconds=20))});")
        t = ended + dt.timedelta(minutes=6)
    # Vessels: each one written on a prompt partway through the voyage, then launched
    for k, (vt, path, lang, content) in enumerate(vessels):
        pid, sid, n, at, who = prompt_ids[min(len(prompt_ids) - 1, (k + 1) * len(prompt_ids) // (len(vessels) + 1) + (1 if k else 2))]
        aid = uid('artifact', vi, k)
        w(f"insert into public.artifacts (id, session_id, path, language, content, bytes, edits, last_prompt_n, created_at, updated_at) values ({q(aid)}, {q(sid)}, {q(path)}, {q(lang)}, {q(content)}, {len(content.encode())}, {random.randint(2, 6)}, {n}, {ts(at + dt.timedelta(minutes=1))}, {ts(at + dt.timedelta(minutes=1))});")
        pub = uid('published', vi, k)
        pub_ids.append((pub, who, at, sid))
        w(f"insert into public.published (id, builder_id, session_id, title, kind, path, language, content, visibility, created_at) values ({q(pub)}, {q(P[who])}, {q(sid)}, {q(vt)}, 'file', {q(path)}, {q(lang)}, {q(content)}, 'public', {ts(at + dt.timedelta(minutes=3))});")
    # a suggestion from a crewmate that the helm used: an assist
    if crew:
        pid, sid, n, at, who = prompt_ids[len(prompt_ids) // 2]
        helper = crew[-1] if crew[-1] != who else owner
        cid = uid('chat', vi)
        w(f"insert into public.chat_messages (id, session_id, build_id, user_id, body, is_suggestion, used, created_at) values ({q(cid)}, {q(sid)}, {q(bid)}, {q(P[helper])}, {q(prompts[len(prompt_ids) // 2])}, true, true, {ts(at - dt.timedelta(minutes=1))});")
        w(f"insert into public.assists (id, suggestion_id, viewer_id, builder_id, session_id, created_at, confirmed, prompt_id, confirmed_at) values ({q(uid('assist', vi))}, {q(cid)}, {q(P[helper])}, {q(P[who])}, {q(sid)}, {ts(at)}, true, {q(pid)}, {ts(at)});")
    # a Spotter's flag: rough water on the map
    if len(prompt_ids) > 4 and crew:
        pid = prompt_ids[2][0]
        w(f"insert into public.flags (build_id, prompt_id, note, created_by, created_at) values ({q(bid)}, {q(pid)}, 'This reply missed the keyboard part', {q(P[crew[0]])}, {ts(prompt_ids[2][3] + dt.timedelta(minutes=2))});")
    # most Voyages publish their map
    if vi % 4 != 3:
        through = t
        w(f"insert into public.voyage_maps (build_id, status, summary, through, published_by, published_at, updated_at) values ({q(bid)}, 'published', {q(desc)}, {ts(through)}, {q(P[owner])}, {ts(through)}, {ts(through)});")

# stars: popular Vessels get more of them
everyone = [h for h, _, _ in PEOPLE]
for pub, who, at, sid in pub_ids:
    fans = [h for h in everyone if h != who]
    random.shuffle(fans)
    for f in fans[:random.choice([0, 1, 2, 3, 4, 5, 6, 8, 9])]:
        w(f"insert into public.stars (published_id, user_id, created_at) values ({q(pub)}, {q(P[f])}, {ts(at + dt.timedelta(hours=random.randint(1, 40)))});")

# follows within the crew
for h in everyone:
    for f in random.sample([x for x in everyone if x != h], 4):
        w(f"insert into public.follows (follower_id, followee_id, created_at) values ({q(P[h])}, {q(P[f])}, {ts(ago(days=10))}) on conflict do nothing;")

w('commit;')
here = os.path.dirname(os.path.abspath(__file__))
open(os.path.join(here, 'demo_crew.sql'), 'w').write('\n'.join(out) + '\n')
open(os.path.join(here, 'demo_crew_remove.sql'), 'w').write(f'''-- Removes the Tugboat demo crew and everything they made (Harbors, Voyages, Vessels, stars, follows).
delete from auth.users where email like '%@{DOMAIN}';
''')
print('wrote', len(out), 'statements;', sum(len(x) for x in out) // 1024, 'KB')
