"""Anime les compagnons à partir de leur dessin natif 32x32 (art/generes/ami_<nom>.png).

    python3 tools/compagnons.py [nom...]

Écrit assets/sprites/ami_<nom>_idle.png et _run.png (8 images de 44x44, pieds en (22, 38)) et le portrait assets/ui/ami_<nom>.png.
Rien n'est redessiné : les pattes, les ailes et les queues du dessin sont déplacées pixel par pixel, puis le contour est refermé.
"""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, C, X0, Y0 = 8, 44, 6, 8            # images, côté d'une case, coin du dessin dans la case
NOIR = (13, 8, 8, 255)

# pattes : (x0, x1, phase) sous la ligne « hanche » ; aile : contour, articulation ; queue : contour, attache, amplitude
R = {
    "renard": {"hanche": 24, "pattes": [(8, 12, 0), (13, 17, .5), (18, 22, .5), (23, 27, 0)], "queue": ([(0, 2), (17, 2), (17, 15), (10, 18), (10, 27), (0, 27)], (16, 18), 1.6), "yeux": (22, 11, 29, 14, (200, 92, 32)), "fond": (74, 52, 60)},
    "chat": {"hanche": 23, "pattes": [(4, 8, 0), (9, 14, .5), (15, 19, .5), (20, 24, 0)], "queue": ([(2, 2), (9, 2), (9, 12), (2, 12)], (7, 13), 1.6), "yeux": (19, 10, 28, 13, (34, 33, 37)), "fond": (120, 92, 58)},
    "panda": {"hanche": 25, "pattes": [(8, 15, 0), (16, 23, .5)], "queue": ([(3, 11), (9, 11), (9, 22), (3, 22)], (10, 16), 1.4), "yeux": None, "fond": (70, 104, 74)},
    "dragon": {"ailes": [([(1, 2), (17, 2), (17, 9), (15, 16), (12, 17), (1, 13)], 16)], "queue": ([(1, 16), (8, 16), (8, 24), (1, 24)], (9, 21), 1.5), "fond": (52, 62, 92)},
    "grue": {"ailes": [([(1, 1), (10, 1), (17, 10), (16, 15), (14, 20), (8, 21), (1, 12)], 19), ([(16, 1), (25, 1), (25, 12), (20, 17), (16, 15)], 16)], "queue": ([(1, 21), (9, 21), (11, 26), (9, 30), (1, 30)], (11, 23), 1.0), "fond": (60, 84, 112)},
    "phenix": {"ailes": [([(1, 0), (8, 0), (17, 10), (16, 17), (11, 19), (1, 10)], 18), ([(25, 0), (31, 0), (31, 15), (24, 15)], 14)], "queue": ([(1, 21), (12, 21), (13, 31), (1, 31)], (14, 21), 1.6), "fond": (52, 54, 84)},
    "fantome": {"ourlet": 20, "fond": (62, 56, 92)},
    "lanterne": {"balance": 2.2, "fond": (46, 52, 74)},
}


def case(a, dx=0, dy=0):
    c = np.zeros((C, C, 4), np.uint8); c[Y0 + dy:Y0 + dy + 32, X0 + dx:X0 + dx + 32] = a
    return c


def masque(poly):
    m = Image.new("L", (C, C)); ImageDraw.Draw(m).polygon([(x + X0, y + Y0) for x, y in poly], fill=255)
    return np.array(m) > 0


def pose(c, d):
    o = d[..., 3] > 0; c[o] = d[o]


def bouge(src, f):
    """f(x, y) -> d'où vient le pixel (x, y)."""
    o = np.zeros_like(src)
    for y in range(C):
        for x in range(C):
            u, v = f(x, y); u, v = int(math.floor(u + .5)), int(math.floor(v + .5))
            if 0 <= u < C and 0 <= v < C: o[y, x] = src[v, u]
    return o


def contour(c):
    """Referme le trait noir là où un déplacement l'a ouvert, et retire les pixels seuls."""
    a = c[..., 3] > 0; clair = a & (c[..., :3].astype(int).sum(2) > 130)
    v = np.zeros_like(a); v[1:] |= clair[:-1]; v[:-1] |= clair[1:]; v[:, 1:] |= clair[:, :-1]; v[:, :-1] |= clair[:, 1:]
    c[v & ~a] = NOIR
    a = c[..., 3] > 0; n = np.zeros(a.shape, int)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if dx or dy: n += np.roll(a, (dy, dx), (0, 1))
    c[a & (n < 2)] = 0
    return c


