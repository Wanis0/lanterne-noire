"""Polices en pixels : des tables de lettres vers des .fnt et .png lus par Godot.

Capitales et chiffres : polices « big » (5x7) et « mini » (3x5) de pixelfx, licence MIT (voir LICENCES.md).
Minuscules, accents et graisse : dessinés pour ce jeu.
Usage : python3 tools/police.py
"""
import re, sys
import numpy as np
from PIL import Image

OUT = "assets/polices/"
hx = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))

BIG = """
A .###.|#...#|#...#|#####|#...#|#...#|#...#
B ####.|#...#|#...#|####.|#...#|#...#|####.
C .###.|#...#|#....|#....|#....|#...#|.###.
D ####.|#...#|#...#|#...#|#...#|#...#|####.
E #####|#....|#....|####.|#....|#....|#####
F #####|#....|#....|####.|#....|#....|#....
G .###.|#...#|#....|#.###|#...#|#...#|.####
H #...#|#...#|#...#|#####|#...#|#...#|#...#
I ###|.#.|.#.|.#.|.#.|.#.|###
J ..###|...#.|...#.|...#.|...#.|#..#.|.##..
K #...#|#..#.|#.#..|##...|#.#..|#..#.|#...#
L #....|#....|#....|#....|#....|#....|#####
M #...#|##.##|#.#.#|#.#.#|#...#|#...#|#...#
N #...#|#...#|##..#|#.#.#|#..##|#...#|#...#
O .###.|#...#|#...#|#...#|#...#|#...#|.###.
P ####.|#...#|#...#|####.|#....|#....|#....
Q .###.|#...#|#...#|#...#|#.#.#|#..#.|.##.#
R ####.|#...#|#...#|####.|#.#..|#..#.|#...#
S .####|#....|#....|.###.|....#|....#|####.
T #####|..#..|..#..|..#..|..#..|..#..|..#..
U #...#|#...#|#...#|#...#|#...#|#...#|.###.
V #...#|#...#|#...#|#...#|#...#|.#.#.|..#..
W #...#|#...#|#...#|#.#.#|#.#.#|#.#.#|.#.#.
X #...#|#...#|.#.#.|..#..|.#.#.|#...#|#...#
Y #...#|#...#|.#.#.|..#..|..#..|..#..|..#..
Z #####|....#|...#.|..#..|.#...|#....|#####
0 .###.|#...#|#...#|#...#|#...#|#...#|.###.
1 .#.|##.|.#.|.#.|.#.|.#.|###
2 .###.|#...#|....#|...#.|..#..|.#...|#####
3 #####|...#.|..#..|...#.|....#|#...#|.###.
4 ...#.|..##.|.#.#.|#..#.|#####|...#.|...#.
5 #####|#....|####.|....#|....#|#...#|.###.
6 ..##.|.#...|#....|####.|#...#|#...#|.###.
7 #####|....#|...#.|..#..|.#...|.#...|.#...
8 .###.|#...#|#...#|.###.|#...#|#...#|.###.
9 .###.|#...#|#...#|.####|....#|...#.|.##..
! #|#|#|#|#|.|#
? .###.|#...#|....#|...#.|..#..|.....|..#..
+ .....|..#..|..#..|#####|..#..|..#..|.....
- ....|....|....|####|....|....|....
. .|.|.|.|.|.|#
, ..|..|..|..|..|.#|.#|#.
: .|.|#|.|.|#|.
/ ....#|....#|...#.|..#..|.#...|#....|#....
% ##...|##..#|...#.|..#..|.#...|#..##|...##
' #|#|.|.|.|.|.
< ...#|..#.|.#..|#...|.#..|..#.|...#
> #...|.#..|..#.|...#|..#.|.#..|#...
( ..#|.#.|#..|#..|#..|.#.|..#
) #..|.#.|..#|..#|..#|.#.|#..
a ....|....|.##.|...#|.###|#..#|.###
b #...|#...|###.|#..#|#..#|#..#|###.
c ....|....|.###|#...|#...|#...|.###
d ...#|...#|.###|#..#|#..#|#..#|.###
e ....|....|.##.|#..#|####|#...|.###
f .##|#..|###|#..|#..|#..|#..
g ....|....|.###|#..#|#..#|.###|...#|...#|.##.
h #...|#...|###.|#..#|#..#|#..#|#..#
i #|.|#|#|#|#|#
j .#|..|.#|.#|.#|.#|.#|.#|#.
k #...|#...|#..#|#.#.|##..|#.#.|#..#
l #.|#.|#.|#.|#.|#.|.#
m .....|.....|####.|#.#.#|#.#.#|#.#.#|#.#.#
n ....|....|###.|#..#|#..#|#..#|#..#
o ....|....|.##.|#..#|#..#|#..#|.##.
p ....|....|###.|#..#|#..#|#..#|###.|#...|#...
q ....|....|.###|#..#|#..#|#..#|.###|...#|...#
r ...|...|#.#|##.|#..|#..|#..
s ....|....|.###|#...|.##.|...#|###.
t #..|#..|###|#..|#..|#..|.##
u ....|....|#..#|#..#|#..#|#..#|.###
v .....|.....|#...#|#...#|.#.#.|.#.#.|..#..
w .....|.....|#...#|#.#.#|#.#.#|#.#.#|.#.#.
x ....|....|#..#|#..#|.##.|#..#|#..#
y ....|....|#..#|#..#|#..#|.###|...#|...#|.##.
z ....|....|####|...#|.##.|#...|####
œ .......|.......|.##.##.|#..#..#|#..####|#..#...|.##.###
"""
# lettres grasses redessinées ; les autres sont épaissies d'un pixel vers la droite
GRAS = """
M ##...##|###.###|#######|##.#.##|##...##|##...##|##...##
W ##...##|##...##|##...##|##.#.##|#######|###.###|##...##
N ##..##|###.##|######|##.###|##..##|##..##|##..##
Q .####.|##..##|##..##|##..##|##.###|.####.|....##
m .......|.......|######.|##.#.##|##.#.##|##.#.##|##.#.##
w .......|.......|##...##|##.#.##|##.#.##|#######|.##.##.
4 ...##.|..###.|.####.|##.##.|######|...##.|...##.
% ##..##|##..##|...##.|..##..|.##...|##..##|##..##
œ ........|........|.######.|##.##.##|##.#####|##.##...|.######.
"""
MINI = """
A .##.|#..#|####|#..#|#..#
B ###.|#..#|###.|#..#|###.
C .###|#...|#...|#...|.###
D ###.|#..#|#..#|#..#|###.
E ###|#..|##.|#..|###
F ###|#..|##.|#..|#..
G .###|#...|#.##|#..#|.###
H #..#|#..#|####|#..#|#..#
I #|#|#|#|#
J ..#|..#|..#|#.#|.#.
K #..#|#.#.|##..|#.#.|#..#
L #..|#..|#..|#..|###
M #...#|##.##|#.#.#|#...#|#...#
N #..#|##.#|####|#.##|#..#
O .##.|#..#|#..#|#..#|.##.
P ###.|#..#|###.|#...|#...
Q .##.|#..#|#..#|#.##|.###
R ###.|#..#|###.|#.#.|#..#
S .###|#...|.##.|...#|###.
T ###|.#.|.#.|.#.|.#.
U #..#|#..#|#..#|#..#|.##.
V #.#|#.#|#.#|#.#|.#.
W #...#|#...#|#.#.#|##.##|#...#
X #.#|#.#|.#.|#.#|#.#
Y #.#|#.#|.#.|.#.|.#.
Z ####|...#|.##.|#...|####
Œ .####|#.#..|#.##.|#.#..|.####
0 .##.|#..#|#..#|#..#|.##.
1 .#|##|.#|.#|.#
2 ###.|...#|.##.|#...|####
3 ###.|...#|.##.|...#|###.
4 #.#.|#.#.|####|..#.|..#.
5 ####|#...|###.|...#|###.
6 .##.|#...|###.|#..#|.##.
7 ####|...#|..#.|.#..|.#..
8 .##.|#..#|.##.|#..#|.##.
9 .##.|#..#|.###|...#|.##.
+ ...|.#.|###|.#.|...
- ...|...|###|...|...
! #|#|#|.|#
? ##.|..#|.#.|...|.#.
. .|.|.|.|#
, ..|..|..|.#|#.
: .|#|.|#|.
/ ..#|..#|.#.|#..|#..
% #.#|..#|.#.|#..|#.#
' #|#|.|.|.
( .#|#.|#.|#.|.#
) #.|.#|.#|.#|#.
< ..#|.#.|#..|.#.|..#
> #..|.#.|..#|.#.|#..
"""
ACC = {"aigu": ".#|#.", "grave": "#.|.#", "circ": ".#.|#.#", "trema": "#.#"}
COMP = {"é": "e aigu", "è": "e grave", "ê": "e circ", "ë": "e trema", "à": "a grave", "â": "a circ", "î": "ı circ", "ï": "ı trema",
        "ô": "o circ", "û": "u circ", "ù": "u grave", "ç": "c cedille"}


