"""Le héros : sabreur errant au chapeau de paille, trois armes."""
from math import sin, cos, pi, radians
from flat import *

T = 2 * pi
#            trait      creux     ombre     ton       lumière
INK = ramp("0d0a12", "18141f", "231e2e", "352f45", "544c68")
COAT = ramp("0d0a12", "161a2c", "202842", "303c60", "4a5c88")
PANT = ramp("0d0a12", "1c1824", "2a2534", "3e384c", "5a5268")
RED = ramp("240810", "5c1420", "8c2028", "c0392f", "e2653f")
SKIN = ramp("3a1a1e", "8c4a3c", "c47a58", "f0b48a", "ffd8b4")
STRAW = ramp("20120e", "5a3a20", "8a5e30", "c0904a", "e4bc70")
WRAP = ramp("241a20", "6a5a58", "988880", "ccbca8", "eee2cc")
GOLD = ramp("2a160c", "6e401a", "a86a24", "e0a83c", "ffe08a")
BOOT = ramp("0d0a12", "17131c", "221c28", "342c3a", "4c4252")
STEEL = ramp("12141e", "4a566e", "7c8ca4", "b4c4d4", "eef6fa")
WOOD = ramp("140c0e", "3a2420", "583830", "7c5444", "9c7058")
LACQ = ramp("1c0a0c", "4c1618", "742420", "a43c2c", "cc6040")
JADE = ramp("0a1c1a", "1c5444", "2c7c5c", "50b080", "98e4b0")
FLAME = ramp("2c0c0c", "8c2418", "cc4824", "f08c34", "ffdc80")
PAPER = ramp("3a2010", "9a7030", "c89c48", "ecd07c", "fff0b8")

FACE = [".kkk...kkk.",
        "..kk...kk..",
        "..wk...wk..",
        "..kk...kk..",
        "...........",
        ".....d.....",
        "....mm....."]
FP = {"k": "1a1018", "w": "f8f4ec", "d": "c47a58", "m": "8c4a3c"}


def lantern(c, x, y, s=1.0):
    c.ell(x + .5, y + .5, 4 * s, 3.6 * s, FLAME)
    for q in (-4 * s, 4 * s + 1): c.stroke([(x - 1, y + q), (x + 2, y + q)], "e0a83c")


def weapon(c, kind, x, y, deg, s=1.0):
    a = radians(deg)
    P = lambda f, g=0.0: (x + (cos(a) * f - sin(a) * g) * s, y - (sin(a) * f + cos(a) * g) * s)
    if kind == "jian":
        c.poly([P(3, 1.7), P(27, 1.7), P(32, 0), P(27, -1.7), P(3, -1.7)], STEEL, flat=3)
        c.poly([P(3, 0), P(27, 0), P(31, 0), P(27, -1.7), P(3, -1.7)], STEEL, flat=2, line=False)
        c.stroke([P(8, 1), P(24, 1)], "eef6fa")
        c.limb([P(-5), P(2)], [1.2, 1.2], LACQ, hi=0)
        c.limb([P(2.6, 3.4), P(2.6, -3.4)], [1.2, 1.2], GOLD)
        tx, ty = P(-6); c.lock([(tx, ty), (tx - 1, ty + 4), (tx - 1.5, ty + 8)], 1.4, RED)
    elif kind == "baton":
        c.limb([P(-23), P(26)], [1.6, 1.6], LACQ, sh=1, hi=1)
        for u, v in ((-24, -17), (19, 27)): c.limb([P(u), P(v)], [2, 2], GOLD, sh=1, hi=1)
    else:
        c.limb([P(-21), P(20)], [1.4, 1.4], WOOD, sh=1, hi=0)
        c.limb([P(-22), P(-19)], [1.7, 1.7], GOLD)
        c.poly([P(20, -2), P(27, -4), P(36, -2), P(45, 6), P(38, 6), P(34, 8), P(30, 5), P(27, 8), P(24, 3), P(20, 2)], STEEL, flat=3)
        c.poly([P(20, 2), P(20, .4), P(28, 1), P(36, 3), P(45, 6), P(38, 6), P(34, 8), P(30, 5), P(27, 8), P(24, 3)], STEEL, flat=2, line=False)
        c.stroke([P(25, -3), P(35, -1.6), P(41, 2.5)], "eef6fa")
        c.ell(*P(20), 2.6, 2.6, GOLD)
        tx, ty = P(17); c.lock([(tx, ty), (tx - 1, ty + 5), (tx - 1, ty + 9)], 2, RED)


