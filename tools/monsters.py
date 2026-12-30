"""Bestiaire : jiangshi, esprit-renard, guerrier de terre cuite, Roi-Démon Taureau."""
from hero import *

DEAD = ramp("10181e", "2c4448", "4e7270", "82a496", "c0d8b8")
QING = ramp("0c0b18", "1c1a34", "302e54", "4c4c78", "7a80a8")
MAROON = ramp("1e0812", "46121e", "74222a", "a4403a", "d4745a")
NAIL = ramp("3a2c38", "7c6c74", "bcac9c", "ece0c4", "ffffff")
FOX = ramp("220a14", "5c1c1e", "9c3c24", "d06a30", "f4a85c")
FOXW = ramp("3a2434", "7c6472", "b8a4a8", "e8dcd4", "ffffff")
SPIRIT = ramp("0c1450", "2040b8", "2f86f0", "74d0ff", "f0ffff")
CLAY = ramp("1c100e", "4a2c22", "7a4e36", "a87850", "d8ac7c")
CLAYD = ramp("160c0e", "32201e", "553830", "7c5644", "a88062")
IRON = ramp("0a0810", "1c1a26", "34313f", "56525e", "8c8890")
BRONZE = ramp("1a100e", "46301c", "7c582c", "b48a44", "ecd084")
HIDE = ramp("14060e", "38121a", "661f22", "98382c", "c8644a")
MANE = ramp("080608", "181014", "2c1e20", "48342e", "705444")
HORN = ramp("20161a", "54443e", "94806a", "d0bc94", "fff4d4")
EMBER = ramp("3c0810", "8c1a18", "dc4420", "ff9430", "ffe890")
MUZZLE = ramp("14060a", "3a181a", "602c28", "8e4e3c", "bc8060")


def jiangshi(sq=0.0, up=0.0, arm=0.0, sway=0.0, p=0.0):
    c = Art(120, 108, 50, 96)
    h = 1 - sq; y = -up; s = sin(p) * 1.6 + sway
    for x, b in ((-6, -.12), (5, 0)):
        c.curve([(x - 4, y - 8), (x + 3, y - 8), (x + 8, y - 3), (x + 8, y - .3), (x - 4, y - .3)], BOOT, R=3.6, bias=b)
        c.limb([(x - 4, y - .4), (x + 7.4, y - .4)], [.7, .7], SILK, line=False, flat=1)
    hip = y - 6
    # natte
    H = y - 52 * h; hx0 = 4
    c.limb([(-8 + hx0, H + 6), (-13 + s * .6, H + 18), (-14 + s * 1.4, H + 32), (-13 + s * 2, H + 42)], [3, 2.6, 2, .8], INK, tex="line", dirn=70, fr=.3, am=.2)
    c.lock([(-13 + s * 2, H + 41), (-14 + s * 2.4, H + 47)], 1.5, RED)
    # tunique : ourlet en lambeaux, plis tombants
    hem = [(12 + s, hip - 1), (9 + s, hip + 4), (7 + s, hip - 3), (4 + s, hip + 2), (1 + s, hip - 1), (-3 + s, hip + 4), (-5 + s, hip - 2), (-9 + s, hip + 2), (-12 + s, hip - 4), (-15 + s, hip + 1)]
    c.poly([(-8 + 3, y - 41 * h), (8 + 3, y - 41 * h), (12, y - 26 * h), (13 + s * .5, y - 14)] + hem + [(-13, y - 18 * h), (-9, y - 32 * h)], QING, R=9, tex="fold", piv=(3, y - 46 * h), fr=3.4, am=.17, bias=-.02)
    m = c.poly([(-13 + s * .8, hip - 6), (12.6 + s * .8, hip - 6), (12.8 + s, hip - 3), (-14 + s, hip - 3)], BRONZE, R=2, line=False, bias=-.05, tex="line", dirn=0, fr=.25, am=.16)
    # empiècement brodé (grue)
    q = round(y - 24 * h)
    c.poly([(-4, q - 7), (8, q - 7), (8.6, q + 6), (-4.4, q + 6)], BRONZE, R=2, bias=-.02)
    c.poly([(-2.6, q - 5.4), (6.6, q - 5.4), (7, q + 4.4), (-3, q + 4.4)], MAROON, R=3, line=False)
    c.art(-2, q - 4, ["...w.....", "...ww..g.", ".w.www.g.", ".wwwwwg..", "..wwww...", "...ww.g..", "..w.w..g."], {"w": "ece0c4", "g": "b48a44"})
    for k in range(4):
        c.px([(10, q - 12 + k * 7)], "ecd084")
    # bras tendus, manches rongées
    for dy, b, l in ((-3, -.16, -3), (2, .05, 0)):
        sy = y - 36 * h + dy
        ex, ey = 27 + arm * 8 + l, sy - 1 + arm * 7
        c.poly([(-2 + dy, sy - 5), (8, sy - 5.4), (ex, ey - 5), (ex + 1.6, ey - 1), (ex - .6, ey + 3), (ex + .6, ey + 8), (ex - 3.4, ey + 6), (ex - 5, ey + 11), (ex - 8, ey + 6), (12, sy + 7), (0, sy + 6)], QING, R=5.5, tex="line", dirn=25, fr=.17, am=.17, bias=b + .02)
        c.limb([(ex + .6, ey - 4.4), (ex + .4, ey + 2.6)], [1, 1], MAROON, bias=b, line=False)
        c.limb([(ex + 1, ey), (ex + 5, ey)], [2.7, 3], DEAD, bias=b)
        for g, w in ((-2.4, 0), (-.4, 1.4), (1.6, 1), (3.2, -.6)):
            c.limb([(ex + 6, ey + g * .8), (ex + 10 + w, ey + g + .4)], [1.1, .9], DEAD, bias=b + .04)
            c.lock([(ex + 10 + w, ey + g + .4), (ex + 14 + w, ey + g + 1), (ex + 18 + w + arm * 3, ey + g + 3.4)], 1, NAIL, line=False)
    # tête émaciée
    c.limb([(3, y - 42 * h), (hx0, H + 7)], [3.6, 3.6], DEAD, bias=-.2)
    c.curve([(hx0 - 10, H - 8), (hx0 + 6, H - 10), (hx0 + 12, H - 3), (hx0 + 11, H + 3), (hx0 + 9, H + 9), (hx0 + 3, H + 12), (hx0 - 3, H + 10), (hx0 - 6, H + 5), (hx0 - 11, H + 1)], DEAD, R=9, bias=.03, con=1.15)
    c.poly([(hx0 - 12, H - 1), (hx0 - 9, H - 3), (hx0 - 7, H + 1), (hx0 - 8, H + 5), (hx0 - 11, H + 4)], DEAD, R=2.4)
    X, Y = round(hx0), round(H)
    c.art(X - 4, Y - 4, ["dddd.....dddd.", ".kkkd...dkkkk.", ".krrk...krrkk.", ".kryk...kyrk..", "..kkd...dkk...", "d....ds.....d.", ".d...kk....dd.", "..d......d....",
                         ".kkkkkkkkkkk..", ".wkwkkkwkwkk..", ".w.kkkkk.w.k..", "...sssss......"], {"k": "10181e", "d": "2c4448", "r": "e02c24", "y": "ffd060", "s": "4e7270", "w": "fff4d4"})
    # coiffe : bord retroussé, calotte, plume et perle
    c.poly([(hx0 - 17, H - 8), (hx0 - 13, H - 13), (hx0 - 2, H - 11), (hx0 + 8, H - 13), (hx0 + 17, H - 9), (hx0 + 15, H - 5), (hx0 + 6, H - 7), (hx0 - 5, H - 6), (hx0 - 14, H - 3.6)], INK, R=3.6, tex="fur", am=.12, bias=.02)
    c.curve([(hx0 - 11, H - 12), (hx0 - 6, H - 20), (hx0 + 3, H - 21), (hx0 + 10, H - 13), (hx0, H - 10.6)], MAROON, R=7, tex="fold", piv=(hx0 - 1, H - 24), fr=2.4, am=.17)
    c.lock([(hx0 - 2, H - 21), (hx0 - 10, H - 24 + s * .4), (hx0 - 19, H - 22 + s), (hx0 - 25, H - 16 + s * 1.6)], 2.1, JADE, tex="line", dirn=0, fr=.4, am=.16, bias=-.1)
    c.limb([(hx0 - 1.4, H - 21), (hx0 - 1.4, H - 24)], [1.9, 1.4], BRONZE); c.ell(hx0 - 1.4, H - 26, 1.8, 1.8, RED, bias=.06)
    # talisman collé au front, qui se soulève
    t = s * .9 + arm * 3
    c.poly([(hx0 + 1, H - 10), (hx0 + 7, H - 10.4), (hx0 + 7.6 + t * .4, H - 1), (hx0 + 7 + t, H + 7), (hx0 + 4.6 + t, H + 6), (hx0 + 1.4 + t, H + 8), (hx0 + 1.4 + t * .4, H - 1)], PAPER, R=4, bias=-.02)
    c.art(X + 3, Y - 8, ["rrr", ".r.", "rrr", "r.r"], {"r": "9e1e2a"}); c.art(X + 3 + round(t * .4), Y - 3, [".r.", "rrr", ".r."], {"r": "9e1e2a"}); c.art(X + 3 + round(t * .8), Y + 1, ["r.r", ".r.", "r.."], {"r": "9e1e2a"})
    return c.image(rim="3c6c94")