def image(nom, a, i, court):
    r = R[nom]; t = i / N; s = math.sin(2 * math.pi * t)
    base = case(a); c = base.copy(); ailes = []
    if "ailes" in r:                                   # l'aile se replie autour de son articulation, le corps monte quand elle descend
        for poly, jy in r["ailes"]:
            m = masque(poly); w = np.where(m[..., None], base, 0); c[m] = 0
            k = .42 + .58 * math.cos(2 * math.pi * t); k = math.copysign(max(abs(k), .22), k); j = jy + Y0
            ailes.append(bouge(w, lambda x, y: (x, j + (y - j) / k)))
    if "queue" in r:
        poly, (ax, ay), amp = r["queue"]; m = masque(poly) & (c[..., 3] > 0); q = np.where(m[..., None], c, 0); c[m] = 0
        ax += X0; ay += Y0; haut = nom == "chat"; amp *= 1.3 if court else 1
        def onde(x, y):
            d = abs(ay - y) if haut else abs(ax - x); v = amp * min(1, d / 11) * math.sin(2 * math.pi * t - d * .22)
            return (x - v, y) if haut else (x, y - v)
        q = bouge(q, onde); pose(q, c); c = q
    if "pattes" in r:
        h = r["hanche"] + Y0
        if court:
            n = c.copy(); n[h:] = 0
            for x0, x1, ph in r["pattes"]:
                p = math.sin(2 * math.pi * (t + ph)); lev = max(0, math.cos(2 * math.pi * (t + ph))) * 2
                leg = np.zeros_like(c); leg[h:, x0 + X0:x1 + X0 + 1] = c[h:, x0 + X0:x1 + X0 + 1]
                pose(n, bouge(leg, lambda x, y: (x - 2.6 * p * min(1, (y - h + 1) / 5), y + (round(lev) if y > h else 0))))
            c = np.roll(n, -int(round(abs(s))), 0)
        elif i in (3, 4, 5, 6):                         # respiration : tout ce qui est au-dessus des hanches descend d'un pixel
            n = c.copy(); n[:h] = 0; haut = np.zeros_like(c); haut[1:h + 1] = c[:h]; pose(n, haut); c = n
        if not court and i == 5 and r["yeux"]:
            x0, y0, x1, y1, col = r["yeux"]; z = c[y0 + Y0 + 1:y1 + Y0 + 1, x0 + X0:x1 + X0]; vif = (z[..., 3] > 0) & (z[..., :3].max(2).astype(int) - z[..., :3].min(2) > 90)
            z[vif] = (*col, 255)
    if "ourlet" in r:
        h = r["ourlet"] + Y0
        c = bouge(c, lambda x, y: (x - (1.7 * min(1, (y - h) / 5) * math.sin(2 * math.pi * t - (y - h) * .5) if y > h else 0) - ((h - y) * .16 if court else 0), y))
        c = np.roll(c, int(round(s * 1.4)), 0)
    if "balance" in r:
        amp = r["balance"] * (1.5 if court else 1)
        c = bouge(c, lambda x, y: (x - amp * s * (y - Y0 - 4) / 26 + (2.5 * (y - Y0) / 26 if court else 0), y))
        f = (c[..., 0] > 225) & (c[..., 1] > 190) & (c[..., 3] > 0); k = .9 + .1 * math.cos(4 * math.pi * t)
        c[f, 1] = (c[f, 1] * k).astype(np.uint8); c[f, 2] = (c[f, 2] * k * k).astype(np.uint8)
        c = np.roll(c, int(round(math.cos(2 * math.pi * t))), 0)
    if ailes:
        for w in ailes[1:]:
            pose(w, c); c = w
        pose(c, ailes[0]); c = np.roll(c, int(round(1.6 * math.sin(2 * math.pi * t + .9))) * -1, 0)
    return contour(c)


def main():
    for nom in sys.argv[1:] or R:
        a = np.array(Image.open(os.path.join(ICI, "art", "generes", f"ami_{nom}.png")).convert("RGBA")); a[a[..., 3] < 128] = 0
        bas = np.where(a[..., 3].any(1))[0].max(); a = np.roll(a, 29 - bas, 0) if "pattes" in R[nom] else a
        d = 29 - bas if "pattes" in R[nom] else 0
        if d: R[nom] = {**R[nom], "hanche": R[nom]["hanche"] + d, "queue": ([(x, y + d) for x, y in R[nom]["queue"][0]], (R[nom]["queue"][1][0], R[nom]["queue"][1][1] + d), R[nom]["queue"][2]), "yeux": R[nom]["yeux"] and (R[nom]["yeux"][0], R[nom]["yeux"][1] + d, R[nom]["yeux"][2], R[nom]["yeux"][3] + d, R[nom]["yeux"][4])}
        for anim in ["idle", "run"]:
            Image.fromarray(np.concatenate([image(nom, a, i, anim == "run") for i in range(N)], 1)).save(os.path.join(ICI, "assets", "sprites", f"ami_{nom}_{anim}.png"))
        p = Image.new("RGBA", (42, 42), (*R[nom]["fond"], 255)); p.alpha_composite(Image.fromarray(a), (5, 5)); p.save(os.path.join(ICI, "assets", "ui", f"ami_{nom}.png"))
        g = Image.new("RGBA", (40, 40)); g.alpha_composite(Image.fromarray(a), (4, 4)); g.save(os.path.join(ICI, "assets", "ui", f"ami_{nom}_g.png"))
        print(nom, "ok")


main()
