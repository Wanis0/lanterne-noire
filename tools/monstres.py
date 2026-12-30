"""Anime les monstres de art/source/ et écrit leurs planches walk et attack (assets/sprites/).

Une image *_walk.png contient déjà la marche. Les autres sont une seule pose, déformée ici au pixel près :
jambes en calques séparés, respiration, balancement de queue ou de cape, bond ou lévitation.
"""
import colorsys, sys
import numpy as np
from PIL import Image

PAD = 26
SPR = "assets/sprites/"


def load(f):
    return np.array(Image.open(f).convert("RGBA"))


def pad(a, x=PAD, t=PAD, b=6):
    return np.pad(a, ((t, b), (x, x), (0, 0)))


def warp(a, dx, dy):
    """Déplace chaque pixel de dx, dy (fonctions de x, y) sans en mélanger deux."""
    h, w = a.shape[:2]
    y, x = np.mgrid[0:h, 0:w].astype(float)
    sx = np.rint(x - np.rint(dx(x, y))).astype(int)
    sy = np.rint(y - np.rint(dy(x, y))).astype(int)
    ok = (sx >= 0) & (sx < w) & (sy >= 0) & (sy < h)
    o = np.zeros_like(a)
    o[ok] = a[sy[ok], sx[ok]]
    return o


def over(*layers):
    o = layers[0].copy()
    for l in layers[1:]:
        m = l[..., 3] > 0
        o[m] = l[m]
    return o


def cut(a, mask):
    o = a.copy(); o[~mask] = 0
    return o


def mend(o, base):
    """Bouche les fentes de 1 à 3 pixels ouvertes entre deux calques."""
    for _ in range(3):
        m = o[..., 3] > 0
        near = lambda ax, s: np.any([np.roll(m, s * i, ax) for i in (1, 2, 3)], 0)
        gap = ~m & (base[..., 3] > 0) & ((near(0, 1) & near(0, -1)) | (near(1, 1) & near(1, -1)))
        for ax, s in ((0, 1), (1, -1), (1, 1), (0, -1)):
            q = gap & (o[..., 3] == 0) & np.roll(m, s, ax)
            o[q] = np.roll(o, s, ax)[q]
    return o


Z = lambda x, y: 0 * x
ramp = lambda v, a, b: np.clip((v - a) / (b - a), 0, 1)

# hanche : hauteur où pivotent les jambes ; A, B : zones des jambes arrière et avant ; sol : bas des pieds
# mou : partie souple (cape, queue), déplacement en fonction de la phase
BIPEDS = {
    "goule": dict(hanche=58, sol=94, A=lambda x, y: (x < 41) & ((y >= 66) | ((x >= 26) & (y >= 57))), B=lambda x, y: ((x >= 51) & (y >= 57) | (x >= 45) & (y >= 80)) & ~((x >= 63) & (y < 66)), pas=6, bob=2,
                  mou=lambda x, y, p: 0 * x),
    "terracotta": dict(hanche=90, sol=114, A=lambda x, y: (x >= 20) & (x < 51) & (y >= 93), B=lambda x, y: (x >= 51) & (y >= 93), pas=6, bob=2, mou=lambda x, y, p: 0 * x),
    "yaksha": dict(hanche=90, sol=121, A=lambda x, y: (x >= 20) & (x < 47) & (y >= 94), B=lambda x, y: ((x >= 60) & (y >= 90) | (x >= 47) & (y >= 104)) & (x < 84), pas=5, bob=3, mou=lambda x, y, p: 0 * x),
    "taureau": dict(hanche=176, sol=220, A=lambda x, y: (x >= 60) & (x < 93) & (y >= 188), B=lambda x, y: 0 * x > 0, pas=7, bob=3,
                    mou=lambda x, y, p: 5 * ramp(62 - x, 0, 50) * ramp(y, 60, 200) * np.sin(p - y * 0.03)),
}


