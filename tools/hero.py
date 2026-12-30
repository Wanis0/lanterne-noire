"""Le héros : épéiste taoïste, trois armes."""
from math import sin, cos, pi, radians
from pix2 import *

T = 2 * pi
K = 1.5            # les poses sont notées sur une grille plus grossière

INK = ramp("0a0912", "15131f", "232234", "3a3a56", "646c94")
ROBE = ramp("0b0f22", "131b3a", "1e2c58", "304a82", "5580b8")
LINING = ramp("101c3c", "2a4a86", "3f78b4", "6cb4d8", "b8ecf4")
SILK = ramp("3c3f5c", "7c84a8", "b4bed6", "e2e8f2", "ffffff")
RED = ramp("2e0a18", "641222", "9e1e2a", "d23c34", "f47c54")
SKIN = ramp("5a2a30", "a85e4e", "dc9672", "f8c8a0", "ffe8cc")
GOLD = ramp("3e1e14", "80481c", "c0802a", "eebc4a", "fff0a0")
BOOT = ramp("08070e", "14121e", "242032", "3e384e", "6a6480")
STEEL = ramp("1c2236", "47587e", "8094ba", "c4d6ea", "ffffff")
WOOD = ramp("1e1018", "42241e", "6c4028", "9a6438", "c89454")
LACQ = ramp("260a10", "56141a", "8c2624", "c04a30", "ec8850")
JADE = ramp("0c2c2c", "1c6050", "34a078", "7ce0a4", "d8ffd8")
FLAME = ramp("6a1410", "b82c18", "f06424", "ffb644", "fff2a8")
PAPER = ramp("5c3414", "a87428", "e0b04c", "f8dc84", "fff6cc")

FACE = ["..bb........bb..",
        "...bbb....bbb...",
        "................",
        ".kkkkk....kkkk..",
        ".kkIwk....kIwk..",
        "..iIik....iIik..",
        "..jjj......jj...",
        "........s.......",
        ".c......s....c..",
        "................",
        "......mmmm......",
        ".......sss......"]
FP = {"b": "15131f", "k": "15101c", "I": "3f78d8", "i": "274c9c", "j": "8cd4ff", "w": "ffffff", "s": "dc9672", "c": "f09478", "m": "9c4038"}


def lantern(c, x, y, s=1.0):
    """Petit lampion : panse rouge nervurée, coiffes d'or, pompon."""
    c.ell(x + .5, y + .5, 5 * s, 4.4 * s, FLAME, bias=.08)
    for u in (-.5, .1):
        c.limb([(x + .5 + u * 5 * s, y - 3 * s), (x + .5 + u * 8 * s, y + .5), (x + .5 + u * 5 * s, y + 4 * s)], [.45] * 3, FLAME, flat=1, line=False)
    w = 2.2 * s
    for q in (-4.6 * s, 5.4 * s):
        c.limb([(x - w + .5, y + q), (x + w + .5, y + q)], [.9 * s, .9 * s], GOLD)
    c.limb([(x + .5, y + 6 * s), (x + .5, y + 10 * s)], [.9, .5], RED, line=False)


