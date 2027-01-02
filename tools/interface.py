"""Interface en pixels : plaques, boutons, rubans, anneaux, icônes, portraits. 1 pixel = 1 unité d'interface.

Le style (plaques nuit à liseré clair, rubans cousus, lettres biseautées) suit les effets « ui » de pixelfx,
licence MIT ; la plaque reprend le principe de sa fonction panel(). Voir LICENCES.md.
Usage : python3 tools/interface.py   (après node tools/icones.js)
"""
import sys, glob, os
import numpy as np
from PIL import Image
from scipy import ndimage as nd

SRC, OUT = "art/lisse/ui/", "assets/ui/"
hx = lambda s: tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))
ENCRE = "0d0a14"
# contour, liseré, haut, corps, bas
TONS = {
    "nuit": ("0d0a14", "5a4f74", "2a2338", "211b2d", "15111c"), "carte": ("15111c", "75689a", "3d3454", "332a48", "241d33"),
    "verrou": ("15111c", "3e384a", "26222f", "221e2a", "191620"), "vert": ("0b2414", "b4f47c", "46b552", "2f9147", "1c5c37"),
    "or": ("2a1405", "ffe88a", "f0a828", "d48418", "8a4a0e"), "rouge": ("2a080c", "ff9a74", "e04a30", "bc2f2a", "7a1820"),
    "violet": ("15111c", "9a8cc4", "544878", "463b66", "2d2546"), "gris": ("15111c", "726c80", "48444f", "3e3a45", "2a2731"),
    "bulle": ("15111c", "ffffff", "eef0fa", "dfe2f2", "a9b0d0"),
}
RARETE = [("3a3f4a", "a9b0ba", "eef2f6"), ("1c4a2c", "57b85c", "c4f0b0"), ("163c70", "4a98ec", "c4e8ff"), ("40206c", "a45cf0", "e8caff"), ("7a3e08", "f0a82c", "fff0a8"), ("761020", "f04a40", "ffd0a8")]


def save(a, n): Image.fromarray(a.astype(np.uint8)).save(f"{OUT}{n}.png")


def plaque(w, h, c, r=3, bas=2, haut=1, enfonce=False):
    yy, xx = np.mgrid[0:h, 0:w] + .5; o = np.zeros((h, w, 4))
    cx = np.maximum(np.maximum(r - xx, xx - (w - r)), 0); cy = np.maximum(np.maximum(r - yy, yy - (h - r)), 0)
    e = np.where((cx > 0) & (cy > 0), r - np.hypot(cx, cy), np.minimum(np.minimum(xx, w - xx), np.minimum(yy, h - yy)))
    v = [hx(k) for k in c]; o[..., :3] = np.where((yy < h * .45)[..., None], v[2], v[3])
    if enfonce: o[..., :3] = v[3]; o[yy < 1 + bas, :3] = v[4]
    else: o[yy < 1 + haut, :3] = v[1]; o[yy > h - 1 - bas, :3] = v[4]
    o[e < 1, :3] = v[0]; o[..., 3] = 255 * (e >= 0); return o