def flame(c, x, y, p, r=5.0):
    pts = [(x - r * .7, y + r * .5), (x - r, y - r * .3), (x - r * .5 + sin(p) * 1.4, y - r * 1.1), (x - r * .1, y - r * .7), (x + r * .3 + sin(p + 1) * 2, y - r * 2), (x + r * .6, y - r * .6), (x + r, y), (x + r * .5, y + r * .8), (x, y + r)]
    c.poly(pts, SPIRIT, R=r, bias=-.05); c.ell(x, y + r * .1, r * .45, r * .5, SPIRIT, line=False, flat=4)


def fox(p=0.0, bite=0.0, pre=0.0):
    c = Art(140, 100, 70, 88)
    g = sin(p); y = -23 - max(0, g) * 7 + pre * 5
    st = cos(p) * 12; bx = bite * 12 - pre * 6
    fu = dict(tex="fur", am=.13)
    for k, (a, l) in enumerate(((66, 38), (40, 42), (15, 36))):
        w = sin(p + k * 1.1) * 8; P = []
        for i in range(8):
            t = i / 7; q = radians(180 - a - w * t + 22 * sin(t * 3.1))
            P.append((bx - 17 + cos(q) * l * t, y - 5 - sin(q) * l * t))
        R_ = [2, 3.4, 5, 6.2, 6.6, 5.6, 3.8, 1.4]; up, dn = [], []
        for i in range(8):
            q0, q1 = P[max(0, i - 1)], P[min(7, i + 1)]; dx, dy = q1[0] - q0[0], q1[1] - q0[1]; n = (dx * dx + dy * dy) ** .5 + 1e-6
            up.append((P[i][0] + dy / n * R_[i], P[i][1] - dx / n * R_[i])); dn.append((P[i][0] - dy / n * R_[i], P[i][1] + dx / n * R_[i]))
        c.shag(up + dn[::-1], FOX, amp=1.7, step=4, seed=k, R=5, bias=-.05 * (2 - k), **fu)
        c.shag(up[5:] + dn[5:][::-1], FOXW, amp=1.2, step=3, seed=k, R=4, line=False, bias=-.04, **fu)
        flame(c, P[7][0], P[7][1] - 2, p * 2 + k, 3.8)
    for x, q, b in ((13, -st, -.2), (-14, st, -.2), (16, st, 0), (-11, -st, 0)):
        li = max(0, q * .4); bk = x < 0
        kx, ky = bx + x + q * .5 + (-5 if bk else 2), y + 13 - li
        c.limb([(bx + x, y + 4), (kx, ky), (bx + x + q - (1 if bk else 0), -4 - li)], [5.4 if bk else 4.2, 2.6, 2], FOX, bias=b, **fu)
        c.limb([((kx + bx + x + q) / 2, (ky - 4 - li) / 2), (bx + x + q, -4 - li), (bx + x + q + 3.4, -2 - li)], [2.2, 2.2, 1.9], INK, bias=b)
        c.px([(bx + x + q + 4, -1 - li), (bx + x + q + 2, -1 - li)], "bcac9c")
    c.shag([(bx - 21, y - 4), (bx - 12, y - 9), (bx, y - 8), (bx + 12, y - 12), (bx + 21, y - 6), (bx + 18, y + 7), (bx + 6, y + 6), (bx - 5, y + 3), (bx - 17, y + 7)], FOX, amp=1.5, step=4, R=8, con=1.1, **fu)
    c.shag([(bx + 11, y - 6), (bx + 22, y - 6), (bx + 21, y + 6), (bx + 14, y + 13), (bx + 9, y + 5)], FOXW, amp=2, step=3, R=5, line=False, bias=-.05, **fu)
    c.lock([(bx - 14, y - 6), (bx - 6, y - 3), (bx + 1, y - 5), (bx + 5, y - 1)], 1.1, SPIRIT, line=False); c.lock([(bx - 12, y - 1), (bx - 7, y + 1), (bx - 2, y - 1)], .9, SPIRIT, line=False)
    X0, H = bx + 25 + bite * 5, y - 16 + pre * 4 + bite * 5
    for e, b in ((-8, -.14), (3, .04)):
        c.poly([(X0 + e - 4, H - 5), (X0 + e - 5, H - 17), (X0 + e - 3.4, H - 24), (X0 + e + 2, H - 17), (X0 + e + 7, H - 8)], FOX, R=4, bias=b)
        c.poly([(X0 + e - 1.4, H - 9), (X0 + e - 2.4, H - 18), (X0 + e + 1, H - 14), (X0 + e + 3.4, H - 9)], INK, R=2, line=False)
    c.shag([(X0 - 13, H - 5), (X0 - 3, H - 12), (X0 + 8, H - 8), (X0 + 12, H - 1), (X0 + 9, H + 9), (X0 - 3, H + 12), (X0 - 13, H + 8)], FOX, amp=1.8, step=4, R=9, seed=3, **fu)
    c.shag([(X0 - 11, H + 4), (X0 - 2, H + 2), (X0 + 7, H + 4), (X0 + 4, H + 11), (X0 - 5, H + 13)], FOXW, amp=2, step=3, R=5, line=False, bias=-.05, **fu)
    if bite:
        c.poly([(X0 + 3, H + 7), (X0 + 19, H + 8), (X0 + 17, H + 8 + 9 * bite), (X0 + 8, H + 9 + 10 * bite), (X0 + 1, H + 11)], MAROON, R=4, bias=-.05)
        c.poly([(X0 + 1, H + 9 + 7 * bite), (X0 + 9, H + 8 + 8 * bite), (X0 + 17, H + 6 + 8 * bite), (X0 + 14, H + 11 + 8 * bite), (X0 + 4, H + 12 + 8 * bite)], FOXW, R=3)
        for t in (7, 12, 16): c.lock([(X0 + t, H + 7), (X0 + t, H + 12)], 1.2, NAIL, line=False)
        for t in (8, 13): c.lock([(X0 + t, H + 9 + 8 * bite), (X0 + t + .4, H + 5 + 6 * bite)], 1, NAIL, line=False)
    c.poly([(X0 + 2, H - 4), (X0 + 11, H - 2), (X0 + 20, H + 3), (X0 + 21, H + 6), (X0 + 17, H + 8), (X0 + 6, H + 8), (X0 + 1, H + 5)], FOX, R=5, bias=.06)
    c.poly([(X0 + 3, H + 5), (X0 + 12, H + 4), (X0 + 20, H + 6), (X0 + 17, H + 9), (X0 + 6, H + 9.4)], FOXW, R=3, line=False)
    X, Y = round(X0), round(H)
    c.art(X + 18, Y + 1, ["kkk", "kwkk", "kkkk", ".kk."], {"k": "0a0912", "w": "646c94"})
    c.art(X - 4, Y - 7, [".rr.....r...", "..rr...rr...", "kk.r..rr....", ".kkkk..r.kk.", "..kbck..kbk.", "...kwbk.kck.", "....kkk.kk..", "..rr........", "rr..r......."], {"k": "14060e", "b": "2f86f0", "c": "f0ffff", "w": "74d0ff", "r": "c42028"})
    c.px([(X - 1, Y + 8), (X + 5, Y + 7)], "7c6472")
    return c.image(rim="3f78d8")


