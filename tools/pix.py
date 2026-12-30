"""Mini moteur de pixel art : des formes simples -> volume -> palette limitée -> contour 1 px."""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

SS = 4  # suréchantillonnage
LIGHT = np.array([0.45, -0.70, 0.56])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def hx(s):
    s = s.lstrip("#")
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def ramp(*cols):
    """Du plus sombre (trait intérieur) au plus clair."""
    return np.array([hx(c) for c in cols], float)


class Canvas:
    def __init__(self, w, h, ox=0, oy=0):
        self.w, self.h, self.ox, self.oy = w, h, ox, oy
        self.rgb = np.zeros((h, w, 3))
        self.a = np.zeros((h, w), bool)

    def _mask(self, fn):
        im = Image.new("L", (self.w * SS, self.h * SS), 0)
        fn(ImageDraw.Draw(im))
        return np.asarray(im) > 0

    def _p(self, pts):
        return [((x + self.ox) * SS, (y + self.oy) * SS) for x, y in pts]

    def stamp(self, m, rmp, R=4, line=True, flat=None, bias=0.0, clip=None, **_):
        """Pose une forme : volume gonflé sur R px, ombrage quantifié, trait sombre autour."""
        ys, xs = np.nonzero(m.any(1))[0], np.nonzero(m.any(0))[0]
        if not len(ys):
            return np.zeros_like(self.a)
        y0, y1 = max(0, ys[0] // SS - 2), min(self.h, ys[-1] // SS + 3)
        x0, x1 = max(0, xs[0] // SS - 2), min(self.w, xs[-1] // SS + 3)
        box = (slice(y0, y1), slice(x0, x1))
        m = m[y0 * SS:y1 * SS, x0 * SS:x1 * SS]
        H, W = y1 - y0, x1 - x0
        rgb, a = self.rgb[box], self.a[box]              # vues sur l'image
        d = nd.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1]
        t = np.clip(d / (R * SS), 0, 1)
        z = np.sqrt(1 - (1 - t) ** 2) * R * SS
        z = nd.gaussian_filter(z, SS * 0.6)
        gy, gx = np.gradient(z)
        n = np.stack([-gx, -gy, np.ones_like(z)], -1)
        n /= np.linalg.norm(n, axis=-1, keepdims=True)
        lum = n @ LIGHT * 0.5 + 0.5 + bias
        B = lambda q: q.reshape(H, SS, W, SS).mean((1, 3))
        cov = B(m.astype(float))
        px = cov > 0.5
        if clip is not None:
            px &= clip[box]
        L = B(lum * m) / np.maximum(cov, 1e-6)
        k = len(rmp) - 1
        # seuils : peu de reflets, beaucoup de tons moyens
        idx = 1 + np.digitize(L, np.linspace(0.50, 0.93, k)[: k - 1]) if flat is None else np.full(L.shape, flat)
        idx = np.clip(idx, 0, k)
        if line:
            ring = nd.binary_dilation(px) & ~px & a
            rgb[ring] = rmp[0]
        rgb[px] = rmp[idx[px]]
        a |= px
        full = np.zeros_like(self.a)
        full[box] = px
        return full

    def poly(self, pts, r, **k):
        return self.stamp(self._mask(lambda d: d.polygon(self._p(pts), fill=255)), r, **k)

    def curve(self, pts, r, **k):
        """Polygone lissé (Catmull-Rom fermé)."""
        p = np.array(pts, float)
        n = len(p)
        out = []
        for i in range(n):
            a, b, c, d = p[i - 1], p[i], p[(i + 1) % n], p[(i + 2) % n]
            for t in np.linspace(0, 1, 8, endpoint=False):
                out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (-a + 3 * b - 3 * c + d) * t ** 3))
        return self.poly([tuple(q) for q in out], r, **k)

    def ell(self, cx, cy, rx, ry, r, rot=0, **k):
        t = np.linspace(0, 2 * np.pi, 48, endpoint=False)
        c, s = np.cos(np.radians(rot)), np.sin(np.radians(rot))
        x, y = np.cos(t) * rx, np.sin(t) * ry
        k.setdefault("R", min(rx, ry))
        return self.poly(list(zip(cx + x * c - y * s, cy + x * s + y * c)), r, **k)

    def limb(self, pts, radii, r, **k):
        """Membre : suite de points avec rayon variable."""
        def f(d):
            q = self._p(pts)
            for (p0, r0), (p1, r1) in zip(zip(q, radii), zip(q[1:], radii[1:])):
                for t in np.linspace(0, 1, 24):
                    x, y = p0[0] + (p1[0] - p0[0]) * t, p0[1] + (p1[1] - p0[1]) * t
                    R = (r0 + (r1 - r0) * t) * SS
                    d.ellipse([x - R, y - R, x + R, y + R], fill=255)
        k.setdefault("R", max(radii))
        return self.stamp(self._mask(f), r, **k)

    def px(self, pts, col):
        for x, y in pts:
            x, y = int(round(x + self.ox)), int(round(y + self.oy))
            if 0 <= x < self.w and 0 <= y < self.h:
                self.rgb[y, x] = hx(col)
                self.a[y, x] = True

    def rect(self, x, y, w, h, col):
        self.px([(x + i, y + j) for i in range(w) for j in range(h)], col)

    def image(self, outline="150f22"):
        a = self.a
        rgb = self.rgb.copy()
        out = a.copy()
        if outline:
            ring = nd.binary_dilation(a) & ~a
            rgb[ring] = hx(outline)
            out = a | ring
        return Image.fromarray(np.dstack([rgb, out * 255.0]).clip(0, 255).astype(np.uint8), "RGBA")


def sheet(frames, path):
    w, h = frames[0].size
    s = Image.new("RGBA", (w * len(frames), h))
    for i, f in enumerate(frames):
        s.paste(f, (i * w, 0))
    s.save(path)
    print(path, len(frames), w, h)
