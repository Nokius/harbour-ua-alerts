#!/usr/bin/env python3
"""
Generate the application icon PNGs from the map geometry.

No ImageMagick/rsvg needed: the oblast polygons from resources/map/ukraine.svg
are scanline-rasterised (4x supersampled) and written out as PNG with a small
built-in encoder.

Icon design: the country silhouette in the Ukrainian flag colours on a dark
rounded square.

Usage: tools/gen_icons.py [--size 86 108 128 172]
"""
import math
import re
import os
import struct
import sys
import xml.etree.ElementTree as ET
import zlib

SVG_NS = "{http://www.w3.org/2000/svg}"
SVG_PATH = "resources/map/ukraine.svg"
NUM = re.compile(r"-?\d+(?:\.\d+)?")
OUT_DIR = "icons"

BG = (14, 26, 43)          # dark navy
BLUE = (0, 87, 184)        # flag blue
YELLOW = (255, 215, 0)     # flag yellow
SS = 4                     # supersampling factor
MARGIN = 0.04              # padding around the silhouette
CORNER = 0.20              # corner radius, fraction of the icon size


# ----------------------------------------------------------------- polygons
def load_polygons(path):
    """All rings from the generated map (paths are strictly M x y L x y ... Z)."""
    root = ET.parse(path).getroot()
    polys = []
    for p in root.iter(SVG_NS + "path"):
        d = p.get("d") or ""
        for part in d.split("Z"):
            vals = [float(v) for v in NUM.findall(part)]
            if len(vals) >= 6:
                polys.append([(vals[i], vals[i + 1])
                              for i in range(0, len(vals) - 1, 2)])
    return polys


def bbox(polys):
    xs = [p[0] for r in polys for p in r]
    ys = [p[1] for r in polys for p in r]
    return min(xs), min(ys), max(xs), max(ys)


# ----------------------------------------------------------------- rasteriser
def fill_ring(buf, w, h, ring, ox, oy, sc):
    """Scanline fill (even-odd) of one ring into a float coverage buffer."""
    n = len(ring)
    if n < 3:
        return
    pts = [((ring[i][0] - ox) * sc, (ring[i][1] - oy) * sc) for i in range(n)]

    ymin = max(0, int(math.floor(min(p[1] for p in pts))))
    ymax = min(h - 1, int(math.ceil(max(p[1] for p in pts))))

    for y in range(ymin, ymax + 1):
        yc = y + 0.5
        xs = []
        for i in range(n):
            x1, y1 = pts[i]
            x2, y2 = pts[(i + 1) % n]
            if (y1 > yc) != (y2 > yc):
                xs.append(x1 + (yc - y1) * (x2 - x1) / (y2 - y1))
        if len(xs) < 2:
            continue
        xs.sort()
        row = buf[y]
        for k in range(0, len(xs) - 1, 2):
            xa = max(0, int(math.floor(xs[k])))
            xb = min(w - 1, int(math.ceil(xs[k + 1])))
            for x in range(xa, xb + 1):
                if row[x] < 1.0:
                    row[x] = 1.0


def rounded_rect_coverage(w, h, radius):
    """Coverage buffer for a rounded square filling the whole image."""
    buf = [[0.0] * w for _ in range(h)]
    r = radius
    for y in range(h):
        yc = y + 0.5
        for x in range(w):
            xc = x + 0.5
            # distance to the nearest corner circle
            dx = 0.0
            if xc < r:
                dx = r - xc
            elif xc > w - r:
                dx = xc - (w - r)
            dy = 0.0
            if yc < r:
                dy = r - yc
            elif yc > h - r:
                dy = yc - (h - r)
            if dx > 0.0 and dy > 0.0:
                d = math.hypot(dx, dy)
                buf[y][x] = max(0.0, min(1.0, r - d + 0.5))
            else:
                buf[y][x] = 1.0
    return buf


