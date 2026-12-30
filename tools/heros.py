"""Monte les trois héros à partir de art/source/hero_*.png : recadrage, réparation des lames, armes, tenues."""
import math
import numpy as np
from PIL import Image, ImageDraw

W, H, OY = 208, 160, 146                   # cadre de travail et hauteur du sol
TOP, RIGHT = 24, 16                        # marge ajoutée pour les armes longues : le jeu lit 224x184, pieds en (84, 170)
SRC = {"idle": (112, 24 + 4, 38), "run": (128, 20, 26), "attack": (128, 30, 22)}


def frames(k):
    w, x, y = SRC[k]
    s = Image.open(f"art/source/hero_{k}.png").convert("RGBA"); o = []
    for i in range(s.width // w):
        c = Image.new("RGBA", (W, H)); c.paste(s.crop((i * w, 0, i * w + w, s.height)), (x, y)); o.append(np.array(c))
    return o


def shear(a, k):
    """Penche le corps vers l'avant : chaque ligne glisse d'un nombre entier de pixels."""
    o = np.zeros_like(a)
    for y in range(len(a)): o[y] = np.roll(a[y], round(max(0, OY + TOP - y) * k), 0)
    return o


def skin(a):
    r, g, b = (a[..., i].astype(int) for i in range(3))
    return (a[..., 3] > 0) & (r > 190) & (g > 120) & (b > 90) & (r - b > 35) & (r - b < 120)


def line(d, p, q, w, c):
    d.line([p, q], fill=c, width=w)


def grow(a):
    return np.pad(a, ((TOP, 0), (0, RIGHT), (0, 0)))


def sheath(a, hand, ang, fill):
    """Efface l'épée peinte le long de sa ligne : tissu devant le corps, vide ailleurs."""
    o = a.copy(); c = a[..., :3].astype(int); y, x = np.mgrid[0:H, 0:W]
    ux, uy = math.cos(math.radians(ang)), math.sin(math.radians(ang))
    t, s = (x - hand[0]) * ux + (y - hand[1]) * uy, -(x - hand[0]) * uy + (y - hand[1]) * ux
    z = (a[..., 3] > 0) & (np.ptp(c, 2) < 30) & (c.max(2) > 84) & (abs(s) < 7) & (((t > 3) & (t < 66)) | ((t < -4) & (t > -16)))
    for py, px in zip(*np.nonzero(z)):
        q = [(round(py + k * ux), round(px - k * uy)) for k in (9, -9)]
        o[py, px] = (*fill, 255) if all(0 <= u < H and 0 <= v < W and a[u, v, 3] for u, v in q) else (0, 0, 0, 0)
    return o


def weapon(a, hand, ang, kind):
    """Dessine l'arme kind passant par la main, angle en degrés (0 = droite, positif vers le bas)."""
    a = grow(a); hand = (hand[0], hand[1] + TOP)
    im = Image.new("RGBA", (W + RIGHT, H + TOP)); d = ImageDraw.Draw(im)
    u = (math.cos(math.radians(ang)), math.sin(math.radians(ang))); n = (-u[1], u[0])
    P = lambda t, s=0: (round(hand[0] + u[0] * t + n[0] * s), round(hand[1] + u[1] * t + n[1] * s))
    K = (12, 10, 14, 255)
    if kind == "jian":
        line(d, P(-10), P(4), 5, K); line(d, P(-9), P(3), 3, (58, 54, 60, 255))
        d.polygon([P(5, -3), P(46, -3), P(53, 0), P(46, 3), P(5, 3)], fill=K)
        d.polygon([P(6, -2), P(45, -2), P(50, 0), P(45, 2), P(6, 2)], fill=(222, 230, 232, 255)); line(d, P(6, 1), P(46, 1), 1, (142, 152, 158, 255))
        line(d, P(5, -4), P(5, 4), 3, (120, 126, 130, 255))
    elif kind == "baton":
        a0, b0 = -44, 60
        line(d, P(a0), P(b0), 6, K); line(d, P(a0 + 1), P(b0 - 1), 4, (120, 66, 30, 255)); line(d, P(a0 + 1, -1), P(b0 - 1, -1), 1, (206, 134, 66, 255))
        for t in (a0 + 1, a0 + 9, b0 - 10, b0 - 2): line(d, P(t, 0), P(t + 2, 0), 4, (226, 160, 46, 255)); line(d, P(t, -1), P(t + 2, -1), 1, (255, 232, 140, 255))
    else:
        a0, b0 = -44, 48
        line(d, P(a0), P(b0), 6, K); line(d, P(a0 + 1), P(b0), 4, (92, 30, 30, 255)); line(d, P(a0 + 1, -1), P(b0, -1), 1, (164, 62, 48, 255))
        d.polygon([P(b0 - 2, -5), P(b0 + 8, -13), P(b0 + 22, -14), P(b0 + 39, -4), P(b0 + 25, 4), P(b0 + 13, 5), P(b0 + 9, 12), P(b0 + 2, 6), P(b0 - 2, 4)], fill=K)
        d.polygon([P(b0 + 1, -3), P(b0 + 9, -10), P(b0 + 22, -11), P(b0 + 35, -4), P(b0 + 23, 1), P(b0 + 6, 3)], fill=(150, 166, 176, 255))
        d.polygon([P(b0 + 7, -8), P(b0 + 10, -10), P(b0 + 22, -11), P(b0 + 35, -4), P(b0 + 21, -7)], fill=(240, 248, 250, 255))
        line(d, P(b0 + 10, -5), P(b0 + 25, -5), 1, (96, 110, 124, 255)); d.polygon([P(b0 + 5, 4), P(b0 + 9, 9), P(b0 + 11, 3)], fill=(150, 166, 176, 255))
        line(d, P(b0 - 4, -3), P(b0 - 4, 3), 5, (226, 160, 46, 255)); d.polygon([P(b0 - 8, 2), P(b0 - 12, 12), P(b0 - 5, 9), P(b0 - 3, 2)], fill=(206, 26, 26, 255))
        line(d, P(a0), P(a0 + 4), 5, (226, 160, 46, 255))
    w = np.array(im); m = w[..., 3] > 0
    y, x = np.mgrid[0:H + TOP, 0:W + RIGHT]
    m &= ~(skin(a) & ((x - hand[0]) ** 2 + (y - hand[1]) ** 2 < 49))       # les doigts restent devant
    o = a.copy(); o[m] = w[m]
    return o


def tint(a, dark, light, hat):
    """Teint le tissu noir (gris neutres sombres) de dark à light ; hat : mêmes bornes pour le chapeau."""
    o = a.copy(); c = a[..., :3].astype(int); v = c.max(2)
    m = (a[..., 3] > 0) & (np.ptp(c, 2) < 16) & (v > 18) & (v < 125)
    y, x = np.mgrid[0:H, 0:W]
    bead = a[..., 3] > 0
    bead &= (c[..., 0] > 150) & (c[..., 1] < 70) & (c[..., 2] < 70)
    # la perle rouge : premier amas rouge au-dessus d'une rangée de chapeau
    ys, xs = np.nonzero(bead & np.roll(m, -4, 0) & np.roll(m, -7, 0)); by, bx = ys.min(), xs[ys.argmin()]
    top = (y > by) & (y < by + 14) & (abs(x - bx) < 22)
    for area, (d, l) in ((m & ~top, (dark, light)), (m & top, hat)):
        k = np.clip((v - 18) / 70.0, 0, 1)[..., None]
        o[..., :3][area] = np.rint(np.array(d) * (1 - k) + np.array(l) * k)[area]
    return o


def cloth(a, b):
    a = a.copy(); a[b[1]:b[3], b[0]:b[2]] = 0
    return a


STYLE = {
    "jian": None,
    "baton": ((58, 26, 14), (212, 118, 44), ((92, 58, 26), (226, 182, 104))),
    "guandao": ((8, 34, 34), (44, 122, 100), ((36, 40, 50), (150, 160, 176))),
}


def build(k):
    A = frames("attack"); st = STYLE[k]
    # choc : lame et éclats peints effacés, l'arme est redessinée nette
    f5, f6 = A[5].copy(), A[6].copy()
    for f in (f5, f6):
        z = (f[..., :3].min(2) > 150); z[:, :100] = False; z[:96] = False; z[124:] = False; f[z] = 0
        f[:122, 118:] = 0
    f5 = cloth(cloth(f5, (104, 79, 118, 86)), (114, 0, 118, 79)); f6 = cloth(cloth(cloth(f6, (76, 0, 87, 68)), (101, 79, 118, 86)), (112, 0, 118, 80))
    pose = {"garde": (A[1], (68, 106), 29.6), "paume": (A[2], (68, 83), -18), "haut": (A[3], (62, 64), -53), "arme": (A[4], (72, 65), -31),
            "choc": (f5, (116, 94), 6), "suite": (f5, (116, 94), 24), "bas": (f6, (113, 92), 46)}

    def make(n, dy=0):
        a, h, g = pose[n]
        if st: a = tint(a if n in ("choc", "suite", "bas") else sheath(a, h, g, (52, 52, 52)), *st)
        a = weapon(a, h, g, k) if st or n in ("choc", "suite", "bas") else grow(a)
        return np.roll(a, dy, 0)

    def low(a):
        m = a[70:140, :, 3] > 0; tx = np.nonzero(m.any(0))[0].max(); ty = 70 + np.nonzero(m[:, tx])[0].mean()
        h = (round(tx - 51), round(ty - 29))
        return weapon(tint(sheath(a, h, 29.6, (52, 52, 52)), *st), h, 29.6, k) if st else grow(a)

    I = [low(a) for a in frames("idle")]
    out = {
        "idle": [I[i] for i in (0, 1, 2, 3, 4, 3, 2, 1)],
        "run": [shear(low(a), 0.13) for a in frames("run")[1:9]],
        "attack": [make(n) for n in ("haut", "arme", "choc", "suite", "bas", "garde")],
        "cast": [make("paume"), make("haut", 0), make("haut", -2), make("haut", -2), make("haut", -1), make("arme")],
    }
    for n, L in out.items():
        Image.fromarray(np.concatenate(L, 1)).save(f"assets/sprites/hero_{k}_{n}.png")


if __name__ == "__main__":
    for k in STYLE: build(k)