def plaques():
    for k in ("nuit", "carte", "verrou"): save(plaque(24, 24, TONS[k]), "p_" + k)
    a = plaque(24, 24, TONS["nuit"], 4); a[1, 4:-4, :3] = hx("ffde5e"); a[2, 2:-2, :3] = hx("9a5a0e"); a[1, 3, :3] = a[1, -4, :3] = hx("d48e18"); save(a, "p_panneau")
    a = plaque(24, 24, ("9a5a0e", "ffde5e", "4a3a4c", "3e3044", "2a1f30")); save(a, "p_carte_or")
    a = plaque(24, 24, TONS["nuit"]); a[..., 3] *= .86; save(a, "p_voile")
    # onglets : le bas est ouvert, celui de l'écran affiché a la couleur du panneau et un liseré d'or
    a = plaque(24, 30, ("75689a", "ffde5e", "2a2338", "2a2338", "2a2338"), 4)[:24]; a[2, 3:-3, :3] = hx("9a5a0e"); save(a, "onglet_on")
    a = plaque(24, 30, ("3e384a", "3e384a", "221c30", "1e1929", "1e1929"), 4)[:24]; save(a, "onglet")
    a = plaque(24, 30, ("9a5a0e", "4a3a4c", "4a3a4c", "3e3044", "2a1f30"), 4)[6:]; save(a, "nav_on")
    for k in ("vert", "or", "rouge", "violet", "gris"):
        save(plaque(24, 24, TONS[k], 3, 3), "b_" + k + "_n"); save(plaque(24, 24, TONS[k], 3, 1, enfonce=True), "b_" + k + "_p")
    a = plaque(24, 24, TONS["bulle"], 5, 2); save(a, "p_bulle")
    o = np.zeros((14, 10, 4))                                                      # queue de la bulle
    for i in range(10): o[i, 9 - min(9, i):, :] = (*hx("dfe2f2"), 255); o[i, max(0, 9 - i), :3] = hx(ENCRE)
    o[9, :, :3] = hx("a9b0d0"); o[10] = (*hx(ENCRE), 255); save(o, "queue")
    # creux : fond de barre et de pastille
    save(plaque(16, 16, (ENCRE, "0a0810", "17131f", "1c1726", "3a324c"), 3, 1), "creux")
    save(plaque(20, 20, ("9a5a0e", "0d0a14", "1b1626", "241d33", "2e2642"), 3, 1), "case")
    for i, (a, b, c) in enumerate(RARETE):
        o = plaque(26, 26, (ENCRE, a, a, a, a), 4); yy, xx = np.mgrid[0:26, 0:26]; m = np.maximum(abs(xx - 12.5), abs(yy - 12.5))
        d = (xx + yy) % 2 == 0; o[(m < 9) & (yy > 12)] = (*[int(x * .72) for x in hx(a)], 255)
        ring = (m > 10) & (m < 12); o[ring & (o[..., 3] > 0), :3] = hx(b); o[ring & (yy < 3), :3] = hx(c); o[ring & (yy > 22), :3] = [int(x * .7) for x in hx(b)]
        for y, x in ((3, 3), (3, 22), (22, 3), (22, 22)): o[y, x, :3] = hx(c if y < 9 else b)
        o[plaque(26, 26, TONS["nuit"], 4)[..., 3] == 0] = 0; e = plaque(26, 26, (ENCRE,) * 5, 4)[..., 3] > 0; b2 = e & ~nd.binary_erosion(e); o[b2, :3] = hx(ENCRE); save(o, f"cadre_{i}")


def ruban(nom, c, T=22):
    """Bande cousue, deux pans repliés. c : contour, sombre, pan, corps, clair, fil."""
    W, H, Q = 72, T + 6, 26; o = np.zeros((H, W, 4)); v = [hx(k) for k in c]
    def boite(x0, y0, x1, y1, col): o[y0:y1, x0:x1] = (*v[0], 255); o[y0 + 1:y1 - 1, x0 + 1:x1 - 1, :3] = col
    for g in (0, 1):
        s = (lambda a: a) if g == 0 else (lambda a: a[:, ::-1])
        q = np.zeros((H, Q, 4)); q[6:T + 5, 0:20] = (*v[0], 255); q[7:T + 4, 1:20, :3] = v[2]; q[7:9, 1:20, :3] = v[3]
        n = T - 1; c0 = (n - 1) / 2                                                 # échancrure
        for i in range(n): k = int(7 - abs(i - c0) * 7 / c0); q[6 + i, :k] = 0; q[6 + i, k, :3] = v[0]
        for i in range(5): q[T + i, 12:20] = 0; q[T + i, 12 + i:20] = (*v[1], 255); q[T + i, 12 + i, :3] = v[0]
        q[T - 1, 12:20, :3] = v[0]
        o[:, :Q] = np.where(s(q)[..., 3:] > 0, s(q), o[:, :Q]) if g == 0 else o[:, :Q]
        if g: o[:, W - Q:] = np.where(q[:, ::-1][..., 3:] > 0, q[:, ::-1], o[:, W - Q:])
    boite(12, 0, W - 12, T, v[3]); o[1, 13:W - 13, :3] = v[4]; o[T - 3:T - 1, 13:W - 13, :3] = v[2]
    for x in range(14, W - 14):
        if x % 4 < 2: o[3, x, :3] = v[5]; o[T - 5, x, :3] = v[5]
    save(o, nom)


