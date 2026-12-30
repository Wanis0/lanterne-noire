"""Essai : anime le loup, le buffle et le yaksha générés (une seule pose chacun)."""
import sys, math, numpy as np
from PIL import Image, ImageDraw, ImageOps
_t = open("tools/monstres.py").read(); exec(_t[:_t.index("\n# hanche")]); exec(_t[_t.index("def strike"):_t.index("SRC = {}")])
from chibi_outils import s2
from scipy import ndimage as nd
def braise_y(h, s, v): return (0.01, min(1, s * 2.0), min(1, v * 1.2)) if 0.6 < h < 0.95 else (h, s, v)
S = sys.argv[1] + "/chibi/"; T = 2 * math.pi

def poly(sh, pts):
    m = Image.new("L", (sh[1], sh[0])); ImageDraw.Draw(m).polygon([(px + PAD, py + PAD) for px, py in pts], fill=1); return np.array(m) > 0

def tourne(a, ang, piv):
    big = s2(s2(a)); h, w = a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; k = math.radians(ang); X, Y = x - piv[0], y - piv[1]
    u = np.floor((X * math.cos(k) + Y * math.sin(k) + piv[0] + .5) * 4).astype(int); v = np.floor((-X * math.sin(k) + Y * math.cos(k) + piv[1] + .5) * 4).astype(int)
    ok = (u >= 0) & (u < 4 * w) & (v >= 0) & (v < 4 * h); o = np.zeros_like(a); o[ok] = big[v[ok], u[ok]]; return o

def quadru(a, p, legs, pas, bob, tete, queue):
    """legs : (contour, hanche, sol, phase, devant). La patte glisse au sol puis se lève pour revenir."""
    m = np.zeros(a.shape[:2], bool); arr, dev = [], []
    b = round(bob * math.sin(2 * p))
    for pts, hy, sol, q, devant in legs:
        z = poly(a.shape, pts) & (a[..., 3] > 0) & ~m; m |= z; s, up = math.sin(p + q), max(0., math.cos(p + q))
        l = warp(cut(a, z), lambda x, y: pas * s * ramp(y - PAD, hy, sol), lambda x, y: b * (1 - ramp(y - PAD, hy, sol)) - round(up * pas * .7) * ramp(y - PAD, hy, sol - 4))
        (dev if devant else arr).append(l)
    corps = warp(cut(a, ~m), lambda x, y: 0 * x, lambda x, y: b + tete * ramp(x - PAD, 78, 112) * math.sin(2 * p + 1) + queue * ramp(34 - (x - PAD), 0, 30) * math.sin(p))
    return mend(over(*arr, corps, *dev), a)

def net(q):
    l, n = nd.label(q[..., 3] > 0, np.ones((3, 3))); t = np.bincount(l.ravel()); o = q.copy(); o[(t[l] < 40)] = 0; return o

def sauve(k, walk, att, var):
    walk, att = [net(i) for i in walk], [net(i) for i in att]
    for n, f in ((k, None), var):
        for t, l in (("walk", walk), ("attack", att)): Image.fromarray(np.concatenate([recolor(i, f) if f else i for i in l], 1)).save(f"assets/sprites/{n}_{t}.png")
    b = walk[0]; ys = np.nonzero(b[..., 3].any(1))[0]; print(k, b.shape[1], b.shape[0], "pieds", ys.max() + 1, "haut", np.ptp(ys))

L = lambda n: np.array(Image.open(S + n + ".png").convert("RGBA")); P = [T * i / 8 for i in range(8)]
loup = pad(L("loup")); LL = [([(48, 74), (66, 74), (72, 99), (49, 99)], 76, 98, math.pi, 0), ([(27, 78), (41, 86), (41, 103), (27, 103)], 80, 100, 0, 1),
      ([(66, 80), (84, 78), (92, 90), (104, 93), (104, 103), (84, 103), (76, 92)], 80, 100, math.pi * .9, 1)]