def weapon(c, kind, x, y, deg, s=1.0):
    a = radians(deg)
    P = lambda f, g=0.0: (x + (cos(a) * f - sin(a) * g) * s, y - (sin(a) * f + cos(a) * g) * s)
    if kind == "jian":
        c.poly([P(5, 2.4), P(39, 1.9), P(47, 0), P(39, -1.9), P(5, -2.4)], STEEL, R=2, bias=.02)
        c.poly([P(5, .2), P(40, .2), P(46, 0), P(39, -1.9), P(5, -2.4)], STEEL, flat=2, line=False)
        c.limb([P(6), P(42)], [.45, .45], STEEL, flat=4, line=False)
        for k in range(4):
            c.limb([P(10 + k * 5, .9), P(12 + k * 5, -.6)], [.4, .4], STEEL, flat=1, line=False)
        tx, ty = P(-9)
        for k, l in ((-2, 10), (0, 13), (2, 11)):
            c.lock([(tx, ty), (tx + k * .5 - 1, ty + l * .5), (tx + k - 1, ty + l)], 1.5, RED, line=False)
        c.limb([P(-7), P(2)], [1.8, 1.8], WOOD, tex="line", dirn=-deg, fr=.5, am=.2)
        c.poly([P(2, 5.5), P(4.6, 4.8), P(6.4, 0), P(4.6, -4.8), P(2, -5.5), P(3, 0)], GOLD, R=2, bias=.04)
        c.ell(*P(3.6), 1.2, 1.2, JADE, line=False); c.ell(*P(-8.6), 2.1, 2.1, GOLD)
    elif kind == "baton":
        c.limb([P(-36), P(39)], [1.9, 1.9], LACQ, tex="line", dirn=-deg, fr=.16, am=.10)
        for u, v in ((-37, -27), (29, 40)):
            c.limb([P(u), P(v)], [2.7, 2.7], GOLD, bias=.02)
            for q in (.25, .5, .75):
                f = u + (v - u) * q; c.limb([P(f, 2.4), P(f, -2.4)], [.45, .45], GOLD, flat=1, line=False)
        for f in (-23, 12, 25):
            c.limb([P(f, 2.2), P(f, -2.2)], [.8, .8], GOLD)
        for f in (-32, 34):
            c.ell(*P(f), 1.1, 1.1, JADE, line=False)
    else:
        c.limb([P(-32), P(30)], [1.8, 1.8], LACQ, tex="line", dirn=-deg, fr=.2, am=.08)
        c.poly([P(-37, 0), P(-32, 2.4), P(-30, 0), P(-32, -2.4)], STEEL, R=2); c.limb([P(-31), P(-29)], [2.4, 2.4], GOLD)
        tx, ty = P(26)
        for k in (-3, -1, 1, 3):
            c.lock([(tx, ty), (tx + k * .7 - 1, ty + 7), (tx + k - 2, ty + 13 + (k % 2))], 1.8, RED, line=abs(k) == 3)
        blade = [P(30, -3), P(38, -6), P(48, -4.6), P(58, 1), P(65, 9), P(57, 8), P(51, 10.5), P(46, 7.5), P(42, 12), P(38, 6), P(31, 3.4)]
        c.poly(blade, STEEL, R=5, bias=-.03)
        c.poly([P(30, -3), P(38, -6), P(48, -4.6), P(58, 1), P(65, 9), P(57, 3.4), P(47, -.6), P(38, -2.4), P(31, -.6)], STEEL, flat=4, line=False)
        c.limb([P(34, 2), P(41, 4), P(47, 4), P(53, 6)], [.6, .8, .7, .4], STEEL, flat=1, line=False)
        c.curve([P(26, -2.6), P(31, -4.4), P(35, -1), P(33, 3.8), P(27, 3)], GOLD, R=3, bias=.02)     # gueule de dragon
        c.ell(*P(31, .6), 1.1, 1.1, FLAME, line=False)