def biped(k, p):
    """Une image de marche à la phase p."""
    a, c = SRC[k], BIPEDS[k]
    h, w = a.shape[:2]
    y, x = np.mgrid[0:h, 0:w]
    x0, y0 = x - PAD, y - PAD
    A, B = c["A"](x0, y0), c["B"](x0, y0)
    body = cut(a, ~(A | B))
    bob = -round(c["bob"] * abs(np.sin(p)))
    legs = []
    for m, q in ((A, p), (B, p + np.pi)):
        s, up = np.sin(q), max(0.0, np.cos(q))
        legs.append(warp(cut(a, m), lambda x, y: c["pas"] * s * ramp(y - PAD, c["hanche"], c["sol"]), lambda x, y: bob * (1 - ramp(y - PAD, c["hanche"], c["sol"])) - round(up * c["pas"] * 0.75) * ramp(y - PAD, c["hanche"] - 2, c["sol"] - 8)))
    return mend(over(*legs, warp(body, lambda x, y: c["mou"](x - PAD, y - PAD, p), lambda x, y: 0 * x + bob)), a)


def hop(a, p, haut, feet):
    """Bond : tassement, envol, chute."""
    t = (p / (2 * np.pi)) % 1
    air = np.sin(np.pi * (t - 0.25) / 0.6) if 0.25 < t < 0.85 else 0.0
    sq = 0.07 if t < 0.2 or t > 0.88 else (-0.03 if air > 0 else 0.0)
    return warp(a, Z, lambda x, y: (feet - y) * sq - air * haut)


def flot(a, p, top, feet):
    """Lévitation : la robe ondule de plus en plus vers le bas."""
    return warp(a, lambda x, y: 4.5 * ramp(y, top, feet) ** 1.5 * np.sin(p - (y - top) * 0.07) + 2.5 * ramp(PAD + 34 - x, 0, 24) * ramp(top + 10 - y, 0, 40) * np.sin(p),
                lambda x, y: 0 * x - 3 - 2.5 * np.sin(p))


def dragon(a, p):
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]
    x0, y0 = x - PAD, y - PAD
    legs = [((x0 >= 76) & (x0 < 128) & (y0 >= 166), 0.0), ((x0 >= 174) & (y0 >= 160), np.pi), ((x0 >= 46) & (x0 < 76) & (y0 >= 164), np.pi), ((x0 >= 134) & (x0 < 174) & (y0 >= 164), 0.0)]
    m = np.zeros(x.shape, bool); L = []
    for z, q in legs:
        m |= z; s, up = np.sin(p + q), max(0.0, np.cos(p + q))
        L.append(warp(cut(a, z), lambda x, y: 6 * s * ramp(y - PAD, 150, 198), lambda x, y: 0 * x - round(4 * up)))
    b = warp(cut(a, ~m), lambda x, y: 7 * ramp(95 - (y - PAD), 0, 80) * ramp(75 - (x - PAD), 0, 30) * np.sin(p) + 5 * ramp(110 - (y - PAD), 0, 90) * ramp(x - PAD, 90, 120) * np.sin(p + 0.8),
             lambda x, y: 3 * ramp(110 - (y - PAD), 0, 80) * np.sin(p + 2) - 1)
    return mend(over(L[0], L[1], b, L[2], L[3]), a)


def strike(a, feet, kind, s=1.0):
    """Cinq images : deux d'élan, le choc, deux de retour."""
    h, w = a.shape[:2]; o = []
    H = feet - PAD
    if kind == "bete":      # se cabre puis plonge
        for tx, up in ((-5, 5), (-9, 11), (17, -5), (13, -3), (3, 0)):
            o.append(warp(a, lambda x, y: tx * s, lambda x, y: -up * s * ramp(x, PAD + 30, w - PAD) * ramp(feet - y, 0, 14)))
    elif kind == "saut":
        for tx, ty, sh, sq in ((-2, 0, -3, 0.10), (2, -10, -4, -0.04), (15, -3, 9, 0), (13, 0, 6, 0.08), (4, 0, 1, 0)):
            o.append(warp(a, lambda x, y: tx + sh * ramp(feet - y, 0, H), lambda x, y: ty + (feet - y) * sq))
    else:                   # le buste part en arrière, puis tout le poids tombe devant
        for tx, sh, sq in ((-2, -7, 0), (-3, -12, -0.03), (9, 15, 0.09), (9, 11, 0.06), (3, 3, 0)):
            o.append(warp(a, lambda x, y: tx * s + sh * s * ramp(feet - y, 0, H) ** 1.3, lambda x, y: (feet - y) * sq))
    return o


def recolor(a, f):
    """f(teinte, saturation, valeur) -> nouvelles valeurs, appliqué à chaque couleur de la palette."""
    o = a.copy(); m = a[..., 3] > 0
    cols, inv = np.unique(a[m][:, :3], axis=0, return_inverse=True)
    new = np.array([[round(255 * min(1, max(0, c))) for c in colorsys.hsv_to_rgb(*f(*colorsys.rgb_to_hsv(*(q / 255.0))))] for q in cols], np.uint8)
    t = o[m]; t[:, :3] = new[inv.reshape(-1)]; o[m] = t
    return o


