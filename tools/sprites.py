"""Personnages de Lanterne Noire, univers wuxia. Usage : python3 tools/sprites.py"""
import os
import sys
from math import sin, cos, pi, radians
from pix import *

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sprites")
os.makedirs(OUT, exist_ok=True)
T = 2 * pi

INK = ramp("0c0b16", "1a1a2c", "2b2d48", "454a70", "7780ac")          # cheveux
ROBE = ramp("0e1a34", "17305a", "22508a", "3a7ab4", "7cb8dc")         # hanfu
SILK = ramp("5a6490", "a4b0d4", "d6def0", "f6f8ff", "ffffff")         # soie blanche
RED = ramp("4a0d1e", "8c1626", "c82a30", "ec5244", "ff9a78")
SKIN = ramp("7a3b3a", "d4906e", "f4c49c", "ffe0c0", "fff2e0")
GOLD = ramp("5a2f16", "a8641c", "e09a2c", "ffcf55", "fff3a8")
BOOT = ramp("0c0a14", "1c1a2a", "302e44", "4c4a66", "74728e")
STEEL = ramp("2a3048", "6478a0", "a0b4d4", "dcecfa", "ffffff")
WOOD = ramp("2b1722", "583226", "8a5434", "b97a48", "dba468")
LACQ = ramp("3a0c14", "781a1e", "b43428", "e0643c", "ffa868")
FLAME = ramp("8a1a10", "d83a1c", "ff7a2c", "ffc850", "fff4b8")
PAPER = ramp("7a4a14", "d09a30", "f4cc58", "ffe890", "fff8d0")
BAMBOO = ramp("142822", "264a36", "3c7044", "6a9a54", "a8c878")
BONE = ramp("6a5670", "b8a4b0", "e8dcd8", "fbf6ee", "ffffff")