def hero(kind="jian", b=0.0, lean=0.0, ff=(5, 0), bf=(-4, 0), ang=60, hand=(9, 11), wave=0.0, blow=0.3, blink=False,
         offhand=None, crouch=0.0, shout=False, behind=False, two=None):
    c = Flat(144, 108, 68, 96)
    y = -15 - b + crouch; wx = lean * .4                      # ceinture
    nx, ny = lean, y - 10                                     # cou
    X, Y = round(nx + 1.5 + lean * .2), round(ny - 6)         # visage
    px_, py = nx + hand[0], ny + hand[1]
    s = sin(wave) * 1.6
    if behind: weapon(c, kind, px_, py, ang)
    # queue-de-cheval
    pts = [(X - 6 - t * (4 + 20 * blow), Y - 2 + t * (22 - 15 * blow) + sin(wave - t * 3.4) * 3 * t) for t in (0, .2, .4, .6, .8, 1)]
    c.limb(pts, [2.6, 3.6, 3.8, 3.2, 2.2, .6], INK, hi=1)
    # pans de l'écharpe
    for k, l in ((1, 15), (0, 21)):
        q = [(nx - 4 - l * t * (.5 + .55 * blow), ny + 2 + t * (12 - 9 * blow) + k * 5 * t + sin(wave + k - t * 4) * 2.6 * t) for t in (0, .25, .5, .75, 1)]
        c.poly([(a, h - 2.2 - .5 * i / 4) for i, (a, h) in enumerate(q)] + [(q[-1][0] + 2, q[-1][1])] + [(a, h + 2.2 + .5 * i / 4) for i, (a, h) in reversed(list(enumerate(q)))], RED, dark=k, sh=2)
    # manteau : pan arrière
    c.poly([(wx - 5, y - 2), (wx + 3, y), (1, -6), (-4 - blow * 4 + s * .5, -4 - blow * 2), (-9 - blow * 9 + s, -5 - blow * 5), (-8 - blow * 3, y + 5)], COAT, dark=1, hi=0)
    # bras arrière
    oh = offhand or two or (nx - 8, ny + 11 + b * .3)
    m = ((nx - 5 + oh[0]) / 2 - 1.5, (ny + 3 + oh[1]) / 2 + 1)
    c.limb([(nx - 4, ny + 3), m], [3.2, 3.2], COAT, dark=1, hi=0)
    c.limb([m, oh], [2.6, 2.3], WRAP, dark=1, hi=0)
    c.ell(oh[0], oh[1], 2.4, 2.4, SKIN, hi=0)
    if offhand:
        dx, dy = oh[0] - m[0], oh[1] - m[1]; n = (dx * dx + dy * dy) ** .5 + .01
        c.limb([oh, (oh[0] + dx / n * 5, oh[1] + dy / n * 5)], [1, .7], SKIN, hi=0)
    # jambes : pantalon bouffant, bandes, bottes
    for (fx, li), dk, hip in ((bf, 1, -2.5), (ff, 0, 2.5)):
        kx, ky = (wx + hip + fx) / 2 + 1.5, (y - 5 - li) / 2 - 1
        c.limb([(kx * .3 + fx * .7, ky * .3 + (-5 - li) * .7), (fx, -3 - li)], [2.4, 2.3], WRAP, dark=dk, hi=0)
        c.limb([(wx + hip, y + 1), (kx, ky)], [4, 4.6], PANT, dark=dk, hi=1 - dk)
        c.poly([(fx - 2.6, -5 - li), (fx + 2.6, -5 - li), (fx + 3, -3 - li), (fx + 6, -1.6 - li), (fx + 6, .4 - li), (fx - 2.8, .4 - li)], BOOT, dark=dk, sh=1, hi=1 - dk)
    # manteau : pan avant, court et fendu
    fl = min(1.0, abs(ff[0] - bf[0]) / 22)
    c.poly([(wx - 6, y - 1), (wx + 6.4, y - 1), (8 + fl * 3 + s * .3, y + 7), (3 + fl * 2, y + 5.5), (1, y + 3), (-3 - fl * 2, y + 7), (-8 - fl * 4 - blow * 2 + s * .4, y + 8 - blow)], COAT)
    c.stroke([(wx + 1, y), (1, y + 3)], "0d0a12")
    # buste
    c.curve([(nx - 6, ny + 1), (nx, ny - 1), (nx + 6, ny + 1), (wx + 6, y - 1), (wx - 6, y - 1)], COAT, sh=3)
    c.stroke([(nx + 4, ny + 4), (wx - 1, y - 2)], "4a5c88")
    # ceinture rouge
    c.poly([(wx - 6.4, y - 3), (wx + 6.6, y - 3), (wx + 6.6, y + .4), (wx - 6.4, y + .4)], RED, sh=1, hi=0)
    c.poly([(wx + 1, y - 3.4), (wx + 4.4, y - 3.4), (wx + 4.4, y + .6), (wx + 1, y + .6)], GOLD, sh=1, hi=1)
    c.poly([(wx - 5, y), (wx - 2, y), (wx - 2.6 + s * .4, y + 7), (wx - 6 + s * .4, y + 6)], RED, sh=1, hi=0)

    # tête : cheveux, oreille, visage
    c.curve([(X - 7, Y - 5), (X + 5, Y - 6), (X + 8, Y), (X + 5, Y + 4), (X - 6, Y + 5), (X - 8, Y)], INK, hi=0)
    c.curve([(X - 3, Y - 4), (X + 6, Y - 4), (X + 8, Y), (X + 7, Y + 4), (X + 3, Y + 6), (X - 2, Y + 5), (X - 4, Y + 1)], SKIN, sh=1, hi=0)
    c.ell(X - 5, Y + 1, 1.7, 2.2, SKIN, hi=0)
    fa = list(FACE)
    if blink: fa[1:4] = ["...........", "...........", ".kkk...kkk."]
    if shout: fa[5:7] = ["....kkk....", "....mmm...."]
    c.art(X - 2, Y - 2, fa, FP)
    c.poly([(X - 4, Y - 5), (X + 8, Y - 5), (X + 8, Y - 1), (X + 6, Y - 3), (X + 4, Y - 2), (X + 2, Y - 3), (X, Y - 1.5), (X - 1.4, Y - 2.4), (X - 2.4, Y + 3), (X - 4, Y + 4)], INK, sh=0, hi=0)
    c.lock([(X - 3, Y), (X - 3.4 - blow, Y + 6), (X - 4 - blow * 3 + s * .4, Y + 11)], 1.4, INK, hi=0)
    # chapeau conique de paille
    t = lean * .25 + s * .15
    ax, ay = X - .5 - t, Y - 17 + abs(t) * .2
    L, Rr = (X - 17, Y - 4 + t * .6), (X + 18, Y - 4.6 - t * .2 + (1 if lean > 3 else 0))
    c.poly([L, (X - 9, Y - 6), (X + 9, Y - 6.4), Rr, (X + 9, Y - 2.2), (X - 8, Y - 1.8)], STRAW, flat=1)
    m = c.poly([(ax - 1, ay), (ax + 1.6, ay), (X + 9, Y - 10), (Rr[0] + 1, Rr[1] - .6), (X + 9, Y - 3.4), (X, Y - 2.8), (X - 9, Y - 3), (L[0] - 1, L[1] - .4), (X - 9.6, Y - 9.6)], STRAW, sh=3, hi=2)
    for u in (-10, -4, 3, 10): c.stroke([(ax, ay + 3), (X + u, Y - 3)], "8a5e30", m)
    c.stroke([(X - 8, Y - 8), (X, Y - 6.6), (X + 8, Y - 8.4)], "8a5e30", m)
    c.ell(ax + .3, ay + .6, 1.6, 1.4, RED, hi=0)
    # grand col d'écharpe rouge, par-dessus le menton
    m = c.curve([(nx - 8, ny), (nx - 3, ny - 2.4), (nx + 4, ny - 2.4), (nx + 8.6, ny), (nx + 7, ny + 4), (nx + 2, ny + 7), (nx - 4, ny + 5)], RED, sh=2, hi=1)
    c.stroke([(nx - 5, ny + 1.6), (nx + 1, ny + 3.4), (nx + 6, ny + 1)], "5c1420", m)
    if not behind: weapon(c, kind, px_, py, ang)
    # bras avant : manche, bandage, poing
    m = ((nx + 5 + px_) / 2 - .5, (ny + 3 + py) / 2 + 2)
    c.limb([m, (px_ - .4, py)], [2.7, 2.4], WRAP, hi=1)
    c.stroke([(m[0] * .5 + px_ * .5 - 1, m[1] * .5 + py * .5 - 2), (m[0] * .5 + px_ * .5 + 1, m[1] * .5 + py * .5 + 2)], "6a5a58")
    c.limb([(nx + 5, ny + 3), m], [3.5, 3.3], COAT, hi=1)
    c.ell(px_ + .4, py, 2.6, 2.5, SKIN, sh=1, hi=0)
    if two: c.ell(two[0], two[1], 2.5, 2.4, SKIN, sh=1, hi=0)
    return c.image()