def render(size, polys, src_bbox):
    w = h = size * SS
    cov = [[0.0] * w for _ in range(h)]

    x0, y0, x1, y1 = src_bbox
    bw, bh = x1 - x0, y1 - y0
    usable = 1.0 - 2 * MARGIN
    sc = min(w * usable / bw, h * usable / bh)
    ox = x0 - (w / sc - bw) / 2.0
    oy = y0 - (h / sc - bh) / 2.0

    for ring in polys:
        fill_ring(cov, w, h, ring, ox, oy, sc)

    bg_cov = rounded_rect_coverage(w, h, w * CORNER)
    split = h * 0.5

    rows = []
    for y in range(size):
        row = bytearray()
        for x in range(size):
            # average the SS x SS block
            a_map = 0.0
            a_bg = 0.0
            for sy in range(SS):
                cy = y * SS + sy
                cmap = cov[cy]
                cbg = bg_cov[cy]
                for sx in range(SS):
                    cx = x * SS + sx
                    a_map += cmap[cx]
                    a_bg += cbg[cx]
            a_map /= SS * SS
            a_bg /= SS * SS

            # icon colour: background, then flag-coloured silhouette on top
            r = BG[0]
            g = BG[1]
            b = BG[2]
            a = a_bg

            if a_map > 0.0:
                cy = y * SS + SS / 2.0
                fr, fg_, fb = (BLUE if cy < split else YELLOW)
                # silhouette is opaque; composite over the background
                r = fr * a_map + r * (1 - a_map)
                g = fg_ * a_map + g * (1 - a_map)
                b = fb * a_map + b * (1 - a_map)

            row += bytes((int(round(r)), int(round(g)),
                          int(round(b)), int(round(a * 255))))
        rows.append(row)
    return rows


# ----------------------------------------------------------------- png writer
def write_png(path, size, rows):
    raw = b"".join(b"\x00" + bytes(r) for r in rows)

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    ihdr = struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", ihdr)
           + chunk(b"IDAT", zlib.compress(raw, 9))
           + chunk(b"IEND", b""))
    open(path, "wb").write(png)


# ----------------------------------------------------------------- also SVG
def write_svg(path, polys, src_bbox):
    x0, y0, x1, y1 = src_bbox
    bw, bh = x1 - x0, y1 - y0
    usable = 1.0 - 2 * MARGIN
    sc = min(usable / bw, usable / bh)
    ox = -(1.0 / sc - bw) / 2.0
    oy = -(1.0 / sc - bh) / 2.0

    body = []
    for ring in polys:
        pts = " ".join("%.4f,%.4f" % ((p[0] - ox) * sc, (p[1] - oy) * sc)
                       for p in ring)
        body.append('    <polygon points="%s"/>' % pts)

    svg = """<?xml version="1.0" encoding="UTF-8"?>
<!--
  harbour-ua-alerts application icon - source artwork.

  GENERATED by tools/gen_icons.py from resources/map/ukraine.svg.
  The PNG exports in icons/86x86, 108x108, 128x128 and 172x172 are produced
  from the same geometry, so they stay in sync.

  Boundary data: geoBoundaries UKR/ADM1, ODbL 1.0 (OpenStreetMap derived).
-->
<svg xmlns="http://www.w3.org/2000/svg" version="1.1"
     width="172" height="172" viewBox="0 0 1 1">
  <rect x="0" y="0" width="1" height="1" rx="0.2" ry="0.2" fill="#0e1a2b"/>
  <g fill="#0057b8">
%s
  </g>
  <clipPath id="lower">
    <rect x="0" y="0.5" width="1" height="0.5"/>
  </clipPath>
  <g fill="#ffd700" clip-path="url(#lower)">
%s
  </g>
</svg>
""" % ("\n".join(body), "\n".join(body))
    open(path, "w", encoding="utf-8").write(svg)


def main(argv):
    sizes = [86, 108, 128, 172]
    if "--size" in argv:
        sizes = [int(v) for v in argv[argv.index("--size") + 1:]]

    polys = load_polygons(SVG_PATH)
    if not polys:
        raise SystemExit("no polygons found in %s" % SVG_PATH)
    bb = bbox(polys)
    print("%d rings, source bbox %.1f,%.1f - %.1f,%.1f"
          % (len(polys), bb[0], bb[1], bb[2], bb[3]))

    for s in sizes:
        d = os.path.join(OUT_DIR, "%dx%d" % (s, s))
        os.makedirs(d, exist_ok=True)
        p = os.path.join(d, "harbour-ua-alerts.png")
        write_png(p, s, render(s, polys, bb))
        print("wrote %s (%d bytes)" % (p, os.path.getsize(p)))

    write_svg(os.path.join(OUT_DIR, "harbour-ua-alerts.svg"), polys, bb)
    print("wrote icons/harbour-ua-alerts.svg")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