def anneaux():
    n = 54; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; R = np.hypot(xx, yy); A = (np.degrees(np.arctan2(xx, -yy))) % 360; fr = []
    for i in range(33):                                                            # expérience, 32 crans
        o = np.zeros((n, n, 4)); o[R < 27] = (*hx(ENCRE), 255); t = (R < 26) & (R >= 22); o[t, :3] = hx("1f2c5c"); o[t & (R < 23), :3] = hx("141c40")
        f = t & (A < i * 360 / 32); o[f, :3] = hx("f5b92c"); o[f & (R >= 25), :3] = hx("fff4bc"); o[f & (R < 23), :3] = hx("9a5a0e")
        h = t & (A < i * 360 / 32) & (A > i * 360 / 32 - 9); o[h, :3] = 255; o[(R < 22) & (R >= 21), :3] = hx("5a4f74"); o[(R < 21), :3] = hx("211b2d"); fr.append(o)
    save(np.concatenate(fr, 1), "anneau")
    m = (R < 21); save(np.dstack([np.full((n, n, 3), 255), m * 255])[5:49, 5:49], "rond")
    n = 50; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; R = np.hypot(xx, yy); A = np.degrees(np.arctan2(xx, -yy)) % 360; fr = []
    for i in range(9):
        on = i < 8; o = np.zeros((n, n, 4)); o[R < 25] = (*hx("2a1405" if on else ENCRE), 255); t = (R < 24) & (R >= 20)
        o[t, :3] = hx("d48418" if on else "48444f"); o[t & (R >= 23), :3] = hx("ffde5e" if on else "726c80")
        if on:
            for k in (0, 180): d = (A - i * 45 / 2 * 1 - k) % 360; o[t & (d < 60), :3] = hx("fff4bc"); o[t & (d < 24), :3] = 255
        o[(R < 20) & (R >= 19), :3] = hx("2a1405" if on else ENCRE); b = R < 19; o[b, :3] = hx("5c1f2c" if on else "2a2731"); o[b & (yy < -2), :3] = hx("7a2a30" if on else "33303c"); fr.append(o)
    save(np.concatenate(fr, 1), "auto")
    n = 38; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; A = np.degrees(np.arctan2(xx, -yy)) % 360; fr = []
    for i in range(25): o = np.zeros((n, n, 4)); m = A < i * 15; o[m] = (*hx(ENCRE), 190); d = m & (A > i * 15 - 7) & (i > 0); o[d] = (*hx("5a4f74"), 220); fr.append(o)
    save(np.concatenate(fr, 1), "voile")
    n = 64; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; R = np.hypot(xx, yy); A = np.arctan2(yy, xx); fr = []
    for i in range(7):                                                            # onde sous le doigt
        r = (7, 14, 19, 23, 26, 28, 29)[i]; e = (6, 5, 4, 3, 2, 1, 1)[i]; o = np.zeros((n, n, 4)); m = (R < r) & (R >= r - e)
        if i > 3: m &= (np.sin(A * (10 + i)) > (-.4, .1, .6)[i - 4])
        o[m] = (*hx("a6d4ff"), 255); o[m & (R < r - e / 2), :3] = 255
        if i < 3: m = (abs(xx) < 1) & (abs(yy) < 4 + i * 5) | (abs(yy) < 1) & (abs(xx) < 4 + i * 5); o[m & (R > i * 5)] = 255
        fr.append(o)
    save(np.concatenate(fr, 1), "onde")
    n = 11; yy, xx = np.mgrid[0:n, 0:n] - 5; R = np.hypot(xx, yy); o = np.zeros((n, n, 4)); o[R < 5.4] = (*hx(ENCRE), 255); o[R < 4.4, :3] = hx("e8301e"); o[(R < 4.4) & (yy > 1), :3] = hx("a81a1c"); o[3, 3:5, :3] = 255; save(o, "point")