def with_two(kind, q):
    if kind != "jian" and not q.get("offhand"):
        a = radians(q["ang"]); yy = -15 - q.get("b", 0) + q.get("crouch", 0) - 10
        q["two"] = (q.get("lean", 0) + q["hand"][0] - cos(a) * 9, yy + q["hand"][1] + sin(a) * 9)
    return q


def frames(kind, anim):
    A = lambda ang, hand, lean, crouch, ff, bf, **k: dict(ang=ang, hand=hand, lean=lean, crouch=crouch, ff=(ff, 0), bf=(bf, 0), **k)
    if anim == "idle":
        ang, hand = {"jian": (-34, (10, 10)), "baton": (66, (10, 7)), "guandao": (74, (11, 7))}[kind]
        return [dict(b=round(.8 * sin(T * i / 8)) * 1.0, crouch=1, lean=.5, ff=(7, 0), bf=(-6, 0), wave=T * i / 8, blow=.25, ang=ang, hand=hand, blink=i == 6) for i in range(8)]
    if anim == "run":
        o = []
        for i in range(8):
            p = T * i / 8; foot = lambda q: (cos(q) * 11, max(0, -sin(q)) * 7)
            ang, hand = {"jian": (202, (-7, 8)), "baton": (22, (5, 9)), "guandao": (26, (5, 9))}[kind]
            o.append(dict(b=abs(sin(p)) * 2.4 - 1, lean=5, ff=foot(p), bf=foot(p + pi), wave=p, blow=1, behind=kind == "jian",
                          ang=ang + sin(p * 2) * 3, hand=(hand[0], hand[1] + sin(p * 2)), offhand=(15 + cos(p) * 2, -18) if kind == "jian" else None))
        return o
    if anim == "attack":
        if kind == "jian":
            k = [A(128, (0, -5), -2, 1, 6, -6, blow=.25, offhand=(12, -24)), A(163, (-5, -6), -5, 2, 7, -7, blow=.15, offhand=(13, -24)),
                 A(35, (14, -1), 6, 1, 12, -11, blow=1, shout=True, offhand=(-13, -20)), A(-10, (16, 6), 7, 3, 14, -12, blow=1.15, shout=True, offhand=(-13, -20)),
                 A(-34, (13, 10), 6, 3, 13, -12, blow=.85, offhand=(-12, -18)), A(-34, (11, 11), 3, 1, 9, -7, blow=.4)]
        elif kind == "baton":
            k = [A(130, (4, 3), -2, 1, 7, -7, blow=.25), A(62, (8, 2), 1, 1, 9, -8, blow=.6), A(-4, (12, 6), 6, 2.6, 13, -11, blow=1, shout=True),
                 A(-72, (11, 7), 6, 2.6, 13, -11, blow=1.1, shout=True), A(-150, (9, 6), 4, 2, 11, -9, blow=.8), A(-240, (8, 5), 1.5, 1, 8, -7, blow=.4)]
        else:
            k = [A(118, (2, -5), -3, 1, 6, -7, blow=.25), A(150, (-1, -10), -5, 0, 6, -8, blow=.15, b=1.5), A(42, (12, -3), 6, 2, 14, -11, blow=1, shout=True),
                 A(-16, (14, 6), 8, 4, 16, -13, blow=1.2, shout=True), A(-26, (14, 9), 8, 4.5, 16, -13, blow=.9, shout=True), A(20, (12, 8), 4, 2, 11, -8, blow=.4)]
        return [dict(wave=i * .9, **q) for i, q in enumerate(k)]
    k = [dict(ang=80, hand=(10, 8), crouch=2), dict(ang=100, hand=(-8, 5), b=1.5, blow=.6, offhand=(14, -30)),
         dict(ang=104, hand=(-9, 3), b=3, blow=.95, offhand=(15, -34), shout=True), dict(ang=106, hand=(-9, 3), b=3, blow=1.05, offhand=(15, -34), shout=True),
         dict(ang=102, hand=(-8, 5), b=1.5, blow=.7, offhand=(14, -31)), dict(ang=70, hand=(10, 9), blow=.3)]
    return [dict(wave=i * 1.05, behind=0 < i < 5, ff=(8, 0), bf=(-7, 0), **q) for i, q in enumerate(k)]


def make(job):
    kind, anim, out = job
    sheet([hero(kind, **with_two(kind, q)) for q in frames(kind, anim)], f"{out}/hero_{kind}_{anim}.png")