def crackle(c, m, pts, glow=False):
    """Fissures : pixels sombres sur une pièce de terre cuite, parfois incandescentes."""
    for i, (x, y) in enumerate(pts):
        X, Y = int(round(x + c.ox)), int(round(y + c.oy))
        if 0 <= X < c.w and 0 <= Y < c.h and m[Y, X]:
            c.px([(x, y)], ("ffb644" if i % 3 else "f06424") if glow else "1c100e")


def clay(p=0.0, arm=0.0, lean=0.0):
    c = Art(150, 116, 64, 102)
    b = abs(sin(p)) * 2.4; y = -25 - b; l = sin(p) * 10; lean = lean * 1.5 + 4
    s = sin(p + .6)
    # cape déchirée dans le dos
    c.poly([(lean - 10, y - 24), (lean + 2, y - 24), (-6 + s, y - 2), (-10 + s * 2, y + 14), (-13 + s * 2, y + 7), (-17 + s * 3, y + 15), (-19 + s * 2, y + 4), (-23 + s * 3, y + 7), (-17, y - 10)], MAROON, R=5, tex="fold", piv=(lean - 4, y - 30), fr=3.4, am=.17, bias=-.14)
    a = radians(72 - arm * 104)
    hx_, hy = 17 + lean + arm * 9, y - 9 + arm * 3
    P = lambda f, g: (hx_ + cos(a) * f - sin(a) * g, hy - sin(a) * f - cos(a) * g)
    # sabre dao ébréché
    c.limb([P(-10, 0), P(4, 0)], [1.8, 1.8], WOOD, tex="line", dirn=-(72 - arm * 104), fr=.4, am=.2)
    c.poly([P(5, -2.4), P(20, -3.6), P(36, -3), P(46, 5), P(37, 7), P(33, 5), P(29, 6), P(22, 4.4), P(19, 5), P(12, 3), P(5, 2.6)], STEEL, R=4, bias=-.10)
    c.poly([P(5, -2.4), P(20, -3.6), P(36, -3), P(46, 5), P(36, .4), P(20, -.8), P(5, -.6)], STEEL, flat=3, line=False)
    c.limb([P(10, 1), P(24, 1.4), P(34, 3)], [.5, .6, .4], STEEL, flat=1, line=False)
    c.poly([P(4, 5), P(6, 4), P(6, -4), P(4, -5), P(2.6, 0)], BRONZE, R=2.4); c.ell(*P(-11, 0), 2.8, 2.8, BRONZE); c.ell(*P(-11, 0), 1.1, 1.1, INK, line=False)
    c.lock([P(-12, 0), (P(-12, 0)[0] - 2, P(-12, 0)[1] + 6), (P(-12, 0)[0] - 1 + s, P(-12, 0)[1] + 12)], 1.6, RED)
    for x, q, bi in ((-7, -l, -.17), (7, l, 0)):
        li = max(0, q) * .5
        kx, ky = x + q * .6 + 3, (y - 6) / 2 - li
        c.limb([(x + lean * .3, y), (kx, ky), (x + q, -9 - li)], [6.4, 5.4, 4], CLAYD, tex="line", dirn=60, fr=.2, am=.16, bias=bi)
        m = c.curve([(kx - 4, ky - 3), (kx + 3.6, ky - 4), (x + q + 4, -8 - li), (x + q - 4, -8 - li)], CLAY, R=4, bias=bi, tex="lamel")
        c.curve([(x + q - 5, -8 - li), (x + q + 4, -8 - li), (x + q + 10, -3 - li), (x + q + 9, -.3 - li), (x + q - 5, -.3 - li)], CLAYD, R=4, bias=bi)
        c.limb([(x + q - 4.6, -7.4 - li), (x + q + 4, -7.6 - li)], [.9, .9], BRONZE, bias=bi - .05)
    # bras gauche pendant, poing serré
    c.limb([(-11 + lean, y - 19), (-18 + lean * .5, y - 9), (-15 - l * .3, y + 1)], [5.4, 4.8, 3.6], CLAY, bias=-.12, con=1.2)
    c.limb([(-17.4 + lean * .4, y - 6), (-15.4 - l * .28, y - 1)], [4.6, 4.2], CLAYD, bias=-.08, tex="line", dirn=80, fr=.35, am=.2)
    c.ell(-14.6 - l * .32, y + 4, 4, 3.8, CLAY, bias=-.06); c.px([(-16 - l * .32, y + 5), (-14 - l * .32, y + 6), (-12 - l * .32, y + 5)], "1c100e")
    # jupe de plaques, cuirasse lamellaire
    c.poly([(-11, y - 4), (12, y - 4), (16, y + 7), (13, y + 11), (9, y + 8), (6, y + 13), (2, y + 9), (-3, y + 13), (-6, y + 8), (-11, y + 11), (-15, y + 6)], CLAYD, R=7, tex="lamel", bias=.0)
    c.poly([(0, y), (6, y), (7 + s, y + 14), (3 + s, y + 18), (-1 + s, y + 13)], RED, R=3, tex="line", dirn=0, fr=.25, am=.15, bias=-.08)
    m = c.curve([(-12 + lean, y - 23), (12 + lean, y - 24), (14 + lean * .7, y - 11), (12, y + 1), (-11, y + 1), (-13 + lean * .7, y - 10)], CLAY, R=11, tex="lamel", con=1.15)
    crackle(c, m, [(-4 + lean + k * .8 + (k % 3), y - 20 + k * 1.1) for k in range(12)], True)
    crackle(c, m, [(4 + lean - k * .5 + (k % 2) * 2, y - 12 + k) for k in range(9)])
    c.poly([(-12, y - 4), (13, y - 4), (13, y + .8), (-12, y + .8)], RED, R=3, tex="line", dirn=78, fr=.3, am=.14, bias=-.06)
    c.poly([(0, y - 5), (7, y - 5), (8, y - 1), (3.6, y + 3), (-1, y - 1)], BRONZE, R=3); c.px([(2, y - 2), (5, y - 2)], "1a100e"); c.px([(3, y), (4, y)], "1a100e")
    # écharpe nouée
    c.poly([(-10 + lean, y - 26), (11 + lean, y - 27), (9 + lean, y - 21), (3 + lean, y - 18), (-1 + lean, y - 20), (-8 + lean, y - 20)], RED, R=3.4, tex="line", dirn=70, fr=.26, am=.16, bias=-.03)
    # tête : visage de statue, moustache, chignon attaché
    H = y - 35; x0 = lean * 1.15 + 3
    c.curve([(x0 - 11, H - 9), (x0 + 6, H - 12), (x0 + 13, H - 5), (x0 + 12, H + 3), (x0 + 10, H + 9), (x0 + 4, H + 13), (x0 - 3, H + 11), (x0 - 10, H + 5)], CLAY, R=10, bias=.05, con=1.1)
    c.poly([(x0 - 11, H - 2), (x0 - 8, H - 4), (x0 - 6, H), (x0 - 7, H + 5), (x0 - 10, H + 4)], CLAY, R=2.4)
    hh = dict(tex="hair", fr=.4, am=.17)
    c.poly([(x0 - 14, H + 3), (x0 - 14, H - 9), (x0 - 5, H - 16), (x0 + 6, H - 15), (x0 + 13, H - 8), (x0 + 13, H - 4), (x0 + 5, H - 7), (x0 - 3, H - 6), (x0 - 7, H - 3), (x0 - 9, H + 3), (x0 - 12, H + 8)], CLAYD, R=7, dirn=60, bias=-.04, **hh)
    c.curve([(x0 - 6, H - 15), (x0 - 8, H - 21), (x0 - 2, H - 26), (x0 + 4, H - 22), (x0 + 3, H - 15)], CLAYD, R=5, dirn=0, **hh)
    c.limb([(x0 - 6.4, H - 16), (x0 + 4, H - 17)], [1.7, 1.7], RED, bias=-.04)
    for k in (0, 1): c.lock([(x0 - 6, H - 16), (x0 - 13, H - 15 + k * 3), (x0 - 19 + s, H - 10 + k * 5)], 1.6, RED, bias=-.1)
    X, Y = round(x0), round(H)
    c.art(X - 3, Y - 5, ["kkk......kkk.", ".kkkk...kkkk.", "...kkk.kkk...", ".kkkk...kkkk.", ".kyfk...kyfk.", "..kk..s..kk..", "......s......", ".....ss......",
                         "..kkkk.kkkk..", ".kk.kkkkk.kk.", "kk..k...k..kk", "...k.kkk.k...", ".....ddd.....", "......k......", "......k......"], {"k": "1c100e", "y": "fff2a8", "f": "ff8430", "s": "4a2c22", "d": "4a2c22"})
    crackle(c, c.part == c.part, [(x0 - 8, H - 4), (x0 - 7, H - 3), (x0 - 7, H - 2), (x0 - 6, H - 1), (x0 - 7, H), (x0 - 6, H + 1), (x0 - 5, H + 2), (x0 - 5, H + 3), (x0 - 4, H + 4)], True)
    # bras droit, épaulières
    c.limb([(11 + lean, y - 19), (18 + lean, y - 13), (hx_ - 1, hy)], [5.6, 5, 3.6], CLAY, bias=.02, con=1.2)
    c.limb([((18 + lean) * .4 + hx_ * .6, (y - 13) * .4 + hy * .6), (hx_ - 1.6, hy - .4)], [4.6, 4], CLAYD, tex="line", dirn=20, fr=.35, am=.2, bias=.04)
    for sx, bi in ((-12, -.1), (12, .05)):
        m = c.curve([(sx + lean - 8, y - 17), (sx + lean - 6, y - 25), (sx + lean + 5, y - 26), (sx + lean + 8, y - 18), (sx + lean + 5, y - 12), (sx + lean - 5, y - 12)], CLAY, R=6, tex="lamel", bias=bi)
        c.limb([(sx + lean - 6, y - 12.4), (sx + lean + 6, y - 12.4)], [1, 1], BRONZE, bias=bi)
        crackle(c, m, [(sx + lean - 2 + k, y - 22 + k * 1.3) for k in range(5)], sx > 0)
    c.ell(hx_, hy, 3.8, 3.7, CLAY, bias=.05); c.px([(hx_ + 2, hy - 1), (hx_ + 2, hy + 1), (hx_ + 1, hy + 3)], "1c100e")
    return c.image(rim="6a5a94")