def divers():
    o = np.zeros((9, 65, 4)); o[4, :, :] = (*hx("f5b92c"), 255); o[5, :] = (*hx("9a5a0e"), 255); o[3, :] = (*hx("ffe88a"), 255)
    for y in range(9):
        k = 4 - abs(y - 4); o[y, 32 - k:33 + k] = (*hx("ffde5e" if y < 5 else "d48e18"), 255); o[y, [32 - k, 32 + k], :3] = hx("2a1405")
    save(o, "filet")
    o = np.zeros((40, 16, 4)); o[..., 3] = 255; o[:] = (*hx("1a1524"), 255); o[0, :, :3] = hx(ENCRE); o[1, :, :3] = hx("ffde5e"); o[2, :, :3] = hx("9a5a0e"); o[3:5, :, :3] = hx("5a4f74"); o[5:18, :, :3] = hx("2a2338"); o[18:34, :, :3] = hx("211b2d"); save(o, "nav")
    # sceau d'or dentelé, coche au centre
    n = 34; yy, xx = np.mgrid[0:n, 0:n] - (n - 1) / 2; R = np.hypot(xx, yy); A = np.arctan2(yy, xx); r = 15.2 + 1.3 * np.sign(np.sin(A * 12)); o = np.zeros((n, n, 4)); o[R < r + 1] = (*hx("2a1405"), 255); l = -(xx * .6 + yy * .8) / 15
    o[R < r - .3, :3] = hx("f5b92c"); o[(R < r - .3) & (l > .35), :3] = hx("ffe88a"); o[(R < r - .3) & (l < -.4), :3] = hx("c97e14"); o[(R < 12) & (R >= 11), :3] = hx("9a5a0e"); o[R < 11, :3] = hx("ffc83c"); o[(R < 11) & (l > .15), :3] = hx("ffe88a")
    for i in range(5): o[16 + i:20 + i, 10 + i, :3] = hx("7a1820")
    for i in range(9): o[20 - i:24 - i, 15 + i, :3] = hx("7a1820")
    save(o, "sceau")


def pix(im, s, n=16, trait=True, sat=1.12):
    """Réduit un dessin à s pixels : moyenne, palette courte, bord franc, contour sombre."""
    k = s - 2 if trait else s; a = np.asarray(im.convert("RGBA")).astype(float); al = a[..., 3:] / 255
    r = lambda b: np.asarray(Image.fromarray(b.clip(0, 255).astype(np.uint8)).resize((k, k), Image.BOX)).astype(float)
    A = r(a[..., 3]); rgb = r(a[..., :3] * al) * 255 / np.maximum(A, 1)[..., None]; m = A > 118
    g = rgb.mean(-1, keepdims=True); rgb = ((g + (rgb - g) * sat - 128) * 1.08 + 128).clip(0, 255); rgb[~m] = rgb[m].mean(0)
    q = np.asarray(Image.fromarray(rgb.astype(np.uint8)).quantize(n, Image.MEDIANCUT, kmeans=4, dither=0).convert("RGB"))
    o = np.zeros((s, s, 4)); d = (s - k) // 2; o[d:d + k, d:d + k, :3] = q; M = np.zeros((s, s), bool); M[d:d + k, d:d + k] = m; o[..., 3] = M * 255
    if trait: B = nd.binary_dilation(M) & ~M; o[B] = (*hx(ENCRE), 255)
    return o