def lamel(c, m, col, w=4, h=4):
    """Armure lamellaire : petites plaques décalées sur une forme déjà posée."""
    yy, xx = np.mgrid[0:c.h, 0:c.w]
    q = m & ((yy % h == 0) | ((xx + (yy // h % 2) * (w // 2)) % w == 0))
    c.rgb[q] = hx(col)


def lantern(c, x, y, s=1.0):
    """Lampion rouge à coiffes dorées."""
    c.ell(x + .5, y + .5, 4.6 * s, 4 * s, FLAME, bias=.08)
    w = round(2 * s)
    for q in (-4 * s, 4 * s):
        c.limb([(x - w + .5, y + q + .5), (x + w + .5, y + q + .5)], [.9 * s, .9 * s], GOLD)
    c.px([(x, y + 5 * s + 1), (x, y + 5 * s + 2)], "ffcf55")


def weapon(c, kind, x, y, deg):
    a = radians(deg)
    P = lambda f, g=0.0: (x + cos(a) * f - sin(a) * g, y - sin(a) * f - cos(a) * g)   # f : vers la pointe, g : côté
    if kind == "jian":
        c.poly([P(4, 1.9), P(26, 1.7), P(31, 0), P(26, -1.7), P(4, -1.9)], STEEL, R=1.6, bias=.06)
        c.limb([P(6), P(27)], [.5, .5], STEEL, flat=1, line=False)
        tx, ty = P(-5)
        for k, l in ((-1, 6), (0, 8), (1, 6)):
            c.limb([(tx, ty), (tx + k - 1, ty + l)], [.7, .6], RED, line=False, flat=2 + (k == 0))
        c.limb([P(-4), P(2)], [1.3, 1.3], LACQ)
        c.limb([P(3, 3.4), P(3, -3.4)], [1.3, 1.3], GOLD)
        c.ell(*P(-5), 1.5, 1.5, GOLD)
    elif kind == "baton":
        c.limb([P(-24), P(26)], [1.5, 1.5], LACQ, bias=.04)
        for u, v in ((-24, -17), (19, 26)):
            c.limb([P(u), P(v)], [2, 2], GOLD, bias=.05)
        c.limb([P(-3), P(-1)], [1.9, 1.9], GOLD); c.limb([P(8), P(9)], [1.8, 1.8], GOLD)
    else:
        c.limb([P(-20), P(20)], [1.3, 1.3], LACQ)
        c.limb([P(-21), P(-18)], [1.8, 1.4], GOLD)
        c.curve([P(20, -2), P(27, -3.5), P(35, -1.5), P(43, 5), P(38, 5.5), P(33, 7), P(29, 5), P(27, 8), P(24, 3.5), P(20, 2)], STEEL, R=3, bias=.06)
        c.limb([P(24, -1), P(33, .8), P(39, 4)], [.5, .6, .4], STEEL, flat=1, line=False)
        c.ell(*P(20), 2.7, 2.7, GOLD)
        tx, ty = P(17)
        for k in (-1.4, 0, 1.4):
            c.limb([(tx, ty), (tx + k, ty + 7)], [1, .7], RED, line=False, flat=3 if k else 2)


def hero(kind="jian", b=0.0, lean=0.0, ff=(5, 0), bf=(-4, 0), ang=60, hand=(9, 11), wave=0.0, blow=0.3, blink=False,
         offhand=None, crouch=0.0, shout=False, behind=False, two=None):
    """Épéiste taoïste. ff/bf : pieds avant/arrière ; hand : main, relative au cou ; ang : angle de l'arme."""
    c = Canvas(136, 104, 64, 92)
    y = -17 - b + crouch
    nx, ny = lean, y - 13
    X_, Y_ = nx + 1 + lean * .3, ny - 9.5
    px_, py = nx + hand[0], ny + hand[1]
    s = sin(wave) * 1.6
    if behind:
        weapon(c, kind, px_, py, ang)
    # longue chevelure
    n = 7
    L, R_ = [], []
    for i in range(n):
        t = i / (n - 1)
        hx_ = X_ - 6 - t * (5 + 17 * blow); hy = Y_ - 2 + t * (27 - 15 * blow) + sin(wave - t * 3.6) * 2.6 * t
        w = 5.6 * (1 - t * .75)
        L.append((hx_ - w * .8, hy - w * .35)); R_.append((hx_ + w * .9, hy + w * .5))
    c.curve(L + R_[::-1], INK, R=5, bias=-.05)
    # rubans de la ceinture
    for k, l in enumerate((19, 14)):
        p = [(lean * .4 - 4 - l * (i / 5) * (.45 + .6 * blow), y - 1 + (i / 5) * (13 - 9 * blow) + k * 3 * i / 5 + sin(wave + 1 + k - i * .85) * 2.6 * i / 5) for i in range(6)]
        c.poly([(a, q - 1.6) for a, q in p] + [(a, q + 1.6) for a, q in p[::-1]], RED, R=1.8, bias=-.06 * k)
    # pan arrière du hanfu
    c.curve([(lean * .4 - 4, y - 2), (lean * .4 + 3, y), (1, -5), (-5 - blow * 4 + s, -3 - blow * 3), (-9 - blow * 8 + s, -4 - blow * 5), (-8 - blow * 3, y + 6)], ROBE, R=4, bias=-.2)
    # manche et bras arrière
    oh = offhand or two or (nx - 8, ny + 12 + b * .3)
    mid = ((nx - 5 + oh[0]) / 2 - 1.5, (ny + 4 + oh[1]) / 2 + .5)
    c.limb([(nx - 4, ny + 3), mid, oh], [3, 3.8, 4.2], ROBE, bias=-.14)
    c.limb([(oh[0], oh[1]), (oh[0] + (oh[0] - mid[0]) * .22, oh[1] + (oh[1] - mid[1]) * .22)], [2.1, 2.1], SKIN)
    # jambes : pantalon blanc, bottes noires
    for (fx, lift), bias, hip in ((bf, -.2, -2), (ff, -.03, 2)):
        ky = (y - 2 - lift) / 2 - 1
        c.limb([(lean * .3 + hip, y), ((lean * .3 + hip + fx) / 2 + 1.6, ky), (fx, -5 - lift)], [3.2, 2.9, 2.2], SILK, bias=bias)
        c.curve([(fx - 2.6, -7.5 - lift), (fx + 2.2, -7.5 - lift), (fx + 5, -2.4 - lift), (fx + 5.4, -.4 - lift), (fx - 2.8, -.2 - lift)], BOOT, R=2.4, bias=bias)
    # hanfu : buste croisé, jupe fendue
    c.curve([(nx - 5.5, ny), (nx + 5.5, ny), (lean * .4 + 5.4, y - 1), (lean * .4 - 5.2, y - 1)], ROBE, R=5)
    fl = min(1.0, abs(ff[0] - bf[0]) / 22)
    c.curve([(lean * .4 - 5.4, y - 1), (lean * .4 + .5, y), (-1 - fl * 2 + s * .3, -6), (-5 - fl * 4 - blow * 2 + s * .5, -5 - blow), (-8 - fl * 4 - blow * 3 + s * .5, -6 - blow * 2)], ROBE, R=4, bias=-.05)
    c.curve([(lean * .4 - .5, y), (lean * .4 + 5.6, y - 1), (7 + fl * 5 + s * .4, -7 - fl), (3.5 + fl * 4 + s * .4, -5.5 - fl), (1 + s * .3, -7)], ROBE, R=4, bias=.04)
    c.px([(round(1 + s * .3 + i + fl * 2.2), round(-6 - fl)) for i in range(5)] + [(round(-7 - fl * 4 - blow * 2.4 + s * .5 + i), round(-6 - blow)) for i in range(5)], "ffcf55")
    # col blanc croisé
    c.poly([(nx - 3.5, ny + .5), (nx - 1, ny), (nx + 3, y - 4), (nx + .5, y - 4)], SILK, R=2, line=False)
    c.poly([(nx + 5, ny + .5), (nx + 2, ny), (lean * .4 - 3.5, y - 4), (lean * .4 - .5, y - 3)], SILK, R=2)
    # ceinture rouge, petit lampion à la hanche
    c.poly([(lean * .4 - 5.6, y - 4), (lean * .4 + 5.8, y - 4), (lean * .4 + 5.8, y - .2), (lean * .4 - 5.6, y - .2)], RED, R=2.2)
    bx = round(lean * .4) + 1
    c.rect(bx, round(y) - 3, 2, 3, "ffcf55")
    lantern(c, round(lean * .4 - 5 + s * .4), round(y + 5), .62)
    # tête
    c.curve([(X_ - 4, Y_ - 10), (X_ + 4, Y_ - 10.5), (X_ + 9.5, Y_ - 5), (X_ + 9, Y_ + 2), (X_ + 2, Y_ + 6), (X_ - 7, Y_ + 6), (X_ - 10, Y_), (X_ - 9, Y_ - 6)], INK, R=8, bias=.03)
    c.ell(X_ - 5, Y_ + 1.5, 1.8, 2.4, SKIN)
    c.curve([(X_ - 3, Y_ - 5), (X_ + 4, Y_ - 7), (X_ + 9.3, Y_ - 3), (X_ + 9, Y_ + 3.5), (X_ + 4.5, Y_ + 7.5), (X_ - 1, Y_ + 6), (X_ - 4, Y_ + 1)], SKIN, R=9, bias=.13)
    # frange ouverte et longues mèches
    c.poly([(X_ - 6, Y_ - 6), (X_ + 1, Y_ - 9.5), (X_ + 5, Y_ - 8), (X_ + 3.4, Y_ - 5), (X_ + .2, Y_ - 3), (X_ - 2.4, Y_), (X_ - 3.4, Y_ + 9), (X_ - 5.4, Y_ + 11 + s * .4), (X_ - 6.2, Y_ + 2)], INK, R=3.5, bias=.04)
    c.poly([(X_ + 4, Y_ - 8.6), (X_ + 9.4, Y_ - 5.5), (X_ + 11, Y_ + 1), (X_ + 10.4, Y_ + 6), (X_ + 9.6, Y_), (X_ + 7.4, Y_ - 3.8)], INK, R=2.5, bias=.06)
    X, Y = round(X_), round(Y_)
    for ex in (X + 1, X + 6):
        if blink:
            c.rect(ex, Y + 2, 2, 1, "2a1626")
        else:
            c.px([(ex - (ex == X + 1), Y), (ex, Y), (ex + 1, Y)], "160e1e")
            c.rect(ex, Y + 1, 2, 2, "2c5aa8"); c.px([(ex, Y + 1)], "ffffff"); c.px([(ex, Y + 3), (ex + 1, Y + 3)], "8cd0ff")
    c.px([(X, Y - 2), (X + 1, Y - 2), (X + 6, Y - 2), (X + 7, Y - 2)], "2b2d48")
    c.px([(X + 4, Y - 4), (X + 4, Y - 3)], "c82a30")           # marque au front
    c.px([(X, Y + 4), (X + 8, Y + 4)], "f4a088")
    if shout:
        c.rect(X + 4, Y + 5, 2, 2, "7a2030")
    else:
        c.px([(X + 4, Y + 5), (X + 5, Y + 5)], "a8564c")
    # chignon et couronne d'or
    c.limb([(X_ - 8, Y_ - 11.5), (X_ + 5, Y_ - 14)], [.8, .8], GOLD)
    c.ell(X_ - 1.5, Y_ - 14.5, 4, 4, INK, bias=.05)
    c.poly([(X_ - 5, Y_ - 12), (X_ - 4, Y_ - 9.5), (X_ + 2.5, Y_ - 10), (X_ + 2.5, Y_ - 13), (X_ - .5, Y_ - 14.5)], GOLD, R=2, bias=.05)
    c.px([(X - 1, Y - 12)], "ec5244")
    if not behind:
        weapon(c, kind, px_, py, ang)
    # manche avant, large et bordée d'or
    el = ((nx + 4 + px_) / 2 - .8, (ny + 4 + py) / 2 + 1.6)
    dx, dy = px_ - el[0], py - el[1]
    c.curve([(nx + 1, ny + .5), (nx + 5.5, ny + 1), (px_ - 1 + dy * .10, py - 3), (px_ - .5, py + 1), (px_ - 4 - dx * .1, py + 8 - abs(dy) * .15 + s * .4), (el[0] - 3, el[1] + 3)], ROBE, R=4, bias=.06)
    c.limb([(px_ - 1, py - 2), (px_ - 1.5, py + 2), (px_ - 4, py + 7 - abs(dy) * .15 + s * .4)], [.7, .7, .7], GOLD, line=False, flat=3)
    c.ell(px_ + .6, py, 2.4, 2.4, SKIN)
    if two:
        c.ell(two[0], two[1], 2.3, 2.3, SKIN)
    return c.image("0a0814")


def grip(ang, hand, lean, y, d):
    """Deuxième main, d pixels plus bas sur la hampe."""
    a = radians(ang)
    return (lean + hand[0] - cos(a) * d, y - 13 + hand[1] + sin(a) * d)


def hero_kind(kind):
    rest = {"jian": (-38, (8, 13)), "baton": (78, (9, 9)), "guandao": (80, (9, 9))}[kind]
    f = [hero(kind, b=.9 * sin(T * i / 8), wave=T * i / 8, blow=.12, ang=rest[0] + sin(T * i / 8) * 1.5, hand=rest[1], blink=i == 6) for i in range(8)]
    sheet(f, f"{OUT}/hero_{kind}_idle.png")
    f = []
    for i in range(8):
        p = T * i / 8
        foot = lambda q: (cos(q) * 10 + .5, max(0, -sin(q)) * 6)
        run = {"jian": (202, (-7, 10)), "baton": (24, (4, 11)), "guandao": (28, (4, 11))}[kind]
        f.append(hero(kind, b=abs(sin(p)) * 2.2 - .6, lean=3.6, ff=foot(p), bf=foot(p + pi), wave=p, blow=1, behind=kind == "jian",
                      ang=run[0] + sin(p * 2) * 3, hand=(run[1][0], run[1][1] + sin(p * 2)),
                      offhand=(10 + cos(p) * 2, -21) if kind == "jian" else None))
    sheet(f, f"{OUT}/hero_{kind}_run.png")
    A = lambda ang, hand, lean, crouch, ff, bf, **k: dict(ang=ang, hand=hand, lean=lean, crouch=crouch, ff=(ff, 0), bf=(bf, 0), **k)
    if kind == "jian":
        k = [A(125, (0, -3), -2, 1, 5, -5, blow=.2, offhand=(8, -30)), A(160, (-3, -4), -4, 2.4, 6, -6, blow=.1, offhand=(9, -30)),
             A(35, (13, 1), 5, 1, 11, -10, blow=1, shout=True, offhand=(-13, -26)), A(-12, (15, 8), 6, 3, 12, -11, blow=1.1, shout=True, offhand=(-13, -27)),
             A(-34, (13, 12), 5, 2.6, 11, -10, blow=.8, offhand=(-12, -25)), A(-36, (10, 13), 2, 1, 7, -6, blow=.4)]
    elif kind == "baton":
        k = [A(130, (3, 4), -2, 1.5, 6, -6, blow=.2), A(62, (6, 3), 1, 1, 8, -7, blow=.6), A(-4, (11, 7), 5, 2.4, 11, -10, blow=1, shout=True),
             A(-72, (10, 9), 5, 2.4, 11, -10, blow=1.1, shout=True), A(-150, (8, 7), 3, 1.6, 9, -8, blow=.8), A(-240, (7, 6), 1, 1, 7, -6, blow=.4)]
    else:
        k = [A(118, (2, -4), -3, 1, 5, -6, blow=.2), A(150, (0, -8), -5, 0, 5, -7, blow=.1, b=1.5), A(42, (11, -1), 5, 1.5, 12, -10, blow=1, shout=True),
             A(-16, (13, 8), 7, 4.5, 14, -12, blow=1.2, shout=True), A(-26, (13, 11), 7, 5, 14, -12, blow=.9, shout=True), A(20, (11, 10), 3, 2, 9, -7, blow=.4)]
    if kind != "jian":
        for q in k:
            q["two"] = grip(q["ang"], q["hand"], q["lean"], -17 - q.get("b", 0) + q["crouch"], 9)
    sheet([hero(kind, wave=i * .9, **q) for i, q in enumerate(k)], f"{OUT}/hero_{kind}_attack.png")
    # incantation : deux doigts levés, arme dressée
    k = [dict(ang=80, hand=(8, 9), crouch=2), dict(ang=100, hand=(-6, 6), b=1.5, blow=.6, offhand=(10, -34)),
         dict(ang=104, hand=(-7, 4), b=3, blow=.9, offhand=(11, -40), shout=True), dict(ang=106, hand=(-7, 4), b=3, blow=1, offhand=(11, -40), shout=True),
         dict(ang=102, hand=(-6, 6), b=1.5, blow=.7, offhand=(10, -35)), dict(ang=70, hand=(8, 10), blow=.3)]
    sheet([hero(kind, wave=i * 1.05, behind=0 < i < 5, **q) for i, q in enumerate(k)], f"{OUT}/hero_{kind}_cast.png")


# ------------------------------------------------------------------ monstres
DEAD = ramp("1e3438", "4a7470", "7ca494", "aecab0", "dcecd0")
QING = ramp("0c0e20", "181c3a", "28305a", "404c80", "6c7cb0")


def jiangshi(sq=0.0, up=0.0, arm=0.0, sway=0.0):
    """Mort-vivant sauteur : tunique de fonctionnaire, bras tendus, talisman au front."""
    c = Canvas(80, 72, 34, 64)
    y = -up
    h = 1 - sq
    for x in (-4, 3):
        c.curve([(x - 3, y - 5), (x + 2.5, y - 5), (x + 5, y - .3), (x - 3, y - .3)], BOOT, R=2.4)
    hip = y - 4
    # tunique longue
    c.curve([(-6.5, y - 27 * h), (6.5, y - 27 * h), (8 + sq * 8, y - 14 * h), (9.5 + sq * 6 + sway, hip), (0, hip + 1.2), (-9.5 - sq * 6 + sway, hip), (-8 - sq * 8, y - 14 * h)], QING, R=7)
    c.px([(round(-9 + i + sway), round(hip) - 2) for i in range(19)], "e09a2c")
    c.px([(round(-8 + i + sway), round(hip) - 4) for i in range(17) if i % 3 != 2], "c82a30")
    q = round(y - 17 * h)
    c.rect(-3, q - 4, 9, 8, "a8641c"); c.rect(-2, q - 3, 7, 6, "ffcf55")
    c.px([(0, q - 2), (1, q - 1), (2, q - 2), (3, q - 1), (0, q), (2, q), (1, q + 1), (3, q + 1)], "c82a30")
    # bras tendus et griffes
    for dy, bias in ((-1.5, -.18), (1.5, .05)):
        sy = y - 23 * h + dy
        ex, ey = 17 + arm * 5, sy - 1 + arm * 4 - dy * .4
        c.limb([(-1 + dy, sy), (9, sy + .5), (ex - 2, ey)], [3.4, 3.6, 4], QING, bias=bias)
        c.limb([(ex, ey - 2.6), (ex, ey + 2.6)], [1, 1], RED, bias=bias)
        c.limb([(ex + 1.5, ey), (ex + 3.5, ey)], [2.2, 2], DEAD, bias=bias)
        for g in (-1.4, .2, 1.8):
            c.limb([(ex + 4.5, ey + g), (ex + 9 + arm * 2, ey + g + 1.2)], [.7, .4], BONE, flat=3, line=False)
    # tête
    H = y - 34 * h - .5
    c.limb([(-7, H + 3), (-9 + sway, H + 14), (-10 + sway * 2, H + 24)], [2, 1.7, 1], INK)   # natte
    c.curve([(-6, H - 7), (5, H - 8), (9.6, H - 2), (8.6, H + 5), (3.5, H + 9), (-3.5, H + 8), (-8, H + 3), (-8.5, H - 3)], DEAD, R=8, bias=.04)
    c.ell(-6, H + 1.5, 1.8, 2.6, DEAD)
    Y = round(H)
    for e in (-1, 6):
        c.rect(e - 1, Y - 1, 4, 4, "24303c"); c.rect(e, Y, 2, 2, "ff4a3c"); c.px([(e, Y)], "ffd0a0")
    c.rect(1, Y + 5, 6, 2, "2a1424"); c.px([(2, Y + 5), (5, Y + 5), (2, Y + 6), (5, Y + 6)], "ffffff")
    # chapeau mandchou
    c.curve([(-11, H - 5), (-7, H - 8.5), (5, H - 9.5), (12, H - 6), (11, H - 3.6), (0, H - 5.4), (-9, H - 2.8)], BOOT, R=3)
    c.curve([(-7, H - 8), (-3, H - 13.5), (3, H - 14), (7, H - 9)], RED, R=5)
    c.ell(0, H - 15.5, 1.8, 1.8, GOLD)
    # talisman qui flotte devant le visage
    t = sway * .8 + arm * 2
    c.poly([(1, H - 6), (6, H - 6.4), (6.5 + t, H + 4), (1.5 + t, H + 4.5)], PAPER, R=3, bias=.05)
    c.px([(3, Y - 4), (4, Y - 4), (3, Y - 2), (4, Y - 2), (3, Y - 1), (4, Y), (3 + round(t * .5), Y + 1), (4 + round(t * .5), Y + 2)], "c82a30")
    return c.image("0a0814")


FOX = ramp("3a1224", "8a2c2c", "d0582c", "f49044", "ffcc80")
FOXW = ramp("6a4a5a", "c0a0a4", "ecdcd4", "ffffff", "ffffff")
SPIRIT = ramp("1c2a8c", "2c5ae0", "4aa8ff", "a8ecff", "ffffff")


def fox(p=0.0, bite=0.0, pre=0.0):
    """Esprit-renard à trois queues, feu follet au bout."""
    c = Canvas(88, 64, 44, 56)
    g = sin(p)
    y = -15 - max(0, g) * 5 + pre * 3
    st = cos(p) * 7                                         # foulée
    bx = bite * 8 - pre * 4
    for k, (a, l) in enumerate(((58, 24), (34, 26), (12, 23))):
        w = sin(p + k * 1.1) * 7
        pts = []
        for i in range(6):
            t = i / 5; q = radians(180 - a - w * t)
            pts.append((bx - 11 + cos(q) * l * t, y - 3 - sin(q) * l * t - sin(t * pi) * 3))
        c.limb(pts, [1.8, 3, 4, 4.4, 3.4, 1.2], FOX, bias=-.06 * (2 - k), R=4)
        c.limb(pts[3:], [2.4, 3.2, 1.2], FOXW, line=False, R=3)
        c.ell(pts[5][0] - 1, pts[5][1] - 1, 2.6, 3, SPIRIT, bias=.1)
    for x, q, bias in ((8, -st, -.2), (-9, st, -.2), (10, st, .0), (-7, -st, .0)):
        lift = max(0, q * .4)
        c.limb([(bx + x, y + 3), (bx + x + q * .5 + (1.5 if x > 0 else -2.5), y + 8 - lift), (bx + x + q, -2 - lift)], [3, 2, 1.5], FOX, bias=bias)
        c.limb([(bx + x + q, -2.4 - lift), (bx + x + q + 2, -1.6 - lift)], [1.7, 1.5], INK, bias=bias)
    c.curve([(bx - 13, y - 3), (bx - 4, y - 6), (bx + 8, y - 8), (bx + 14, y - 3), (bx + 11, y + 5), (bx, y + 3), (bx - 10, y + 5)], FOX, R=6)
    c.curve([(bx + 7, y - 4), (bx + 15, y - 3), (bx + 13, y + 6), (bx + 8, y + 5)], FOXW, R=4, line=False)
    hx_, H = bx + 16 + bite * 3, y - 11 + pre * 2 + bite * 3
    for e, b2 in ((-6, -.12), (3, .05)):
        c.poly([(hx_ + e - 2.5, H - 4), (hx_ + e - 2, H - 15), (hx_ + e + 4.5, H - 6)], FOX, R=2.5, bias=b2)
        c.poly([(hx_ + e - .8, H - 6), (hx_ + e - 1, H - 11), (hx_ + e + 2.2, H - 6.5)], INK, R=2, line=False)
    c.curve([(hx_ - 8, H - 4), (hx_ - 1, H - 8), (hx_ + 6, H - 5), (hx_ + 8, H), (hx_ + 14, H + 3), (hx_ + 13, H + 5.5), (hx_ + 4, H + 7), (hx_ - 6, H + 6)], FOX, R=6, bias=.05)
    c.curve([(hx_ - 5, H + 3), (hx_ + 5, H + 1.5), (hx_ + 13, H + 4), (hx_ + 12, H + 6), (hx_ + 3, H + 7), (hx_ - 5, H + 6.5)], FOXW, R=3, line=False)
    if bite:
        c.poly([(hx_ + 3, H + 5), (hx_ + 13, H + 6), (hx_ + 10, H + 11 * bite), (hx_ + 2, H + 9 * bite)], ramp("2a0a18", "7a1828", "b03040"), R=2)
        c.px([(hx_ + 11, H + 6), (hx_ + 8, H + 6), (hx_ + 8, H + 9 * bite)], "ffffff")
    X, Y = round(hx_), round(H)
    c.rect(X + 12, Y + 2, 2, 2, "160e1e")
    c.px([(X + 1, Y - 2), (X + 2, Y - 1), (X + 3, Y - 1), (X + 4, Y)], "160e1e"); c.px([(X + 2, Y), (X + 3, Y)], "4aa8ff"); c.px([(X + 3, Y)], "ffffff")
    c.px([(X + 1, Y + 1), (X, Y + 2), (X + 2, Y - 5), (X + 3, Y - 4)], "c82a30")
    return c.image("0a0814")


CLAY = ramp("33201c", "6a4634", "98694c", "c0906a", "e4bc94")
CLAYD = ramp("2a1a1c", "4c3230", "6e4c40", "92684e", "b88c68")


def clay(p=0.0, arm=0.0, lean=0.0):
    """Guerrier de terre cuite : armure lamellaire, sabre dao, yeux de braise."""
    c = Canvas(96, 76, 42, 68)
    b = abs(sin(p)) * 1.6
    y = -16 - b
    l = sin(p) * 6
    # sabre large
    a = radians(75 - arm * 105)
    hx_, hy = 11 + lean + arm * 6, y - 5 + arm * 1 - (1 - abs(arm)) * 1
    P = lambda f, g: (hx_ + cos(a) * f - sin(a) * g, hy - sin(a) * f - cos(a) * g)
    c.limb([P(-6, 0), P(3, 0)], [1.4, 1.4], WOOD)
    c.curve([P(3, -1.6), P(14, -2.4), P(25, -1.5), P(30, 3.4), P(23, 5), P(13, 3), P(3, 1.8)], STEEL, R=2.6, bias=-.02)
    c.limb([P(3, 3), P(3, -3)], [1.4, 1.4], GOLD)
    c.limb([P(-6, 0), (P(-6, 0)[0] - 1, P(-6, 0)[1] + 7)], [.9, .7], RED, line=False, flat=2)
    for x, q, bias in ((-4, -l, -.16), (4, l, 0)):
        li = max(0, q) * .4
        c.limb([(x + lean * .3, y), (x + q * .6 + 1, y / 2 - li), (x + q, -4 - li)], [3.8, 3.2, 2.8], CLAYD, bias=bias)
        c.curve([(x + q - 3, -5 - li), (x + q + 3, -5 - li), (x + q + 5.5, -.3 - li), (x + q - 3, -.3 - li)], CLAYD, R=2.4, bias=bias)
    # bras gauche
    c.limb([(-7 + lean, y - 12), (-11 + lean * .5, y - 6), (-9 - l * .4, y)], [3.4, 3, 2.6], CLAYD, bias=-.08)
    # jupe et cuirasse
    c.curve([(-7.5, y - 3), (7.5, y - 3), (10, y + 6), (4, y + 7.5), (-5, y + 7.5), (-10, y + 6)], CLAYD, R=5)
    m = c.curve([(-8 + lean, y - 15), (8 + lean, y - 15), (9 + lean * .6, y - 6), (7.6, y + 1.6), (-7.6, y + 1.6), (-9 + lean * .6, y - 6)], CLAY, R=8, bias=.02)
    lamel(c, m, "6a4634")
    c.poly([(-8, y - 2.4), (8, y - 2.4), (8, y), (-8, y)], RED, R=2)
    # épaulières, bras droit
    c.limb([(7 + lean, y - 12), (11 + lean, y - 8), (hx_, hy)], [3.6, 3.2, 2.4], CLAYD, bias=.04)
    for sx, bias in ((-8, -.08), (8, .05)):
        m = c.ell(sx + lean, y - 12.5, 4.6, 4.2, CLAY, bias=bias); lamel(c, m, "6a4634", 3, 3)
    c.ell(hx_, hy, 2.5, 2.5, CLAY)
    c.poly([(-5 + lean, y - 17), (6 + lean, y - 17), (4 + lean, y - 12.5), (0 + lean, y - 11.5), (-4 + lean, y - 13)], RED, R=2.5)
    # tête, moustache, chignon de côté
    H = y - 23; x0 = lean * 1.2 + 1
    c.curve([(x0 - 7, H - 7), (x0 + 5, H - 8), (x0 + 9, H - 3), (x0 + 8.4, H + 4), (x0 + 4, H + 8.4), (x0 - 3, H + 7.4), (x0 - 8, H + 2)], CLAY, R=8, bias=.08)
    c.ell(x0 - 5.6, H + 1, 1.8, 2.6, CLAY)
    c.curve([(x0 - 9, H + 1), (x0 - 9, H - 7), (x0 - 1, H - 10.5), (x0 + 7, H - 8), (x0 + 9, H - 4), (x0 + 2, H - 4.6), (x0 - 4, H - 3.4)], CLAYD, R=5, bias=-.05)
    c.ell(x0 - 1.5, H - 12.5, 3.8, 3.8, CLAYD); c.limb([(x0 - 5, H - 10.5), (x0 + 2, H - 10.8)], [1.1, 1.1], RED)
    X, Y = round(x0), round(H)
    for e in (0, 5):
        c.rect(X + e, Y - 1, 3, 2, "24100e"); c.rect(X + e + 1, Y - 1, 2, 2, "ff8a2c"); c.px([(X + e + 1, Y - 1)], "fff0a0")
    c.px([(X, Y - 3), (X + 1, Y - 2), (X + 2, Y - 2), (X + 5, Y - 2), (X + 6, Y - 2), (X + 7, Y - 3)], "33201c")
    c.px([(X + 1, Y + 4), (X + 2, Y + 3), (X + 3, Y + 3), (X + 4, Y + 3), (X + 5, Y + 3), (X + 6, Y + 3), (X + 7, Y + 4), (X, Y + 5), (X + 4, Y + 6), (X + 4, Y + 7)], "33201c")
    c.px([(X - 4, Y - 2), (X - 3, Y - 1), (X - 3, Y), (X - 2, Y + 1), (X - 3, Y + 2)], "33201c")   # fissure
    c.px([(X - 3, Y)], "ff8a2c")
    return c.image("0a0814")


HIDE = ramp("1e0c1c", "46202c", "74343a", "a4524a", "d08464")
PLATE = ramp("14101e", "2a2436", "463c50", "6c5e70", "a090a0")
HORN = ramp("3a2a30", "8a7468", "cbb698", "f2e6c6", "ffffff")
EMBER = ramp("5c0c14", "b8201c", "f0502c", "ff9a3c", "ffe07c")


def bull(p=0.0, arm=0.0, roar=0.0, crouch=0.0):
    """Roi-Démon Taureau : colosse cornu en armure, grande lame guandao."""
    c = Canvas(224, 184, 98, 170)
    b = abs(sin(p)) * 3
    y = -44 - b + crouch
    l = sin(p) * 9
    tw = arm * 8                                              # torsion du buste
    cx = tw * .7
    w = sin(p + .8) * 3
    # cape
    c.curve([(cx - 24, y - 44), (cx + 20, y - 44), (30 + w, y - 4), (30 + w * 1.6, -10), (18 + w, -14), (8 + w, -7), (-6 + w, -13), (-20 + w, -6), (-34 + w * 1.4, -12), (-34, y - 8)], RED, R=12, bias=-.2)
    # guandao géante
    a = radians(72 - arm * 98)
    hx_, hy = cx + 38 + arm * 12, y - 18 + arm * 6 - max(0, -arm) * 22
    P = lambda f, g: (hx_ + cos(a) * f - sin(a) * g, hy - sin(a) * f - cos(a) * g)
    c.limb([P(-48, 0), P(32, 0)], [2.3, 2.3], LACQ)
    c.limb([P(-50, 0), P(-44, 0)], [3.4, 2.6], GOLD)
    c.curve([P(31, -4), P(42, -8), P(56, -6), P(72, 6), P(77, 15), P(66, 13), P(58, 17), P(52, 11), P(46, 16), P(41, 8), P(31, 4)], STEEL, R=6, bias=.02)
    c.limb([P(38, -3), P(54, -1), P(68, 8)], [.9, 1.1, .7], EMBER, flat=3, line=False)
    c.ell(*P(31, 0), 5, 5, GOLD); c.ell(*P(31, 0), 2, 2, EMBER)
    tx, ty = P(26, 0)
    for k in (-3, 0, 3):
        c.limb([(tx, ty), (tx + k + w * .4, ty + 13)], [1.9, 1.1], RED, R=2)
    # jambes
    for x, q, bias in ((-13, -l, -.14), (13, l, 0)):
        li = max(0, q) * .6
        c.limb([(x * .8, y), (x + q * .5, y / 2 - li), (x + q, -10 - li)], [11, 9.5, 8], HIDE, bias=bias)
        m = c.curve([(x + q - 8.5, -24 - li), (x + q + 8.5, -24 - li), (x + q + 9, -6 - li), (x + q - 9, -6 - li)], PLATE, R=7, bias=bias)
        lamel(c, m, "14101e", 5, 5)
        c.limb([(x + q - 8, -24 - li), (x + q + 8, -24 - li)], [2, 2], GOLD, bias=bias)
        c.curve([(x + q - 10, -7 - li), (x + q + 9, -7 - li), (x + q + 13, -.5 - li), (x + q - 10, -.5 - li)], INK, R=5, bias=bias + .03)
        c.px([(round(x + q + 3), round(-k - li)) for k in range(1, 5)], "0c0b16")
    # bras gauche
    fx, fy = cx - 39 - arm * 5, y - 6 - arm * 8 - roar * 12
    c.limb([(cx - 24, y - 35), (cx - 38, y - 22 - roar * 4), (fx, fy)], [10.5, 9.5, 8], HIDE, bias=-.1)
    c.limb([((cx - 38) * .45 + fx * .55, (y - 22) * .45 + fy * .55), (fx, fy - 3)], [9.4, 8.8], PLATE, bias=-.1, R=8)
    c.limb([(fx - 7, fy), (fx + 7, fy)], [1.8, 1.8], GOLD, bias=-.05)
    c.ell(fx, fy + 6, 7.4, 6.6, HIDE)
    c.px([(round(fx) + k, round(fy) + 8 + j) for k in (-3, 1, 4) for j in range(3)], "1e0c1c")
    # torse, ventre d'armure
    c.curve([(cx - 27, y - 42), (cx + 25, y - 42), (cx + 26, y - 24), (18, y + 1), (-18, y + 1), (cx - 27, y - 24)], HIDE, R=16)
    c.limb([(cx, y - 38), (cx * .8, y - 24)], [.9, .7], HIDE, flat=0, line=False)
    m = c.curve([(cx - 22, y - 25), (cx, y - 21), (cx + 21, y - 25), (19, y + 3), (-19, y + 3)], PLATE, R=11, bias=.02)
    lamel(c, m, "14101e", 5, 5)
    c.limb([(cx - 22, y - 26), (cx, y - 21.5), (cx + 21, y - 26)], [1.9, 2.1, 1.9], GOLD)
    c.ell(cx * .8, y - 16, 7, 7, GOLD); c.ell(cx * .8, y - 16, 4, 4, EMBER, bias=.06)
    # tassettes et ceinture à tête de lion
    for x, r2 in ((-14, PLATE), (13, PLATE), (0, RED)):
        m = c.curve([(x - 9, y), (x + 9, y), (x + 9 + l * .2 + w * .3, y + 18 + (4 if x == 0 else 0)), (x + l * .2 + w * .3, y + 21 + (5 if x == 0 else 0)), (x - 9 + l * .2 + w * .3, y + 18 + (4 if x == 0 else 0))], r2, R=6)
        if x: lamel(c, m, "14101e", 5, 5)
    c.limb([(-19, y + 1), (19, y + 1)], [3.6, 3.6], GOLD, R=3.6)
    c.ell(0, y + 2, 7.5, 6.5, GOLD, bias=.02)
    yy = round(y) + 1
    c.rect(-4, yy - 1, 2, 2, "5a0c14"); c.rect(3, yy - 1, 2, 2, "5a0c14"); c.rect(-3, yy + 3, 7, 2, "5a2f16"); c.px([(-2, yy + 3), (2, yy + 3)], "ffffff")
    # crinière
    H = y - 53 - roar * 2; hx0 = cx + 5 + arm * 3
    n = 15
    c.poly([(hx0 - 2 + cos(pi * (1.02 + i / (n - 1) * -1.04)) * (29 if i % 2 else 20), H + 2 - sin(pi * (1.02 - i / (n - 1) * 1.04)) * (25 if i % 2 else 17) + sin(w + i) * .8) for i in range(n)] + [(hx0 + 17, H + 17), (hx0 - 19, H + 19)], EMBER, R=8, bias=-.05)
    # épaulières à pointes
    def pauldron(sx, bias):
        X = cx + sx * 29
        for k in (-1, 0, 1):
            c.poly([(X + k * 7 - 3, y - 42), (X + k * 9 + sx * 3, y - 55 + abs(k) * 4), (X + k * 7 + 4, y - 42)], HORN, R=3, bias=bias)
        m = c.curve([(X - 13, y - 34), (X - 9, y - 44), (X + 9, y - 44), (X + 13, y - 34), (X + 9, y - 28), (X - 9, y - 28)], PLATE, R=8, bias=bias)
        c.limb([(X - 12, y - 33), (X, y - 29), (X + 12, y - 33)], [1.8, 1.8, 1.8], GOLD, bias=bias)
        c.ell(X, y - 38, 3.6, 3.6, GOLD, bias=bias)
    pauldron(-1, -.1)
    # cornes
    for sx, bias in ((-1, -.06), (1, .06)):
        c.limb([(hx0 + sx * 11, H - 9), (hx0 + sx * 26, H - 13), (hx0 + sx * 35, H - 25), (hx0 + sx * 31, H - 39)], [5.6, 5, 3.6, .9], HORN, R=5, bias=bias)
        c.limb([(hx0 + sx * 15, H - 14.5), (hx0 + sx * 16, H - 6)], [1.4, 1.4], GOLD); c.limb([(hx0 + sx * 21, H - 16), (hx0 + sx * 22, H - 8)], [1.2, 1.2], GOLD)
        c.curve([(hx0 + sx * 12, H - 4), (hx0 + sx * 24, H - 3), (hx0 + sx * 21, H + 3), (hx0 + sx * 12, H + 3)], HIDE, R=4, bias=bias)
    # tête
    c.curve([(hx0 - 11, H - 13), (hx0 + 11, H - 13), (hx0 + 15, H - 4), (hx0 + 12, H + 8), (hx0 - 12, H + 8), (hx0 - 15, H - 4)], HIDE, R=12, bias=.04)
    if roar:
        c.curve([(hx0 - 9, H + 12), (hx0 + 10, H + 12), (hx0 + 8, H + 20 + roar * 7), (hx0 - 7, H + 20 + roar * 7)], ramp("16060e", "400c18", "7a1824", "b03434"), R=5)
        for k in (-6, 6): c.poly([(hx0 + k - 2, H + 21 + roar * 5), (hx0 + k, H + 14 + roar * 4), (hx0 + k + 2, H + 21 + roar * 5)], HORN, R=2)
    c.curve([(hx0 - 10, H + 4), (hx0 + 11, H + 4), (hx0 + 14, H + 13), (hx0 + 7, H + 18), (hx0 - 6, H + 18), (hx0 - 13, H + 13)], ramp("2a1420", "7a4a48", "b07c68", "dcae8c", "f8dcb8"), R=8, bias=.02)
    X, Y = round(hx0), round(H)
    for s_ in (-1, 1):
        ex = X + s_ * 7 - (2 if s_ < 0 else 1)
        c.rect(ex - 1, Y - 3, 6, 4, "16060e"); c.rect(ex, Y - 2, 4, 2, "ffcf3c"); c.rect(ex + 1, Y - 2, 2, 2, "ffffff")
        c.limb([(X + s_ * 2.5, Y - 4), (X + s_ * 12, Y - 8)], [1.7, 1.4], EMBER, flat=2)
        c.rect(X + s_ * 6 - 1, Y + 9, 3, 3, "2a0c18")
    if not roar:
        c.px([(X + k, Y + 15) for k in range(-6, 8)], "2a1420")
        for k in (-7, 8): c.poly([(X + k - 1.6, Y + 15), (X + k, Y + 9), (X + k + 1.6, Y + 15)], HORN, R=2)
    for k in range(9):
        t = pi * k / 8
        c.px([(X + .5 + cos(t) * 4.5, Y + 12 + sin(t) * 6), (X + .5 + cos(t) * 3.6, Y + 12 + sin(t) * 5)], "ffcf55" if k > 3 else "fff3a8")
    c.poly([(X - 4, Y - 13), (X + .5, Y - 19), (X + 5, Y - 13), (X + .5, Y - 8)], GOLD, R=3); c.rect(X, Y - 14, 2, 3, "ec5244")
    # bras droit sur la hampe
    c.limb([(cx + 25, y - 34), (cx + 38 + arm * 2, y - 24 - max(0, -arm) * 12), (hx_ - 1, hy)], [10.5, 9.5, 8], HIDE, bias=.05)
    ex, ey = (cx + 38 + arm * 2) * .4 + hx_ * .6, (y - 24 - max(0, -arm) * 12) * .4 + hy * .6
    c.limb([(ex, ey), (hx_ - 1, hy - 1)], [9, 8.4], PLATE, bias=.04, R=8)
    pauldron(1, .05)
    c.ell(hx_ + 1, hy + 1, 7, 6.6, HIDE, bias=.05)
    c.px([(round(hx_) + 3 + j, round(hy) + k) for k in (-2, 1, 4) for j in range(4)], "1e0c1c")
    return c.image("0a0814")


def monsters(k):
    if k == 0:
        f = []
        for i in range(6):
            u = max(0, sin(T * i / 6)) * 11
            f.append(jiangshi(sq=.14 if i in (4, 5) else -.03 * (u > 3), up=u, sway=[0, -1, -2, 0, 2, 1][i]))
        sheet(f, f"{OUT}/jiangshi_walk.png")
        sheet([jiangshi(.1, 0, -.8, -1), jiangshi(0, 3, .4, 1), jiangshi(.06, 0, 1.2, 2), jiangshi(0, 0, .4, 0)], f"{OUT}/jiangshi_attack.png")
    elif k == 1:
        sheet([fox(T * i / 6) for i in range(6)], f"{OUT}/renarde_walk.png")
        sheet([fox(.3, 0, 1), fox(1.2, .5), fox(1.6, 1), fox(.6, .2)], f"{OUT}/renarde_attack.png")
    elif k == 2:
        sheet([clay(T * i / 8) for i in range(8)], f"{OUT}/terracotta_walk.png")
        sheet([clay(.3, -.5, -2), clay(.4, .3, 3), clay(.5, 1, 5), clay(.4, .6, 2)], f"{OUT}/terracotta_attack.png")
    elif k == 3:
        sheet([bull(T * i / 8) for i in range(8)], f"{OUT}/taureau_walk.png")
    else:
        sheet([bull(.2, -.55, .3), bull(.3, -.8, .7, -2), bull(.4, .55, 1, 4), bull(.4, 1, 1, 8), bull(.3, .5, .3, 3)], f"{OUT}/taureau_attack.png")


def _run(j):
    f, a = j
    f(a)


if __name__ == "__main__":
    from multiprocessing import Pool
    jobs = [(monsters, 4), (monsters, 3)] + [(hero_kind, k) for k in ("jian", "baton", "guandao")] + [(monsters, k) for k in range(3)]
    with Pool() as p:
        p.map(_run, jobs, 1)