def spectre(h, s, v):           # loup : pelage de brume verte
    return (0.47, 0.30 + 0.35 * (1 - v), v * 0.95 + 0.10) if not (h < 0.17 and s > 0.6) else (0.45, 0.8, 1.0)
def braise(h, s, v):            # buffle : cuir de charbon, reliefs incandescents
    if s < 0.35 and v > 0.45: return (0.09, 0.45, v)
    if v > 0.30: return (0.02 + 0.10 * v, 0.95, min(1, v * 1.9))
    return (0.98, 0.35, v * 0.8)
def braise_y(h, s, v):          # yaksha : peau rouge, le reste inchangé
    return ((0.01, min(1, s * 1.7), min(1, v * 1.25)) if 0.6 < h < 0.8 else (h, s, v))
def ivoire(h, s, v):            # taureau : os et jade
    if (h > 0.9 or h < 0.03) and s > 0.5: return (0.45, 0.65, v * 0.95)
    if 0.5 < h < 0.75: return (0.10, 0.16, min(1, v * 1.7 + 0.12))
    return (h, s, v)
def jade(h, s, v):              # dragon : écailles vertes, crinière turquoise
    if (h > 0.85 or h < 0.02) and s > 0.45: return (0.43, 0.75, min(1, v * 1.15))
    if h < 0.105 and s > 0.6: return (0.48, 0.55, v)
    return (h, s, v)


SRC = {}
VARIANTS = {"loup": ("loup_spectre", spectre), "buffle": ("buffle_braise", braise), "yaksha": ("yaksha_braise", braise_y), "taureau": ("taureau_os", ivoire), "dragon": ("dragon_jade", jade)}


def save(k, a, frames):
    Image.fromarray(np.concatenate(frames, 1)).save(f"{SPR}{k}_{a}.png")


def build(k):
    if k in ("loup", "leopard", "renarde", "buffle", "singe"):
        n = 7; s = load(f"art/source/{k}_walk.png"); w = s.shape[1] // n
        walk = [pad(s[:, i * w:i * w + w]) for i in range(n)]
        base = walk[0]; kind = "arme" if k == "singe" else "bete"
    else:
        a = load(f"art/source/{k}.png")
        if k == "dragon":       # ombre peinte sous le dragon
            g = a[..., :3].astype(int)
            a[(np.ptp(g, axis=2) < 9) & (abs(g.sum(2) - 210) < 45) & (np.mgrid[0:a.shape[0], 0:a.shape[1]][0] > 175)] = 0
        base = SRC[k] = pad(a)
        kind = {"crapaud": "saut", "jiangshi": "saut", "dragon": "bete"}.get(k, "arme")
    feet = np.nonzero(base[..., 3].any(1))[0].max()
    P = [2 * np.pi * i / 8 for i in range(8)]
    if k in BIPEDS: walk = [biped(k, p) for p in P]
    elif k == "jiangshi": walk = [hop(base, p, 13, feet) for p in P]
    elif k == "crapaud": walk = [hop(base, p, 11, feet) for p in P]
    elif k == "mariee": walk = [flot(base, p, PAD + 40, feet) for p in P]
    elif k == "dragon": walk = [dragon(base, p) for p in P]
    att = strike(base, feet, kind, 1.6 if k in ("taureau", "dragon") else 1.0)
    save(k, "walk", walk); save(k, "attack", att)
    if k in VARIANTS:
        n, f = VARIANTS[k]
        save(n, "walk", [recolor(i, f) for i in walk]); save(n, "attack", [recolor(i, f) for i in att])
    xs = np.nonzero(base[max(0, feet - 5):feet + 1, :, 3].any(0))[0]
    print(k, "taille", base.shape[1], base.shape[0], "pieds", (xs.min() + xs.max()) // 2, feet, "haut", feet - np.nonzero(base[..., 3].any(1))[0].min(), "images", len(walk))


for k in sys.argv[1:] or ["loup", "buffle", "singe", "leopard", "renarde", "crapaud", "goule", "jiangshi", "mariee", "terracotta", "yaksha", "taureau", "dragon"]:
    build(k)