def dorer(a):
    """Repeint un dessin beige sur la gamme d'or de l'interface."""
    G = np.array([hx(c) for c in ("2a1405", "5c3008", "9a5a0e", "d48e18", "f5b92c", "ffde5e", "fff4bc")]); v = a[..., :3].mean(-1); m = a[..., 3] > 0; b = (v > 26) & m
    i = np.clip(np.interp(v, [30, 70, 120, 165, 195, 225, 245], range(7)).round().astype(int), 0, 6); a[b, :3] = G[i][b]; return a


def icones():
    F = lambda n: Image.open(f"{SRC}{n}.png")
    def rogne(im, marge=2): b = im.getbbox(); c = ((b[0] + b[2]) / 2, (b[1] + b[3]) / 2); r = max(b[2] - b[0], b[3] - b[1]) / 2 + marge; return im.crop([int(v) for v in (c[0] - r, c[1] - r, c[0] + r, c[1] + r)])
    for f in glob.glob(SRC + "ic_*.png"): n = os.path.basename(f)[:-4]; save(dorer(pix(rogne(F(n)), 32, 10)), n)
    for f in glob.glob(SRC + "obj_*.png"): n = os.path.basename(f)[:-4]; save(pix(F(n), 40, 16), n)
    for f in glob.glob(SRC + "spell_*.png"): n = os.path.basename(f)[:-4]; save(pix(F(n).resize((152, 152), Image.LANCZOS), 38, 20, False), n)
    for f in glob.glob(SRC + "pt_*.png"): n = os.path.basename(f)[:-4]; a = pix(rogne(F(n)), 32 if n == "pt_crane" else 22, 8); save(a if n == "pt_crane" else dorer(a), n)
    for n in ("b_atk", "b_or", "b_xp"): save(pix(F(n), 24, 12), n)
    for n in ("or", "jade", "tome", "essence"): save(pix(rogne(F(n)), 20, 12), n); save(pix(rogne(F(n)), 14, 9), n + "_p"); save(pix(rogne(F(n)), 40, 18), n + "_g")
    for n, s in (("cadenas", 24), ("fermer", 24), ("fleche", 30), ("horloge", 18)): save(pix(rogne(F(n)), s, 10), n)


# ---------- icônes chibi, tirées des dessins de art/generes ----------
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import chibi as C
ROGNE = {"pendentif_0": 27, "pendentif_1": 43, "pendentif_2": 24, "pendentif_4": 14, "menu_percee": 12}    # cordons coupés


def trapu(a, k, retourne):
    """Raccourcit une arme dessinée en diagonale : même largeur, longueur multipliée par k."""
    if retourne: a = a[::-1, ::-1]
    g = C.agrandi(C.agrandi(a)); n = a.shape[0]; y, x = np.mgrid[0:n, 0:n] + .5; ys, xs = np.nonzero(a[..., 3]); cx, cy = (xs.min() + xs.max() + 1) / 2, (ys.min() + ys.max() + 1) / 2
    t, s = ((x - cx) - (y - cy)) / 2 / k, ((x - cx) + (y - cy)) / 2; u, v = ((cx + t + s) * 4).astype(int), ((cy - t + s) * 4).astype(int)
    ok = (u >= 0) & (u < 4 * n) & (v >= 0) & (v < 4 * n); o = np.zeros_like(a); o[ok] = g[v[ok], u[ok]]; return o


def icone(a, s, trait=True, vif=1.15):
    """Dessin réduit en gros pixels (un pixel dessiné = 2 x 2) pour tenir dans s pixels, avec un contour extérieur."""
    s //= 2;     ys, xs = np.nonzero(a[..., 3]); a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; e = (s - 2) / max(a.shape[:2]); q = C.reduit(a, C.Carte(a.shape[1], [(0, e)]), C.Carte(a.shape[0], [(0, e)]))
    c = q[..., :3].astype(float); g = c.mean(-1, keepdims=True); q[..., :3] = ((g + (c - g) * vif) * 1.06).clip(0, 255); o = np.zeros((s, s, 4)); h, w = min(q.shape[0], s - 2), min(q.shape[1], s - 2); y, x = (s - h) // 2, (s - w) // 2
    o[y:y + h, x:x + w] = q[:h, :w]
    if trait: m = o[..., 3] > 0; o[nd.binary_dilation(m) & ~m] = (*hx(ENCRE), 255)
    return o.repeat(2, 0).repeat(2, 1)