BULL = ["kkkkk...........kkkkk",
        "kkkkkkkk.....kkkkkkkk",
        ".kkkkkkkkk.kkkkkkkkk.",
        "..koyyyykkkkkyyyyok..",
        "..kooywwyk.kywwyook..",
        "...kooyykk.kkyyook...",
        "....kkkkk...kkkkk....",
        ".....r.r.....r.r.....",
        "......r.......r......"]


def bull(p=0.0, arm=0.0, roar=0.0, crouch=0.0):
    c = Art(380, 280, 160, 258)
    b = abs(sin(p)) * 4; y = -66 - b + crouch * 1.5 + 4; l = sin(p) * 14
    cx = arm * 9 + 5; w = sin(p + .8) * 5; br = sin(p * 2) * 1.2
    # cape en lambeaux
    c.poly([(cx - 36, y - 66), (cx + 30, y - 66), (44 + w, y - 8), (50 + w * 1.6, -22), (41 + w, -28), (37 + w * 1.4, -10), (28 + w, -22), (22 + w, -8), (12 + w, -20), (2 + w, -7), (-8 + w, -19), (-18 + w * 1.2, -5), (-26 + w, -18), (-38 + w * 1.4, -6), (-42 + w, -24), (-54 + w * 1.6, -16), (-50, y - 14)],
           MAROON, R=16, tex="fold", piv=(cx, y - 96), fr=5.5, am=.17, bias=-.16)
    # guandao démoniaque
    ang = 74 - arm * 100; a = radians(ang)
    hx_, hy = cx + 58 + arm * 18, y - 26 + arm * 9 - max(0, -arm) * 32
    P = lambda f, g: (hx_ + cos(a) * f - sin(a) * g, hy - sin(a) * f - cos(a) * g)
    c.limb([P(-74, 0), P(48, 0)], [3.2, 3.2], LACQ, tex="line", dirn=-ang, fr=.11, am=.16)
    for f in range(-60, 45, 13): c.limb([P(f, 3.4), P(f + 1, -3.4)], [1, 1], BRONZE, line=False, bias=-.04)
    c.poly([P(-86, 0), P(-76, 5), P(-70, 0), P(-76, -5)], STEEL, R=4, bias=-.05); c.limb([P(-73, 0), P(-68, 0)], [4.4, 4.4], BRONZE)
    tx, ty = P(41, 0)
    for k in (-7, -3, 1, 5): c.lock([(tx, ty), (tx + k * .6, ty + 12), (tx + k + w * .5, ty + 23 + (k % 3) * 2)], 3.2, RED, bias=-.03 * (k % 2), tex="line", dirn=0, fr=.4, am=.12)
    c.poly([P(48, -6), P(60, -14), P(78, -13), P(97, -4), P(111, 11), P(118, 25), P(105, 19), P(98, 25), P(90, 17), P(83, 27), P(74, 16), P(67, 25), P(60, 12), P(48, 7)], STEEL, R=9, bias=-.10, con=1.15)
    c.poly([P(48, -6), P(60, -14), P(78, -13), P(97, -4), P(111, 11), P(118, 25), P(104, 10), P(92, 1), P(77, -6), P(61, -7), P(49, -1)], STEEL, flat=3, line=False)
    c.limb([P(60, -13.4), P(78, -12.4), P(97, -3.4), P(110, 11)], [.7] * 4, STEEL, flat=4, line=False)
    c.limb([P(56, 2), P(70, 4), P(82, 8), P(94, 10), P(102, 14)], [.9, 1.3, 1.1, .9, .5], EMBER, line=False, flat=3); c.limb([P(70, 4), P(74, 10)], [.9, .4], EMBER, line=False, flat=2); c.limb([P(82, 8), P(84, 16)], [.9, .4], EMBER, line=False, flat=2)
    c.shag([P(40, -5), P(50, -9), P(56, -3), P(55, 5), P(48, 9), P(40, 5)], BRONZE, amp=2, step=5, R=6); c.ell(*P(50, -1), 2.2, 2.2, EMBER, bias=.06)
    # jambes
    for x, q, bi in ((-20, -l, -.17), (20, l, 0)):
        li = max(0, q) * .6; kx, ky = x + q * .5 + 3, y / 2 + 2 - li
        c.limb([(x * .8, y), (kx, ky), (x + q, -18 - li)], [17, 14.5, 10], IRON, tex="line", dirn=65, fr=.11, am=.17, bias=bi - .02)
        m = c.poly([(x + q - 12, -36 - li), (x + q - 2, -41 - li), (x + q + 11, -37 - li), (x + q + 12.5, -12 - li), (x + q - 11.5, -12 - li)], IRON, R=9, bias=bi + .07, tex="metal", dirn=0, fr=.5, am=.05, con=1.2)
        c.limb([(x + q - 11.4, -36 - li), (x + q - 2, -40.4 - li), (x + q + 11, -36.6 - li)], [1.4] * 3, BRONZE, bias=bi); c.limb([(x + q - 11, -14 - li), (x + q + 12, -14 - li)], [1.5, 1.5], BRONZE, bias=bi)
        c.poly([(x + q - 1, -34 - li), (x + q + 4, -28 - li), (x + q, -20 - li), (x + q - 5, -28 - li)], BRONZE, R=3, bias=bi); c.ell(x + q - .4, -28 - li, 1.6, 1.8, EMBER, line=False, bias=bi)
        for k in (-13, 12): c.shag([(x + q + k - 4, -14 - li), (x + q + k + 4, -14 - li), (x + q + k + 3, -5 - li), (x + q + k - 3, -5 - li)], MANE, amp=2, step=3, R=4, bias=bi)
        c.curve([(x + q - 13, -13 - li), (x + q + 12, -13 - li), (x + q + 19, -4 - li), (x + q + 17, -.5 - li), (x + q - 13, -.5 - li)], MANE, R=6, bias=bi + .10, con=1.2)
        c.limb([(x + q + 6, -1 - li), (x + q + 3, -10 - li)], [.9, .6], MANE, flat=0, line=False)
    # bras gauche : épaule, biceps, avant-bras veiné, brassard, poing
    fx, fy = cx - 60 - arm * 8, y - 10 - arm * 12 - roar * 20
    ex, ey = cx - 57, y - 34 - roar * 6
    c.limb([(cx - 37, y - 54), (ex, ey), (fx, fy)], [16, 13, 10], HIDE, bias=-.14, con=1.25)
    c.ell(cx - 48, y - 45, 11, 8.6, HIDE, rot=-48, bias=-.08, con=1.3); c.ell((ex + fx) / 2 - 1, (ey + fy) / 2 + 1, 9.6, 8.4, HIDE, bias=-.1, line=False, con=1.3)
    m = c.limb([(ex * .4 + fx * .6, ey * .4 + fy * .6), (fx, fy - 2)], [12.6, 11.4], IRON, bias=-.04, tex="metal", dirn=70, fr=.45, am=.06, R=10)
    c.limb([(fx - 11, fy + .4), (fx + 11, fy - .4)], [1.9, 1.9], BRONZE, bias=-.07)
    for k in (-7, 0, 7): c.lock([(ex * .4 + fx * .6 - 10, ey * .4 + fy * .6 + k * .7), (ex * .4 + fx * .6 - 19, ey * .4 + fy * .6 + k * .9 - 2)], 2.6, HORN, bias=-.1)
    c.curve([(fx - 10, fy + 3), (fx + 9, fy + 2), (fx + 11, fy + 11), (fx + 5, fy + 18), (fx - 6, fy + 18), (fx - 11, fy + 11)], HIDE, R=8, bias=-.08)
    for k in (-5, 0, 5): c.limb([(fx + k, fy + 9), (fx + k - .6, fy + 16)], [.6, .6], HIDE, flat=0, line=False)
    # torse musclé
    c.curve([(cx - 40, y - 62), (cx + 36, y - 62), (cx + 39, y - 36), (27, y), (-27, y), (cx - 41, y - 36)], HIDE, R=20, bias=-.08)
    for sx in (-1, 1):
        c.curve([(cx + sx * 2, y - 56), (cx + sx * 26, y - 59), (cx + sx * 33, y - 47), (cx + sx * 22, y - 36 + br), (cx + sx * 3, y - 38 + br)], HIDE, R=11, bias=.0, con=1.3)
        c.px([(cx + sx * 21 + k, y - 41 + br) for k in range(2)], "38121a")
    c.limb([(cx - 30, y - 50), (cx - 21, y - 45), (cx - 14, y - 47)], [.8, .9, .5], EMBER, line=False, flat=2); c.limb([(cx - 27, y - 44), (cx - 18, y - 40)], [.7, .5], EMBER, line=False, flat=2)      # cicatrices ardentes
    c.shag([(cx - 9, y - 52), (cx + 9, y - 52), (cx + 7, y - 40), (cx, y - 30), (cx - 7, y - 40)], MANE, amp=2.4, step=4, R=6, tex="fur", am=.14, line=False)
    # plastron ventral
    m = c.poly([(cx - 34, y - 34), (cx - 14, y - 31), (cx, y - 25), (cx + 13, y - 31), (cx + 32, y - 34), (30, y + 4), (-30, y + 4)], IRON, R=15, tex="lamel", bias=.08, con=1.3)
    c.limb([(cx - 34, y - 35), (cx - 14, y - 32), (cx, y - 26), (cx + 13, y - 32), (cx + 32, y - 35)], [2.2, 2.2, 2.6, 2.2, 2.2], BRONZE)
    # masque de lion au centre
    mx, my = cx * .7, y - 17
    c.shag([(mx - 12, my - 9), (mx, my - 13), (mx + 12, my - 9), (mx + 13, my + 4), (mx, my + 13), (mx - 13, my + 4)], BRONZE, amp=2.4, step=5, R=9, con=1.2)
    X, Y = round(mx), round(my)
    c.art(X - 7, Y - 5, ["kkk.......kkk", ".kkkk...kkkk.", "..krrk.krrk..", "...kk...kk...", ".....kkk.....", "..k..kkk..k..", ".kkkkkkkkkkk.", ".kwkwkkkwkwk.", "..kwkkkkkwk..", "...kkkkkkk..."], {"k": "1a100e", "r": "ff9430", "w": "fff4d4"})
    # tassettes, ceinture de corde, pagne
    for x, sd in ((-22, 1), (21, 2)):
        c.poly([(x - 15, y), (x + 14, y), (x + 16 + l * .2 + w * .3, y + 24), (x + 8 + l * .2 + w * .3, y + 30), (x + 1 + l * .2 + w * .3, y + 26), (x - 7 + l * .2 + w * .3, y + 31), (x - 16 + l * .2 + w * .3, y + 24)], IRON, R=9, tex="lamel", bias=.04, con=1.2)
        c.limb([(x - 15 + l * .2 + w * .3, y + 23), (x + 1 + l * .2 + w * .3, y + 25.4), (x + 15.4 + l * .2 + w * .3, y + 23)], [1.1] * 3, BRONZE, line=False)
    c.poly([(-9, y), (10, y), (13 + w * .5, y + 30), (9 + w * .7, y + 40), (5 + w * .6, y + 33), (1 + w * .7, y + 43), (-4 + w * .6, y + 34), (-8 + w * .7, y + 39), (-12 + w * .5, y + 28)], RED, R=8, tex="fold", piv=(0, y - 18), fr=5, am=.17, bias=-.05)
    c.limb([(-10.4 + w * .4, y + 24), (12 + w * .4, y + 24)], [.9, .9], BRONZE, line=False)
    c.limb([(-30, y + 1), (0, y + 4), (30, y + 1)], [5, 5.4, 5], BRONZE, tex="line", dirn=40, fr=.17, am=.22, R=5)
    for x in (-19, 19): c.ell(x, y + 3, 5, 5, IRON, bias=.06); c.ell(x, y + 3, 2, 2, EMBER, line=False)
    # crinière noire
    H = y - 75 - roar * 3 + br; h0 = cx + 6 + arm * 4
    for k in range(13):
        t = pi * (1.18 - k / 12 * 1.36); r = 41 + (k % 3) * 6 + sin(w + k) * 1.4
        c.lock([(h0 + cos(t) * 10, H + 3 - sin(t) * 10), (h0 + cos(t + .12) * r * .62, H + 5 - sin(t + .12) * r * .56), (h0 + cos(t - .05) * r - 2, H + 9 - sin(t - .05) * r * .78)], 9.5, MANE, tex="hair", dirn=90 - k * 14, fr=.24, am=.14, bias=-.02 + .07 * cos(t))
    # épaulières à gueule et pointes d'os
    def pauldron(sx, bi):
        X_ = cx + sx * 46
        for k in (-1, 0, 1): c.lock([(X_ + k * 11, y - 63), (X_ + k * 13 + sx * 3, y - 74), (X_ + k * 14 + sx * 9, y - 84 + abs(k) * 7)], 5, HORN, bias=bi)
        c.curve([(X_ - 21, y - 48), (X_ - 16, y - 64), (X_, y - 70), (X_ + 16, y - 64), (X_ + 21, y - 48), (X_ + 13, y - 40), (X_ - 13, y - 40)], IRON, R=13, bias=bi + .08, con=1.35)
        for j in (0, 1): c.limb([(X_ - 19 + j * 2, y - 53 + j * 6), (X_, y - 47 + j * 6), (X_ + 19 - j * 2, y - 53 + j * 6)], [1.5] * 3, BRONZE if j else IRON, bias=bi)
        c.limb([(X_ - 13, y - 40), (X_, y - 38), (X_ + 13, y - 40)], [1.8] * 3, BRONZE, bias=bi)
        c.poly([(X_, y - 65), (X_ + 5, y - 58), (X_, y - 51), (X_ - 5, y - 58)], BRONZE, R=3, bias=bi); c.ell(X_, y - 58, 2, 2.3, EMBER, line=False, bias=bi)
        for k in range(-2, 3): c.lock([(X_ + k * 6, y - 39), (X_ + k * 6 + w * .2, y - 32 - abs(k))], 2.4, RED, bias=bi - .04)
    pauldron(-1, -.12)
    # cornes annelées
    for sx, bi in ((-1, -.08), (1, .06)):
        c.limb([(h0 + sx * 15, H - 14), (h0 + sx * 34, H - 19), (h0 + sx * 50, H - 33), (h0 + sx * 52, H - 50), (h0 + sx * 44, H - 66)], [8.6, 8, 6.4, 4.2, .8], HORN, R=8, bias=bi - .03, tex="line", dirn=sx * 25, fr=.19, am=.15, con=1.2)
        for q in (21, 28): c.limb([(h0 + sx * q, H - 25 + (q - 21) * -.2), (h0 + sx * (q + 1), H - 9)], [1.8, 1.8], BRONZE, bias=bi)
        c.poly([(h0 + sx * 16, H - 7), (h0 + sx * 28, H - 8), (h0 + sx * 37, H - 2), (h0 + sx * 28, H + 3), (h0 + sx * 17, H + 3)], HIDE, R=5, bias=bi)
        c.poly([(h0 + sx * 20, H - 4), (h0 + sx * 31, H - 3), (h0 + sx * 21, H + 1)], MUZZLE, R=2, line=False, bias=bi - .1); c.ell(h0 + sx * 33, H + 2, 2, 2.4, GOLD)
    # tête
    c.curve([(h0 - 16, H - 20), (h0 + 16, H - 20), (h0 + 21, H - 6), (h0 + 17, H + 12), (h0 - 17, H + 12), (h0 - 21, H - 6)], HIDE, R=15, bias=-.02, con=1.25)
    for sx in (-1, 1): c.curve([(h0 + sx * 6, H - 1), (h0 + sx * 18, H - 3), (h0 + sx * 18, H + 7), (h0 + sx * 11, H + 12)], HIDE, R=6, bias=.03 * sx, con=1.3, line=False)
    if roar:
        c.poly([(h0 - 13, H + 17), (h0 + 13, H + 17), (h0 + 12, H + 28 + roar * 10), (h0 + 5, H + 33 + roar * 11), (h0 - 5, H + 33 + roar * 11), (h0 - 12, H + 28 + roar * 10)], ramp("0a0206", "1e060c", "3c0c14", "681a1c"), R=9)
        c.curve([(h0 - 7, H + 26 + roar * 8), (h0, H + 23 + roar * 7), (h0 + 7, H + 26 + roar * 8), (h0 + 4, H + 32 + roar * 9), (h0 - 4, H + 32 + roar * 9)], RED, R=4, line=False)
        for k in (-10, 10): c.lock([(h0 + k, H + 32 + roar * 9), (h0 + k * .9, H + 20 + roar * 7)], 2.8, HORN)
        for k in (-5, 0, 5): c.lock([(h0 + k, H + 34 + roar * 10), (h0 + k, H + 29 + roar * 9)], 1.5, HORN, line=False)
    c.curve([(h0 - 14, H + 6), (h0, H + 3), (h0 + 14, H + 6), (h0 + 19, H + 17), (h0 + 11, H + 25), (h0 - 11, H + 25), (h0 - 19, H + 17)], MUZZLE, R=11, con=1.25)
    X, Y = round(h0), round(H)
    c.art(X - 10, Y - 9, BULL, {"k": "0c0408", "y": "ffc840", "o": "ff7420", "w": "ffffff", "r": "38121a"})
    c.art(X - 11, Y + 12, ["....hhh.........hhh....", "..hhkkkk.......kkkkhh..", ".hkkkkkkk.....kkkkkkkh.", "..kkkkkkk.....kkkkkkk..", "...kkkk...ddd...kkkk...", ".d......dddddddd.....d.", "d.d...ddd......ddd..d.d"], {"k": "0a0206", "h": "bc8060", "d": "3a181a"})
    if not roar:
        c.limb([(h0 - 13, H + 22), (h0 - 6, H + 20.6), (h0, H + 21.6), (h0 + 6, H + 20.6), (h0 + 13, H + 22)], [.7] * 5, MUZZLE, flat=0, line=False)
        for k in (-1, 1): c.lock([(h0 + k * 12, H + 22), (h0 + k * 13, H + 15), (h0 + k * 11.4, H + 9)], 2.5, HORN)
    # anneau, barbe tressée, diadème
    for k in range(17):
        t = pi * k / 16
        for r, col in ((6.6, "80481c"), (5.8, "eebc4a"), (5, "fff0a0" if k > 9 else "c0802a")): c.px([(X + cos(t) * r, Y + 17 + sin(t) * (r + 1.6))], col)
    if not roar:
        for k in (-7, 0, 7): c.lock([(h0 + k, H + 24), (h0 + k * 1.1, H + 33), (h0 + k + w * .2, H + 42 - abs(k))], 4, MANE, tex="hair", dirn=0, fr=.4, am=.16)
        c.limb([(h0 - 2, H + 34), (h0 + 2, H + 34)], [1.6, 1.6], BRONZE)
    for k in range(-2, 3): c.lock([(h0 + k * 5, H - 19), (h0 + k * 4.4 + 2, H - 13), (h0 + k * 4, H - 8 - abs(k) * 2)], 3.6, MANE, tex="hair", dirn=0, fr=.5, am=.14, bias=.03)
    c.limb([(h0 - 17, H - 14), (h0, H - 18), (h0 + 17, H - 14)], [2.1] * 3, GOLD)
    c.poly([(h0 - 7, H - 18), (h0 - 4, H - 25), (h0, H - 33), (h0 + 4, H - 25), (h0 + 7, H - 18), (h0, H - 10)], GOLD, R=5, con=1.2); c.ell(h0, H - 20, 2.6, 3.6, EMBER, bias=.05)
    # bras droit
    qx, qy = cx + 57 + arm * 3, y - 36 - max(0, -arm) * 18
    c.limb([(cx + 36, y - 53), (qx, qy), (hx_ - 1, hy)], [16, 13, 10], HIDE, bias=.0, con=1.3)
    c.ell((cx + 36 + qx) / 2, (y - 53 + qy) / 2 - 1, 11, 9, HIDE, rot=40, bias=.03, con=1.3, line=False)
    ex, ey = qx * .45 + hx_ * .55, qy * .45 + hy * .55
    c.limb([(ex, ey), (hx_ - 1, hy - 1)], [12.4, 11.4], IRON, bias=.07, tex="metal", dirn=30, fr=.45, am=.06, R=10)
    c.ell(ex, ey, 4.4, 4.4, BRONZE, bias=.02); c.ell(ex, ey, 1.8, 1.8, EMBER, line=False)
    pauldron(1, .05)
    c.curve([(hx_ - 8, hy - 7), (hx_ + 7, hy - 8), (hx_ + 12, hy), (hx_ + 8, hy + 9), (hx_ - 6, hy + 9), (hx_ - 10, hy + 1)], HIDE, R=8, bias=.05, con=1.2)
    for k in (-4, 0, 4): c.limb([(hx_ + 4, hy + k), (hx_ + 11, hy + k + .6)], [.6, .6], HIDE, flat=0, line=False)
    return c.image(rim="7a3cb0", ground=.16)