def hero(kind="jian", b=0.0, lean=0.0, ff=(5, 0), bf=(-4, 0), ang=60, hand=(9, 11), wave=0.0, blow=0.3, blink=False,
         offhand=None, crouch=0.0, shout=False, behind=False, two=None):
    c = Art(200, 156, 94, 138)
    lean *= K; b *= K; crouch *= K
    ffx, ffl, bfx, bfl = ff[0] * K + 1, ff[1] * K, bf[0] * K - 1.5, bf[1] * K
    y = -25 - b + crouch                                   # ceinture
    wx = lean * .4                                         # taille
    nx, ny = lean, y - 17                                  # base du cou
    X_, Y_ = nx + 2 + lean * .25, ny - 13                  # tête
    px_, py = nx + hand[0] * K, ny + hand[1] * K
    s = sin(wave) * 2.4; s2 = sin(wave + 1.3) * 2.4
    if behind:
        weapon(c, kind, px_, py, ang)

    # --- chevelure : cinq longues mèches
    for k, (oy, l, w, ph) in enumerate(((3, 40, 3.4, 0), (6, 36, 3.6, .7), (-1, 37, 4.6, .4), (4, 31, 4.2, 1.1), (9, 24, 3.2, 1.6))):
        pts = []
        for i in range(8):
            t = i / 7
            pts.append((X_ - 9 - t * l * (.16 + .74 * blow) + k * .9 * (1 - blow), Y_ - 3 + oy * .5 + t * l * (1 - .72 * blow) + sin(wave + ph - t * 3.8) * 4.2 * t))
        c.lock(pts, w, INK, tex="hair", dirn=20 + 60 * blow, fr=.42, am=.12, bias=-.06 + .03 * k, seed=k)
    # rubans rouges de la ceinture
    for k, l in enumerate((32, 23)):
        p = [(wx - 6 - l * (i / 7) * (.42 + .6 * blow), y - 1 + (i / 7) * (21 - 15 * blow) + k * 5 * i / 7 + sin(wave + 1 + k - i * .7) * 4 * i / 7) for i in range(8)]
        c.poly([(a, q - 2.3 + i * .08) for i, (a, q) in enumerate(p)] + [(p[-1][0] + 3, p[-1][1])] + [(a, q + 2.1) for a, q in p[::-1]], RED, R=2, tex="line", dirn=0, fr=.13, am=.13, ph=wave * .15, bias=-.05 - .06 * k)
    # pan arrière du hanfu, doublure claire et ourlet déchiré
    q = blow
    back = [(wx - 6, y - 3), (wx + 5, y), (3, -8), (-3 - q * 3 + s * .3, -5 - q), (-6 - q * 8 + s * .6, -9 - q * 3), (-9 - q * 10 + s, -4 - q * 5), (-13 - q * 12 + s, -8 - q * 7), (-16 - q * 14 + s2, -5 - q * 9), (-12 - q * 5, y + 9)]
    c.poly(back, LINING, R=5, tex="fold", piv=(wx, y - 4), fr=3.2, am=.14, bias=-.24)
    # bras arrière : manche ample
    oh = (offhand[0] * K, offhand[1] * K) if offhand else two if two else (nx - 13, ny + 19 + b * .3)
    sx, sy = nx - 7, ny + 4
    vx, vy = oh[0] - sx, oh[1] - sy; ln = max(1, (vx * vx + vy * vy) ** .5); vx /= ln; vy /= ln
    drop = 9 - abs(vy) * 3
    if two is None:
        c.limb([(oh[0] - vx * 4, oh[1] - vy * 4), oh], [2.4, 2.4], SKIN, bias=-.08)
        c.ell(oh[0] + vx * 2, oh[1] + vy * 2, 3, 2.7, SKIN, bias=-.04)
        if offhand:                                        # deux doigts tendus
            c.limb([(oh[0] + vx * 2, oh[1] + vy * 2), (oh[0] + vx * 8, oh[1] + vy * 8 - 1)], [1.2, .8], SKIN)
    ex, ey = oh[0] - vx * 3, oh[1] - vy * 3
    c.poly([(sx - 1, sy - 4), (sx + 4, sy), (ex + 2, ey - 3), (ex + 1, ey + 3), (ex - 3 + s * .4, ey + drop), (ex - 6 + s * .4, ey + drop - 3), ((sx + ex) / 2 - 3, (sy + ey) / 2 + 5), (sx - 4, sy + 3)], ROBE, R=4, tex="fold", piv=(sx, sy - 6), fr=3.4, am=.15, bias=-.13)
    c.limb([(ex + 1.6, ey - 2.6), (ex + .6, ey + 3), (ex - 3.4 + s * .4, ey + drop - .4)], [.8] * 3, LINING, line=False, bias=-.05)
    # --- jambes : pantalon bouffant, bandes, bottes
    for fx, li, bias, hip in ((bfx, bfl, -.17, -3), (ffx, ffl, 0, 3)):
        kx, ky = (wx + hip + fx) / 2 + 3, (y - 9 - li) / 2 - 1
        c.limb([(wx + hip, y + 1), (kx, ky), (fx - .5, -10 - li)], [5, 4.8, 3.2], SILK, tex="line", dirn=65, fr=.28, am=.17, bias=bias - .06, seed=hip)
        c.limb([(fx - .5, -12 - li), (fx, -5 - li)], [3.1, 3], BOOT, bias=bias)
        for j in range(3):
            c.limb([(fx - 3.4, -11 + j * 2.4 - li), (fx + 2.4, -11.8 + j * 2.4 - li)], [.5, .5], GOLD, line=False, flat=1 + (bias == 0))
        c.curve([(fx - 3.6, -6 - li), (fx + 2.6, -6.4 - li), (fx + 7, -3 - li), (fx + 8.6, -1 - li), (fx + 7, -.2 - li), (fx - 3.8, -.2 - li)], BOOT, R=3.4, bias=bias + .02)
        c.limb([(fx - 3.6, -.2 - li), (fx + 7, -.2 - li)], [.5, .5], SILK, line=False, flat=1)
    # --- jupe du hanfu : deux pans à plis, qui s'évasent
    fl = min(1.0, abs(ff[0] - bf[0]) / 20); fl2 = fl + q * .4
    left = [(wx - 8, y - 2), (wx + 1, y), (-1 - fl * 3 + s * .3, -10), (-3 - fl2 * 4 + s * .5, -7), (-6 - fl2 * 5 + s * .5, -10 - q), (-8 - fl2 * 7 + s * .7, -6 - q * 2), (-11 - fl2 * 8 + s * .8, -9 - q * 3), (-13 - fl2 * 9 + s, -6 - q * 4), (-10 - fl2 * 3, y + 7)]
    right = [(wx - 1, y), (wx + 8, y - 2), (10 + fl * 4, y + 8), (12 + fl * 9 + s * .5, -9 - fl), (9 + fl * 8 + s * .5, -6 - fl), (7 + fl * 7 + s * .4, -9 - fl), (4 + fl * 6 + s * .4, -6 - fl), (2 + fl * 3 + s * .3, -10)]
    for pts, bias, sd in ((left, -.05, 1), (right, .05, 2)):
        m = c.poly(pts, ROBE, R=6, tex="fold", piv=(wx, y - 7), fr=4.0, am=.17, bias=bias, seed=sd)
        yy = np.mgrid[0:c.h, 0:c.w][0]                      # galon d'or près de l'ourlet
        low = m & ~np.roll(m, -2, 0) & np.roll(m, 1, 0) & (yy > c.oy - 16 - q * 6)
        c.rgb[low] = hx("c0802a"); c.fix |= low
        low2 = low & (np.mgrid[0:c.h, 0:c.w][1] % 3 == 0); c.rgb[low2] = hx("fff0a0")
    # tablier rouge brodé, au centre
    fxm = wx * .4 + 1 + fl * 1.5
    c.poly([(wx - 2.6, y), (wx + 3.6, y), (fxm + 5 + s * .4, -12), (fxm + 1.6 + s * .4, -8.5), (fxm - 2.4 + s * .4, -12)], RED, R=3, tex="line", dirn=0, fr=.3, am=.10)
    for j in range(3):
        c.px([(round(wx + .5 + j * .4), round(y + 4 + j * 3.4))], "eebc4a")
    # --- buste
    c.curve([(nx - 9, ny + 1), (nx, ny - 2), (nx + 9, ny + 1), (wx + 8, y - 6), (wx + 7.6, y), (wx - 7.6, y), (wx - 8, y - 6)], ROBE, R=7, tex="fold", piv=(wx + 1, y + 6), fr=3.4, am=.12)
    c.poly([(nx - 5.4, ny), (nx - 1.4, ny - 1), (nx + 5, y - 5), (nx + 1.4, y - 4)], LINING, R=2, line=False, bias=.02)
    c.poly([(nx - 4, ny - 1), (nx - 1, ny - 1), (nx + 2.6, ny + 6), (nx + .6, ny + 7)], SILK, R=2, line=False)
    c.poly([(nx + 7.4, ny), (nx + 3, ny - 1), (wx - 4.6, y - 5), (wx - .4, y - 4)], LINING, R=2, bias=.08)
    c.poly([(nx + 4, ny - 1), (nx + 1.6, ny - 1), (nx - 1, ny + 6), (nx + 1.4, ny + 6)], SILK, R=2, line=False, bias=.05)
    # large ceinture : cuir, soie nouée, boucle, pendentif de jade
    c.poly([(wx - 8, y - 5.4), (wx + 8.4, y - 5.4), (wx + 8.6, y + 1), (wx - 8.4, y + 1)], RED, R=3, tex="line", dirn=80, fr=.42, am=.12)
    c.limb([(wx - 8, y - 2.2), (wx + 8.4, y - 2.2)], [1, 1], BOOT, line=False, bias=.1)
    c.ell(wx + 1.6, y - 2.2, 2.9, 2.6, GOLD, bias=.03); c.ell(wx + 1.6, y - 2.2, 1.2, 1.1, JADE, line=False)
    jx = wx + 6 + s * .3
    c.limb([(wx + 6, y), (jx, y + 5)], [.5, .5], GOLD, line=False); c.ell(jx, y + 7, 1.9, 1.9, JADE)
    c.lock([(jx, y + 9), (jx - .5, y + 13), (jx - 1 + s * .2, y + 16)], 1.2, JADE, line=False, bias=-.1)
    lantern(c, round(wx - 9 + s * .5), round(y + 6), .62)
    # --- tête
    c.limb([(nx + .5, ny + 1), (X_ + 1, Y_ + 9)], [3.4, 3.4], SKIN, bias=-.18)
    c.curve([(X_ - 5, Y_ - 14), (X_ + 5, Y_ - 14.5), (X_ + 13, Y_ - 7), (X_ + 12.5, Y_ + 3), (X_ + 3, Y_ + 9), (X_ - 9, Y_ + 9), (X_ - 14, Y_ + 1), (X_ - 13, Y_ - 8)], INK, R=10, tex="hair", dirn=10, fr=.36, am=.12, bias=.0)
    c.ell(X_ - 6.6, Y_ + 2.4, 2.4, 3.3, SKIN, bias=-.04); c.px([(X_ - 7, Y_ + 2), (X_ - 7, Y_ + 3)], "a85e4e"); c.px([(X_ - 7, Y_ + 7)], "eebc4a")
    c.curve([(X_ - 5, Y_ - 6), (X_ + 5, Y_ - 9), (X_ + 12.6, Y_ - 4), (X_ + 12.4, Y_ + 4), (X_ + 9.5, Y_ + 8.4), (X_ + 5.6, Y_ + 11), (X_ + .4, Y_ + 9), (X_ - 5, Y_ + 4)], SKIN, R=11, bias=.12, con=.75)
    X, Y = round(X_), round(Y_)
    fa = list(FACE)
    if blink:
        fa[3:7] = ["................", "................", ".kkkkk....kkkk..", "................"]
    if shout:
        fa[9:12] = ["......kkkk......", "......wwww......", ".......mm......."]
    c.art(X - 4, Y - 3, fa, FP)
    c.px([(X + 4, Y - 6), (X + 4, Y - 5), (X + 4, Y - 4)], "d23c34"); c.px([(X + 3, Y - 5), (X + 5, Y - 5)], "9e1e2a")
    # mèches du front, pointues, puis longues mèches de tempe
    hr = dict(tex="hair", dirn=15, fr=.5, am=.12)
    c.poly([(X_ - 9, Y_ - 9), (X_ + 1, Y_ - 14.4), (X_ + 5, Y_ - 11.5), (X_ + 3, Y_ - 8), (X_ + 2.4, Y_ - 4.5), (X_ - .4, Y_ - 6.8), (X_ - 1.4, Y_ - 1.6), (X_ - 3.6, Y_ - 4.4), (X_ - 4.4, Y_ + 4), (X_ - 7, Y_ - 1)], INK, R=5, bias=.05, **hr)
    c.poly([(X_ + 3.6, Y_ - 13), (X_ + 10, Y_ - 10), (X_ + 14, Y_ - 4), (X_ + 14.4, Y_ + 2), (X_ + 12.2, Y_ - 2.4), (X_ + 11, Y_ - 5.4), (X_ + 9.4, Y_ - 3.6), (X_ + 7.6, Y_ - 7.6), (X_ + 5, Y_ - 8.6)], INK, R=5, bias=.09, **hr)
    c.lock([(X_ - 5.6, Y_ - 2), (X_ - 6.4 - q, Y_ + 6), (X_ - 6 - q * 4, Y_ + 13), (X_ - 7.6 - q * 9 + s * .5, Y_ + 20 - q * 3)], 2.1, INK, bias=.06, **hr)
    c.lock([(X_ + 13, Y_ - 3), (X_ + 13.6 - q, Y_ + 4), (X_ + 12.4 - q * 2, Y_ + 11), (X_ + 13 - q * 5 + s * .4, Y_ + 17 - q * 2)], 1.6, INK, bias=.1, **hr)
    for hx0, hy0, tx, ty in ((-9, -10, -15, -12), (-12, -5, -17.5, -4)):        # épis
        c.lock([(X_ + hx0, Y_ + hy0), (X_ + (hx0 + tx) / 2, Y_ + (hy0 + ty) / 2 - .6), (X_ + tx - q * 1.5, Y_ + ty + s * .3)], 1.8, INK, bias=.04)
    # chignon, couronne ciselée, épingle et rubans
    for k in (0, 1):
        c.lock([(X_ - 4, Y_ - 17), (X_ - 10 - q * 5, Y_ - 16 + k * 3 + s2 * .3), (X_ - 16 - q * 9, Y_ - 12 + k * 6 - q * 4 + s * .6), (X_ - 19 - q * 13, Y_ - 6 + k * 7 - q * 8 + s2)], 1.9, RED, bias=-.03 * k)
    c.limb([(X_ - 13, Y_ - 16.4), (X_ + 9, Y_ - 20.4)], [.9, .9], GOLD); c.ell(X_ + 9.6, Y_ - 20.6, 1.8, 1.8, JADE)
    c.curve([(X_ - 6, Y_ - 17), (X_ - 6.4, Y_ - 22), (X_ - 2, Y_ - 25.6), (X_ + 3, Y_ - 23), (X_ + 3.4, Y_ - 17)], INK, R=5, tex="hair", dirn=0, fr=.4, am=.14, bias=.03)
    c.poly([(X_ - 8, Y_ - 14.6), (X_ - 7.4, Y_ - 19), (X_ - 5, Y_ - 17.4), (X_ - 1.4, Y_ - 22), (X_ + 1.8, Y_ - 17.8), (X_ + 4.4, Y_ - 19.6), (X_ + 4.8, Y_ - 15), (X_ - 1, Y_ - 13.4)], GOLD, R=3, bias=.02)
    c.ell(X_ - 1.4, Y_ - 17, 1.4, 1.5, RED, line=False, bias=.1)

    if not behind:
        weapon(c, kind, px_, py, ang)
    # --- bras avant : épaulière brodée, manche ample doublée de bleu clair
    sx, sy = nx + 6.4, ny + 4
    vx, vy = px_ - sx, py - sy; ln = max(1, (vx * vx + vy * vy) ** .5); vx /= ln; vy /= ln
    ex, ey = px_ - vx * 4, py - vy * 4
    drop = 13 - abs(vy) * 5
    c.poly([(ex + 1, ey - 3.4), (ex + 2, ey + 3), (ex - 1 + s * .5, ey + drop - 1), (ex - 5 + s * .5, ey + drop - 2), (ex - 3, ey)], LINING, R=3, bias=-.12, tex="line", dirn=0, fr=.35, am=.12)
    c.poly([(sx - 4, sy - 4), (sx + 3, sy - 3.4), (ex + 1, ey - 4), (ex + 1.4, ey - .4), (ex - 2, ey + 4), (ex - 3 + s * .5, ey + drop), (ex - 7 + s * .5, ey + drop - 2.6), ((sx + ex) / 2 - 3, (sy + ey) / 2 + 6), (sx - 4.4, sy + 4)], ROBE, R=5, tex="fold", piv=(sx, sy - 8), fr=3.6, am=.17, bias=.05, seed=4)
    c.limb([(ex + 1, ey - 3.6), (ex - 1.6, ey + 3.4), (ex - 3 + s * .5, ey + drop - .4)], [.8] * 3, GOLD, line=False, bias=.05)
    c.poly([(sx - 5, sy - 3.6), (sx - 1, sy - 5.6), (sx + 3.6, sy - 3), (sx + 4, sy + .6), (sx - 1, sy + 1.8), (sx - 5, sy)], BOOT, R=3, bias=.06)
    c.limb([(sx - 5, sy + .4), (sx - 1, sy + 2), (sx + 4, sy + .6)], [.6] * 3, GOLD, line=False); c.px([(sx - 1, sy - 2), (sx, sy - 2)], "eebc4a")
    c.limb([(ex, ey), (px_ - vx, py - vy)], [2.5, 2.4], BOOT, bias=.06)                # manchette
    c.ell(px_ + .4, py, 3.1, 2.9, SKIN, bias=.04)
    c.px([(px_ + 1.6, py - 1), (px_ + 1.6, py + 1)], "a85e4e")
    if two:
        c.ell(two[0], two[1], 3, 2.8, SKIN); c.px([(two[0] + 1, two[1])], "a85e4e")
    return c.image(rim="4a78d8")