def table(src):
    o = {}
    for l in src.strip().split("\n"):
        k, r = l[0], l[2:].split("|")
        o[k] = np.array([[c == "#" for c in x] for x in r])
    return o


def gras(t):
    o = {k: np.pad(v, ((0, 0), (0, 1))) | np.pad(v, ((0, 0), (1, 0))) for k, v in t.items()}
    o.update(table(GRAS))
    return o


def glyphes(t, s, cap):
    """Lettre -> (masque à l'échelle s, lignes au-dessus du haut des capitales)."""
    o, comp = {}, dict(COMP)
    big = lambda a: np.repeat(np.repeat(a, s, 0), s, 1)
    if "ı" not in t and "i" in t:
        t["ı"] = t["i"].copy(); t["ı"][0] = False
    comp.update({k.upper(): (v[0].upper() if v[0] != "ı" else "I") + v[1:] for k, v in COMP.items()})
    for k, a in t.items():
        o[k] = (big(a), 0)
    for k, d in comp.items():
        b, ac = d.split(" ")
        if b not in t: continue
        a = big(t[b])
        if ac == "cedille":
            c = big(np.array([[0, 1], [1, 0]], bool)); x = max(0, (a.shape[1] - c.shape[1]) // 2)
            m = np.zeros((cap * s + c.shape[0], a.shape[1]), bool); m[:cap * s] = a[:cap * s]; m[cap * s:, x:x + c.shape[1]] = c
            o[k] = (m, 0); continue
        c = big(np.array([[q == "#" for q in r] for r in ACC[ac].split("|")]))
        top = np.argmax(a.any(1)); w = max(a.shape[1], c.shape[1]); up = max(0, c.shape[0] + 1 - top)
        m = np.zeros((a.shape[0] + up, w), bool); m[up:, (w - a.shape[1]) // 2:(w - a.shape[1]) // 2 + a.shape[1]] = a
        x = (w - c.shape[1] + (1 if ac == "aigu" else 0)) // 2; y = up + top - 1 - c.shape[0]; m[y:y + c.shape[0], x:x + c.shape[1]] |= c
        o[k] = (m, up)
    o["’"] = o["'"]
    return o


def peindre(m, up, capx, st, s):
    """Dégradé, arête claire en haut, dessous ombré, contour sombre et ombre portée."""
    ow = st.get("ow", 1) if st.get("trait") else 0
    p = ow + 1 if ow else 0
    M = np.pad(m, ((p, p + ow), (p, p + (1 if ow else 0)))); H, W = M.shape
    o = np.zeros((H, W, 4), np.uint8); F = np.array([hx(c) for c in st["fond"]]); n = len(F)
    v = (np.arange(H) - p - up + .5) / capx; i = np.clip(np.floor((1 - v) * n).astype(int), 0, n - 1)
    sh = lambda dy, dx: np.roll(np.roll(M, dy, 0), dx, 1)
    I = np.repeat(i[:, None], W, 1)
    if s > 1: I = np.where(M & ~sh(0, 1), np.minimum(I + 1, n - 1), I)
    c = F[I]
    if s > 1:
        c[M & ~sh(-1, 0)] = hx(st["dessous"]); c[M & ~sh(1, 0)] = hx(st["arete"])
    if ow:
        D = np.zeros_like(M)
        for dy in range(-ow, ow + 1):
            for dx in range(-ow, ow + 1):
                if ow < 2 or abs(dx) + abs(dy) < 4: D |= sh(dy, dx)
        S = np.roll(D, 1, 0) | D
        o[S] = (*hx(st["trait"]), 235); o[D] = (*hx(st["trait"]), 255)
    o[M, :3] = c[M]; o[M, 3] = 255
    return o, p


def ecrire(nom, t, s, cap, st, esp=1, blanc=3, montee=3):
    G = glyphes(dict(t), s, cap); L, x, y, h = [], 0, 0, 0; pg = np.zeros((512, 512, 4), np.uint8)
    top = montee * s + 1; ligne = (cap + montee + 2) * s + 1
    for k, (m, up) in sorted(G.items()):
        if k == "ı": continue
        im, p = peindre(m, up, cap * s, st, s)
        if x + im.shape[1] + 1 > 512: x, y, h = 0, y + h + 1, 0
        pg[y:y + im.shape[0], x:x + im.shape[1]] = im
        L.append((ord(k), x, y, im.shape[1], im.shape[0], -p, top - up - p, m.shape[1] + esp * s)); x += im.shape[1] + 1; h = max(h, im.shape[0])
    if "a" not in t:                                                             # police de capitales : les minuscules y renvoient
        L += [(ord(chr(c[0]).lower()), *c[1:]) for c in L if chr(c[0]).lower() != chr(c[0])]
    for k in (32, 160): L.append((k, 0, 511, 0, 0, 0, 0, blanc * s))
    H = 1 << int(np.ceil(np.log2(y + h + 1))); Image.fromarray(pg[:H]).save(f"{OUT}{nom}.png")
    z = cap * s
    with open(f"{OUT}{nom}.fnt", "w") as f:
        f.write(f'info face="{nom}" size={z} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0\n')
        f.write(f"common lineHeight={ligne} base={top + z} scaleW=512 scaleH={H} pages=1 packed=0 alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0\n")
        f.write(f'page id=0 file="{nom}.png"\nchars count={len(L)}\n')
        for c in L: f.write("char id=%d x=%d y=%d width=%d height=%d xoffset=%d yoffset=%d xadvance=%d page=0 chnl=15\n" % c)


NEUTRE = dict(fond=["b4b4c0", "dcdce4", "ffffff"], arete="ffffff", dessous="8c8c9c", trait="0d0a14")
OR = dict(fond=["d48e18", "f5b92c", "ffde5e", "fff4bc"], arete="ffffff", dessous="9a5a0e", trait="2a1405")
FEU = dict(fond=["d8301c", "f4641e", "ffa02c", "ffe06a"], arete="fff8d8", dessous="8c1414", trait="2a0a0c")

if __name__ == "__main__":
    b, m = table(BIG), table(MINI); g = gras(b)
    plat = dict(fond=["ffffff"])
    ecrire("texte", b, 1, 7, plat, montee=3)
    ecrire("gras", g, 1, 7, plat, montee=3)
    ecrire("cerne", g, 1, 7, dict(NEUTRE, fond=["d0d0dc", "ffffff"]), montee=3)
    ecrire("moyen", m, 2, 5, NEUTRE, blanc=2)
    ecrire("moyen_or", m, 2, 5, OR, blanc=2)
    ecrire("grand", b, 2, 7, NEUTRE)
    ecrire("grand_or", b, 2, 7, OR)
    ecrire("grand_feu", b, 2, 7, FEU)
    ecrire("geant_or", b, 4, 7, dict(OR, ow=2))
    ecrire("geant_feu", b, 4, 7, dict(FEU, ow=2))