def make_monster(job):
    k, out = job
    if k == "jiangshi_walk":
        f = []
        for i in range(6):
            u = max(0, sin(T * i / 6)) * 16
            f.append(jiangshi(.13 if i in (4, 5) else -.02 * (u > 4), u, 0, [0, -1.5, -3, 0, 3, 1.5][i], T * i / 6))
    elif k == "jiangshi_attack": f = [jiangshi(.1, 0, -.8, -1.5), jiangshi(0, 5, .4, 1.5), jiangshi(.05, 0, 1.2, 3), jiangshi(0, 0, .4, 0)]
    elif k == "renarde_walk": f = [fox(T * i / 6) for i in range(6)]
    elif k == "renarde_attack": f = [fox(.3, 0, 1), fox(1.2, .5), fox(1.6, 1), fox(.6, .2)]
    elif k == "terracotta_walk": f = [clay(T * i / 8) for i in range(8)]
    elif k == "terracotta_attack": f = [clay(.3, -.5, -3), clay(.4, .3, 4), clay(.5, 1, 7), clay(.4, .6, 3)]
    elif k == "taureau_walk": f = [bull(T * i / 8) for i in range(8)]
    else: f = [bull(.2, -.55, .3), bull(.3, -.8, .7, -2), bull(.4, .55, 1, 4), bull(.4, 1, 1, 8), bull(.3, .5, .3, 3)]
    sheet(f, f"{out}/{k}.png")