def grip(ang, hand, lean, y, d):
    a = radians(ang)
    return (lean + hand[0] * K - cos(a) * d, y + hand[1] * K + sin(a) * d)


def with_two(kind, q):
    if kind != "jian" and not q.get("offhand"):
        yy = -25 - q.get("b", 0) * K + q.get("crouch", 0) * K - 17
        q["two"] = grip(q["ang"], q["hand"], q.get("lean", 0) * K, yy, 13)
    return q


def frames(kind, anim):
    A = lambda ang, hand, lean, crouch, ff, bf, **k: dict(ang=ang, hand=hand, lean=lean, crouch=crouch, ff=(ff, 0), bf=(bf, 0), **k)
    if anim == "idle":
        ang, hand = {"jian": (-32, (10, 12)), "baton": (72, (10, 9)), "guandao": (76, (10, 9))}[kind]
        return [dict(b=.8 * sin(T * i / 8), crouch=1.6, lean=1, ff=(7, 0), bf=(-6, 0), wave=T * i / 8, blow=.22 + .05 * sin(T * i / 8), ang=ang + sin(T * i / 8) * 1.5, hand=(hand[0], hand[1] + .3 * sin(T * i / 8 + 1)), blink=i == 6) for i in range(8)]
    if anim == "run":
        o = []
        for i in range(8):
            p = T * i / 8
            foot = lambda q: (cos(q) * 12 + .5, max(0, -sin(q)) * 7)
            ang, hand = {"jian": (200, (-8, 9)), "baton": (22, (4, 11)), "guandao": (26, (4, 11))}[kind]
            o.append(dict(b=abs(sin(p)) * 2.4 - 1.4, lean=5.5, ff=foot(p), bf=foot(p + pi), wave=p, blow=1, behind=kind == "jian",
                          ang=ang + sin(p * 2) * 3, hand=(hand[0], hand[1] + sin(p * 2)), offhand=(16 + cos(p) * 2, -23) if kind == "jian" else None))
        return o
    if anim == "attack":
        if kind == "jian":
            k = [A(128, (0, -3), -2, 1.5, 6, -6, blow=.25, offhand=(13, -31)), A(163, (-4, -4), -5, 3, 7, -7, blow=.15, offhand=(14, -31)),
                 A(35, (14, 1), 6, 1.5, 12, -11, blow=1, shout=True, offhand=(-15, -26)), A(-10, (17, 7), 7.5, 4, 14, -12, blow=1.15, shout=True, offhand=(-15, -27)),
                 A(-34, (14, 12), 6.5, 4, 13, -12, blow=.85, offhand=(-14, -25)), A(-34, (11, 13), 3, 2, 9, -7, blow=.4)]
        elif kind == "baton":
            k = [A(130, (3, 4), -2, 2, 7, -7, blow=.25), A(62, (7, 3), 1, 1.5, 9, -8, blow=.6), A(-4, (12, 7), 6, 3.4, 13, -11, blow=1, shout=True),
                 A(-72, (11, 9), 6, 3.4, 13, -11, blow=1.1, shout=True), A(-150, (9, 7), 4, 2.4, 11, -9, blow=.8), A(-240, (8, 6), 1.5, 1.5, 8, -7, blow=.4)]
        else:
            k = [A(118, (2, -4), -3, 1.5, 6, -7, blow=.25), A(150, (0, -8), -6, .5, 6, -8, blow=.15, b=1.5), A(42, (12, -1), 6, 2.5, 14, -11, blow=1, shout=True),
                 A(-16, (14, 8), 8.5, 5.5, 16, -13, blow=1.2, shout=True), A(-26, (14, 11), 8.5, 6, 16, -13, blow=.9, shout=True), A(20, (12, 10), 4, 3, 11, -8, blow=.4)]
        return [dict(wave=i * .9, **q) for i, q in enumerate(k)]
    k = [dict(ang=80, hand=(9, 9), crouch=3), dict(ang=100, hand=(-7, 6), b=1.5, blow=.6, offhand=(13, -36)),
         dict(ang=104, hand=(-8, 4), b=3, blow=.95, offhand=(14, -41), shout=True), dict(ang=106, hand=(-8, 4), b=3, blow=1.05, offhand=(14, -41), shout=True),
         dict(ang=102, hand=(-7, 6), b=1.5, blow=.7, offhand=(13, -37)), dict(ang=70, hand=(9, 10), blow=.3)]
    return [dict(wave=i * 1.05, behind=0 < i < 5, ff=(8, 0), bf=(-7, 0), **q) for i, q in enumerate(k)]


def make(job):
    kind, anim, out = job
    sheet([hero(kind, **with_two(kind, q)) for q in frames(kind, anim)], f"{out}/hero_{kind}_{anim}.png")