def gamme(a, tons, zone=None):
    """Repeint selon la clarté, du plus sombre au plus clair."""
    o = a.copy(); G = np.array([hx(c) for c in tons]); v = a[..., :3].max(-1).astype(float); m = (a[..., 3] > 0) if zone is None else zone; lo, hi = np.percentile(v[m], (4, 98)); i = np.clip((v - lo) / (hi - lo) * len(G) * .82, 0, len(G) - 1).astype(int); o[m, :3] = G[i][m]; return o


OR = ("5c3008", "9a5a0e", "d48e18", "f5b92c", "ffde5e", "fff4bc"); JADE = ("0c3b34", "11695a", "1c9c7c", "3fd0a0", "8af0c4", "e2fff0")
def generes():
    D = lambda n: C.lit(C.GEN + n + ".png")
    def obj(n):
        a = D(n)
        if n in ROGNE: a[:ROGNE[n]] = 0
        if n == "pendentif_3": l, _ = nd.label(a[..., 3] > 0, np.ones((3, 3))); a[l != np.bincount(l[l > 0]).argmax()] = 0      # sans étincelles
        return a
    for i in range(6):
        for k in ("arme", "pendentif"):
            a = obj(f"{k}_{i}")
            if k == "arme" and i != 4: a = trapu(a, .62, i in (0, 3, 5))
            save(icone(a, 40), f"obj_{k}_{i}")
    # habits : deux coupes dessinées, déclinées par la couleur
    veste, robe = D("habit_1"), D("habit_3"); tissu = lambda a, h0, h1: (lambda c: (a[..., 3] > 0) & (c[..., 1] > h0) if h1 is None else (a[..., 3] > 0) & (c[..., 0] > h0) & (c[..., 0] < h1) & (c[..., 1] > 40))(np.asarray(Image.fromarray(a[..., :3]).convert("HSV")).astype(int))
    tv, tr = tissu(veste, 70, 140), tissu(robe, 170, 225); galon = lambda a, t: (a[..., 3] > 0) & ~t & (a[..., :3].max(-1) > 90)
    save(icone(D("habit_0"), 40), "obj_habit_0"); save(icone(gamme(veste, ("0c2c1c", "18502c", "2a7a3e", "48a858"), tv), 40), "obj_habit_1")
    save(icone(gamme(gamme(veste, ("0a2458", "14469a", "2a74d8", "62aaf8"), tv), ("8aa0c0", "d8e8ff", "ffffff"), galon(veste, tv)), 40), "obj_habit_2")
    save(icone(gamme(robe, ("2c1450", "4e2688", "7a42c4", "a878ec"), tr), 40), "obj_habit_3")
    save(icone(gamme(gamme(robe, ("7a4406", "b8740e", "eaa422", "ffd45a"), tr), ("c8b088", "fff0cc", "ffffff"), galon(robe, tr)), 40), "obj_habit_4")
    save(icone(gamme(gamme(robe, ("4a0610", "860e18", "cc2220", "f4583c"), tr), ("b8740e", "f5b92c", "ffe88a"), galon(robe, tr)), 40), "obj_habit_5"); save(icone(gamme(gamme(robe, ("4a0610", "860e18", "cc2220", "f4583c"), tr), ("b8740e", "f5b92c", "ffe88a"), galon(robe, tr)), 32), "ic_tenues")
    n = 19; yy, xx = (np.mgrid[0:n, 0:n] - (n - 1) / 2) * 2; B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + .03
    for k, c in (("feu", "ff6a1c"), ("foudre", "ffd23a"), ("lune", "ff9c2c"), ("eau", "2c9cff"), ("lames", "4a7cff"), ("ombre", "b83cff")):
        v = np.clip(1.15 - np.hypot(xx, yy) / 21, 0, 1) * 3; e = np.floor(v + np.tile(B4, (10, 10))[:n, :n]); f = np.array([hx(ENCRE)] * 1, float) * .6; o = np.zeros((n, n, 4)); o[..., 3] = 255; o[..., :3] = f + (np.array(hx(c)) * .62 - f) * (e / 3)[..., None] ** 1.2
        q = icone(D("sort_" + k), 34); m = q[..., 3] > 0; o = o.repeat(2, 0).repeat(2, 1); z = o[2:36, 2:36]; z[m] = q[m]; save(o, "spell_" + k)
    for n in ("entrainement", "techniques", "equipement", "percee", "royaume", "quetes", "invocation"): a = obj("menu_" + n); a = a if n != "percee" else np.where(np.mgrid[0:128, 0:128][0][..., None] > 101, 0, a).astype(np.uint8); save(icone(a, 32), "ic_" + n)
    t = D("hero_tete"); save(icone(np.where(np.mgrid[0:128, 0:128][0][..., None] > 60, 0, t).astype(np.uint8), 32), "ic_heros")
    piece = gamme(D("or"), OR); j = D("jade"); c = j[..., :3].astype(int); j = gamme(j, JADE, (j[..., 3] > 0) & ~((c[..., 0] > 1.8 * c[..., 1]) & (c[..., 0] > 90)))
    for n, a in (("or", piece), ("jade", j)):
        for s, x in ((20, ""), (14, "_p"), (40, "_g")): save(icone(a, s), n + x)
    # trop petits pour une réduction : posés pixel par pixel
    T = {".": None, "k": ENCRE, "h": "ffdcbc", "m": "f2ae8c", "d": "c46a54", "o": "f5b92c", "l": "fff0a0", "b": "b8740e"}
    def grille(n, t, c): l = t.split("|"); o = np.zeros((c, c, 4)); y, x = (c - len(l)) // 2, (c - len(l[0])) // 2; o[y:y + len(l), x:x + len(l[0])] = [[(*hx(T[q]), 255) if T[q] else (0, 0, 0, 0) for q in r] for r in l]; save(o.repeat(2, 0).repeat(2, 1), n)
    grille("ic_entrainement", ".kkkkkkkkkkkk.|khhkhhkhhkhhk.|kmhkmhkmhkmhkk|kmmkmmkmmkmmkk|kmmkmmkmmkmmkk|kddkddkddkddkk|kkkkkkkkkkmmmk|khhhhhhhhkmmdk|kmmmmmmmmmmmdk|kkkkkkkkmmmddk|.kmmmmmmmmddk.|.kdmmmmmmddk..|..kmmmmmddk...|..kkkkkkkkk...", 16)
    grille("or", "...kkkk...|.kkllookk.|.kloooobk.|klookkoobk|klokookobk|klokookobk|kookkoobbk|.kooooobk.|.kkobbbkk.|...kkkk...", 10); grille("or_p", "..kkk..|.kllok.|klokook|klk.kok|kookobk|.kobbk.|..kkk..", 7)


if __name__ == "__main__":
    for f in glob.glob(OUT + "*.png"):
        if "portrait_" not in f and "ami_" not in f: os.remove(f)
    plaques(); anneaux(); divers(); icones(); generes()
    ruban("ruban_rouge", ("2a080c", "4a0c16", "8c1c22", "d8402c", "ff9a74", "ffde5e"), 34); ruban("ruban_or", ("2a1405", "5c3008", "b0681a", "f0a828", "ffe88a", "fff4bc")); ruban("ruban_nuit", ("0d0a14", "1a1428", "2f2648", "463b66", "9a8cc4", "f5b92c"))
    for f in glob.glob(OUT + "portrait_*.png"):
        im = Image.open(f)
        if im.width == 168: im.resize((42, 42), 0).save(f)
    print(len(glob.glob(OUT + "*.png")), "images")