sauve("loup", [quadru(loup, p, LL, 7, 1.5, 2, 4) for p in P], strike(loup, PAD + 100, "bete"), ("loup_spectre", spectre))
buf = pad(L("buffle")); r = buf[..., 0].astype(int); corde = (r > 100) & (buf[..., 1] < 50)
BL = [([(30, 81), (45, 81), (54, 105), (32, 105)], 82, 103, math.pi, 0), ([(77, 82), (96, 82), (108, 105), (86, 105)], 82, 103, .3, 0),
      ([(3, 80), (24, 86), (24, 105), (3, 105)], 82, 103, 0, 1), ([(52, 92), (60, 80), (79, 80), (78, 99), (54, 102)], 82, 99, math.pi + .3, 1)]
def bw(p):
    a = buf.copy(); c = cut(buf, corde); o = quadru(a, p, BL, 6, 1.5, 2, 3); return over(o, warp(c, lambda x, y: 2 * ramp(y - PAD, 70, 96) * math.sin(p), lambda x, y: 0 * x + round(1.5 * math.sin(2 * p))))
sauve("buffle", [bw(p) for p in P], strike(buf, PAD + 103, "bete"), ("buffle_braise", braise))
y0 = np.array(ImageOps.mirror(Image.fromarray(L("yaksha")))); yk = np.pad(y0, ((46, 6), (34, 34), (0, 0))); OX, OY = 34, 46
y, x = np.mgrid[0:yk.shape[0], 0:yk.shape[1]]; X, Y = x - OX, y - OY; c = yk[..., :3].astype(int); vis = yk[..., 3] > 0
gris = vis & (np.ptp(c, 2) < 22) & (X > 80) & (Y > 80) & (Y < 113) & ~((X < 91) & (Y > 92))
bras = vis & (((X >= 71) & (Y >= 44) & (Y < 88) & ~((X < 76) & (Y > 66))) | gris) & ~((X < 84) & (Y > 88) & ~gris)
epaule = (OX + 72, OY + 51); A = vis & (X < 45) & (Y >= 97); B = vis & (X >= 64) & (Y >= 97) & ~bras
def cerne(q, zone):
    m = q[..., 3] > 0; d = m | np.roll(m, 1, 0) | np.roll(m, -1, 0) | np.roll(m, 1, 1) | np.roll(m, -1, 1); o = q.copy(); o[d & ~m & zone] = (10, 6, 12, 255); return o
def yp(p=0, pas=0, ang=0, lean=0, dx=0, drop=0, bob=0):
    legs = []
    for z, q in ((A, p), (B, p + math.pi)):
        s, up = math.sin(q), max(0., math.cos(q)); legs.append(warp(cut(yk, z), lambda x, y: pas * s * ramp(y - OY, 90, 112), lambda x, y: -round(up * pas * .7) * ramp(y - OY, 92, 106)))
    haut = lambda q: warp(q, lambda x, y: lean * ramp(OY + 100 - y, 0, 70) + dx * ramp(OY + 112 - y, 0, 22), lambda x, y: (bob + drop) * ramp(OY + 112 - y, 0, 20))
    corps = cut(yk, ~(A | B | (bras & (X >= 74)))); corps = cerne(corps, bras)
    t = over(legs[0], legs[1], haut(corps)); t = mend(t, cut(yk, ~bras)); b = tourne(cut(yk, bras), ang, epaule)
    return over(t, haut(cerne(b, x > epaule[0] + 5) if abs(ang) > 20 else b))
att = [yp(ang=-60, lean=-5, dx=-3), yp(ang=-125, lean=-9, dx=-5), yp(ang=8, lean=15, dx=9, drop=6), yp(ang=14, lean=13, dx=9, drop=5), yp(ang=5, lean=4, dx=3)]
sauve("yaksha", [yp(p, 6, 5 * math.sin(p), 2, 0, 0, -round(3 * abs(math.sin(p)))) for p in P], att, ("yaksha_braise", braise_y))
rows = [("loup_walk", 5), ("buffle_walk", 5), ("yaksha_walk", 5), ("yaksha_attack", 5), ("loup_attack", 5)]; f = Image.new("RGBA", (200 * 5, 170 * 5), (74, 130, 62, 255))
for j, (n, k) in enumerate(rows):
    s = Image.open(f"assets/sprites/{n}.png").convert("RGBA"); w = s.width // (8 if "walk" in n else 5)
    for i in range(k): f.alpha_composite(s.crop((i * w, 0, i * w + w, s.height)), (i * 200, j * 170 + 170 - s.height))
f.resize((2000, 1700), 0).save(S + "betes.png")
