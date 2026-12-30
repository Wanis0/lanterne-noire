import sys, math, numpy as np
sys.path.insert(0, "tools")
from PIL import Image
_t = open("tools/monstres.py").read(); exec(_t[:_t.index("Z = lambda")]); ramp = lambda v, a, b: np.clip((v - a) / (b - a), 0, 1)
import heros
S = sys.argv[1] + "/chibi/"
L = lambda n: np.array(Image.open(S + n).convert("RGBA"))
a, b = L("h2.png"), L("h4.png"); H = W = 128; y, x = np.mgrid[0:H, 0:W]
rgb = lambda q: [q[..., i].astype(int) for i in range(3)]
isred = lambda q: (lambda r, g, c: (q[..., 3] > 0) & (r > 55) & (r > 1.9 * g) & (g < 60))(*rgb(q))
def lut(q, m, stops):
    v = q[..., 0].astype(float); o = q.copy(); xs = [s[0] for s in stops]
    for c in range(3): o[..., c][m] = np.interp(v, xs, [s[1][c] for s in stops])[m]
    return o
# corps : sans chapeau, écharpe vive, galons dorés
skin = heros.skin(a)
body = cut(a, ~((y < 55) | (skin & (y < 60)) | ((x < 54) & (y < 58))))
body = lut(body, isred(body), [(60, (92, 12, 14)), (90, (128, 16, 16)), (140, (196, 34, 26))])
r, g, c = rgb(body); trim = (body[..., 3] > 0) & (abs(r - g) < 16) & (g > 66) & (g < 150) & ((y > 80) | (x > 84)) & (y < 109)
o = body.copy(); o[trim & (g < 90), :3] = (176, 112, 34); o[trim & (g >= 90), :3] = (234, 178, 66); body = o
# main : poing du n°3
body = cut(body, ~((x >= 97) & (y < 80)))
fist = b[80:88, 51:61].copy(); 
# tête du n°3
head = cut(b, ((y <= 48) & ~((y >= 45) & isred(b) & (x < 85))))
hd = np.roll(np.roll(head, 9, 0), 10, 1)
A = (x >= 67) & (y >= 60) & (y <= 79) & ~((y > 66 + (x - 66) * .05 + 10) & (x < 84)) & ~isred(body)
arm = cut(body, A); arm[68:76, 96:106] = np.where(fist[..., 3:] > 0, fist, arm[68:76, 96:106])
torso = cut(body, ~(A & (x >= 79)))
P = 48; big = lambda q: np.pad(q, ((58, 0), (22, 224 - 128 - 22), (0, 0)))[:184]   # 224x184, pieds (84,168)
OX, OY = 22, 58
torso, arm, hd = big(torso), big(arm), big(hd); y, x = np.mgrid[0:184, 0:224]
LEG = (y >= OY + 80)
scarf = lambda X: ramp(OX + 54 - X, 0, 38)

def s2(q):
    p = np.pad(q, ((1, 1), (1, 1), (0, 0))); e = lambda u, v: (u == v).all(-1)
    B, D, F, Hh, E = p[:-2, 1:-1], p[1:-1, :-2], p[1:-1, 2:], p[2:, 1:-1], q
    k = ~e(B, Hh) & ~e(D, F); o = np.repeat(np.repeat(q, 2, 0), 2, 1)
    for (i, j), m, n in (((0, 0), D, B), ((0, 1), B, F), ((1, 0), D, Hh), ((1, 1), Hh, F)):
        z = k & e(m, n); t = o[i::2, j::2]; t[z] = m[z]
    return o

ARM4 = s2(s2(arm))
def rot(ang, piv, t=(0, 0)):
    """Tourne le bras autour de l'épaule, à partir d'un agrandissement quadruple."""
    k = math.radians(ang); X, Y = x - piv[0] - t[0], y - piv[1] - t[1]
    u = X * math.cos(k) + Y * math.sin(k) + piv[0]; v = -X * math.sin(k) + Y * math.cos(k) + piv[1]
    ui, vi = np.floor((u + .5) * 4).astype(int), np.floor((v + .5) * 4).astype(int)
    ok = (ui >= 0) & (ui < 896) & (vi >= 0) & (vi < 736); o = np.zeros_like(arm); o[ok] = ARM4[vi[ok], ui[ok]]; return o

SH = (OX + 72, OY + 66); HAND = (OX + 101, OY + 72)
def weapon(img, hand, ang, kind="jian"):
    full = np.zeros((184, 224, 4), np.uint8)
    heros.TOP = heros.RIGHT = 0; w0, h0 = heros.W, heros.H; heros.W, heros.H = 224, 184
    out = heros.weapon(img, hand, ang, kind); heros.W, heros.H = w0, h0; return out

