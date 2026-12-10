#!/usr/bin/env python3
"""Draws the demo crew's faces: original 20x20 pixel portraits, saved to public/art/faces/<handle>.svg."""
import os, random
random.seed(11)
SK = ['#f3d2b8', '#e8b896', '#c98e66', '#a86b45', '#7d4a2c', '#5c3520']
HAIR = ['#2a1a10', '#5a3216', '#a8642a', '#d9a648', '#e8d6a0', '#8a8f98', '#b23b2c', '#1b3a57']
BG = ['#bfe3f5', '#cdeccf', '#fde7b0', '#e8d5f5', '#fcd5cf', '#d4e4f7']
SHIRT = ['#1b679a', '#e0533f', '#2e8a57', '#f6c945', '#14304a', '#7c3aed']
PEOPLE = {  # skin, hair colour, hair style, extras, background
  'mara': (1, 4, 'bob', ['earring'], 0), 'dev': (4, 0, 'short', ['beard'], 1), 'priya': (3, 0, 'long', ['glasses'], 4),
  'theo': (1, 1, 'curly', ['beard', 'glasses'], 5), 'june': (0, 0, 'bangs', [], 2), 'sam': (2, 5, 'short', ['cap'], 0),
  'ines': (2, 2, 'long', ['earring'], 3), 'kofi': (5, 0, 'buzz', ['glasses'], 2), 'lena': (0, 3, 'bun', [], 1),
  'rafa': (2, 0, 'short', ['beard', 'cap'], 4), 'aiko': (1, 0, 'bob', ['glasses'], 5), 'cole': (0, 6, 'curly', [], 3),
}

def face(skin, hair, style, extras, bg):
    W = 20
    g = [[None] * W for _ in range(W)]
    def px(x, y, c):
        if 0 <= x < W and 0 <= y < W: g[y][x] = c
    s, h = SK[skin], HAIR[hair]
    shirt = random.choice(SHIRT)
    for y in range(16, 20):
        for x in range(2 + (19 - y) // 2, 18 - (19 - y) // 2): px(x, y, shirt)
    for x in range(8, 12): px(x, 15, s); px(x, 16, s)
    for y in range(4, 15):
        for x in range(5, 15):
            if not (y in (4, 14) and x in (5, 14)): px(x, y, s)
    for y in range(8, 11): px(4, y, s); px(15, y, s)
    if style == 'buzz':
        for x in range(5, 15): px(x, 4, h)
        for x in range(6, 14): px(x, 3, h)
    else:
        for x in range(5, 15): px(x, 3, h); px(x, 4, h)
        for x in range(6, 14): px(x, 2, h)
        for y in range(4, 7): px(5, y, h); px(14, y, h)
    if style == 'bangs':
        for x in range(5, 15): px(x, 5, h)
        for x in range(6, 14, 2): px(x, 6, h)
    if style == 'curly':
        for x in range(4, 16, 2): px(x, 2, h); px(x + 1, 1, h)
        for y in (4, 6): px(4, y, h); px(15, y, h)
    if style in ('bob', 'long'):
        for y in range(5, 13 if style == 'bob' else 18):
            px(4, y, h); px(15, y, h)
            if style == 'long' and y > 10: px(5, y, h); px(14, y, h)
    if style == 'bun':
        for x in range(8, 12): px(x, 0, h); px(x, 1, h)
    # brows, eyes, cheeks, mouth
    for x in (7, 8): px(x, 7, h)
    for x in (11, 12): px(x, 7, h)
    for x in (7, 12): px(x, 9, '#14202b')
    px(8, 9, '#14202b'); px(11, 9, '#14202b')
    px(6, 11, '#e88383'); px(13, 11, '#e88383')
    for x in range(8, 12): px(x, 12, '#9b3b3b')
    if 'glasses' in extras:  # thin frames, pale lenses, eyes showing through
        fr = '#3d6e99'
        for (x0, x1) in ((6, 9), (10, 13)):
            for x in range(x0, x1 + 1): px(x, 10, fr)
            px(x0, 9, fr); px(x1, 9, fr); px(x0, 8, fr); px(x1, 8, fr)
        px(9, 8, fr); px(10, 8, fr)
        for x in (7, 12): px(x, 9, '#14202b')
        px(8, 9, '#14202b'); px(11, 9, '#14202b')
    if 'beard' in extras:
        for y in range(12, 15):
            for x in range(6, 14):
                if not (y == 12 and 8 <= x <= 11): px(x, y, h)
        for x in range(7, 13): px(x, 15, h)
        for x in range(8, 12): px(x, 11, h)
    if 'earring' in extras: px(4, 11, '#f6c945')
    if 'cap' in extras:  # a sailor's cap
        for x in range(4, 16): px(x, 3, '#ffffff'); px(x, 4, '#ffffff')
        for x in range(5, 15): px(x, 2, '#ffffff')
        for x in range(4, 16): px(x, 5, '#14304a')
        px(9, 3, '#f6c945'); px(10, 3, '#f6c945')
    rects = ''.join(f'<rect x="{x}" y="{y}" width="1" height="1" fill="{g[y][x]}"/>' for y in range(W) for x in range(W) if g[y][x])
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" width="160" height="160" shape-rendering="crispEdges"><rect width="20" height="20" fill="{BG[bg]}"/>{rects}</svg>'

out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'public', 'art', 'faces')
os.makedirs(out, exist_ok=True)
for handle, spec in PEOPLE.items():
    open(os.path.join(out, handle + '.svg'), 'w').write(face(*spec))
print('drew', len(PEOPLE), 'faces')