def pose(p=0., bras=0., lame=-50., k=1., bob=0., lean=0., dx=0., lift=(0, 0), hat=0., kind="jian", drop=0.):
    """k : écart des jambes ; lean : penché ; dx : tout le haut avance ; drop : flexion."""
    cx = OX + 63
    leg = lambda X, Y: (X - cx) * (1 - 1 / 1) 
    t = torso.copy()
    # jambes resserrées : on relit l'image plus loin du centre
    yy = np.clip(y, 0, 183); q = ramp(y, OY + 78, OY + 104); kk = 1 - (1 - k) * q
    sx = np.rint(cx + (x - cx) / kk).astype(int); up = np.where(x < cx, lift[0], lift[1]) * ramp(y, OY + 88, OY + 100)
    bd = np.rint((bob + drop * 1.0) * (1 - ramp(y, OY + 84, OY + 108))).astype(int)
    wave = np.rint(3.2 * scarf(x) * np.sin(p + (OX + 54 - x) * .11) * (y < OY + 92)).astype(int)
    sh = np.rint((lean * ramp(OY + 100 - y, 0, 70) + dx * ramp(OY + 106 - y, 0, 26))).astype(int)
    sx = sx - sh; sy = np.rint(y - bd + up - wave).astype(int)
    ok = (sx >= 0) & (sx < 224) & (sy >= 0) & (sy < 184); B = np.zeros_like(t); B[ok] = t[sy[ok], sx[ok]]
    s1 = lambda Y: round(lean * float(ramp(OY + 100 - Y, 0, 70)) + dx); bb = round(bob + drop)
    h = np.roll(np.roll(hd, bb + round(hat), 0), s1(OY + 45), 1)
    m = over(h, B); tr = (s1(SH[1]), bb); r = rot(bras, SH, tr)
    k_ = math.radians(bras); ux, uy = HAND[0] - SH[0], HAND[1] - SH[1]
    hand = (round(SH[0] + tr[0] + ux * math.cos(k_) - uy * math.sin(k_)), round(SH[1] + tr[1] + ux * math.sin(k_) + uy * math.cos(k_)))
    m = over(m, r)
    return weapon(m, hand, lame, kind)

T = 2 * math.pi
for kind in ("jian", "baton", "guandao"):
    g = -52 if kind == "jian" else -38
    out = {
        "idle": [pose(T * i / 8, bras=2 * math.sin(T * i / 8), lame=g + 2 * math.sin(T * i / 8), bob=1 if 2 <= i <= 5 else 0, hat=0 if i not in (3, 4) else 0, kind=kind) for i in range(8)],
        "run": [pose(T * i / 8, bras=22, lame=18, k=(1.08, .72, .38, .7)[i % 4], bob=(1, 0, -3, -2)[i % 4], lean=9, lift=((0, 0), (3, 0), (4, 0), (0, 3))[i % 4] if i < 4 else ((0, 0), (0, 3), (0, 4), (3, 0))[i % 4], kind=kind) for i in range(8)],
        "attack": [pose(.5, bras=-105, lame=-150, lean=-5, dx=-3, k=.85, kind=kind), pose(1.4, bras=-70, lame=-70, lean=3, dx=4, k=1, kind=kind), pose(2.4, bras=-4, lame=4, lean=11, dx=9, k=1.15, drop=3, kind=kind),
                   pose(3.2, bras=16, lame=30, lean=10, dx=9, k=1.15, drop=4, kind=kind), pose(4.2, bras=34, lame=44, lean=6, dx=6, k=1.1, drop=3, kind=kind), pose(5.2, bras=10, lame=-20, lean=2, dx=2, kind=kind)],
        "cast": [pose(T * i / 6, bras=-60 - 6 * min(i, 3), lame=-88, bob=-min(i, 2), lean=-3, k=.8, kind=kind) for i in range(6)],
    }
    if kind != "jian":
        d, l1 = {"baton": ((44, 22, 14), (176, 104, 48)), "guandao": ((8, 32, 34), (52, 132, 112))}[kind]
        for l in out.values():
            for q in l:
                r, g_, c = rgb(q); v = np.maximum(np.maximum(r, g_), c); z = (q[..., 3] > 0) & (v < 92) & (v > 14) & (v - np.minimum(np.minimum(r, g_), c) < 18)
                t = np.clip((v - 14) / 76., 0, 1)[..., None]; q[..., :3][z] = np.rint(np.array(d) * (1 - t) + np.array(l1) * t)[z]
    for n, l in out.items(): Image.fromarray(np.concatenate(l, 1)).save(f"assets/sprites/hero_{kind}_{n}.png")
for kind in ("jian", "baton", "guandao"):
    i = Image.open(f"assets/sprites/hero_{kind}_idle.png").crop((78, 86, 120, 128)); bg = Image.new("RGBA", (42, 42), {"jian": (52, 66, 96, 255), "baton": (104, 68, 40, 255), "guandao": (46, 78, 68, 255)}[kind]); bg.alpha_composite(i); bg.save(f"assets/ui/portrait_{kind}.png")
rows = [np.concatenate([Image.open(f"assets/sprites/hero_{k}_{n}.png").crop((0, 0, 224 * 6, 184))]) for k, n in (("jian", "idle"), ("jian", "run"), ("jian", "attack"), ("guandao", "attack"))]
im = Image.fromarray(np.concatenate(rows, 0)); f = Image.new("RGBA", im.size, (74, 130, 62, 255)); f.alpha_composite(im); f.resize((im.width * 3 // 2 * 1, im.height * 3 // 2), 0).save(S + "anim.png")
