#!/usr/bin/env python3
"""
Generate a clean, colour-able SVG map of the Ukrainian oblasts.

Input : geoBoundaries UKR / ADM1 GeoJSON
        https://www.geoboundaries.org  -  ODbL 1.0 (OpenStreetMap derived)
Output: resources/map/ukraine.svg          one <path> per region
        resources/map/regions/<uid>.svg    optional, one file per region
                                           (same viewBox, for tinting)

Every region path carries a stable, machine-usable identity:

    <path id="region-31" data-uid="31"
          data-name-en="Kyiv" data-name-uk="м. Київ" ... />

so an application can colour regions without guessing.

Usage:
    tools/gen_svg.py /tmp/ukr.geojson [--split] [--eps 0.25]
"""
import json
import math
import os
import sys

ISO_TO_UID = {
    "UA-68": "3",  "UA-05": "4",  "UA-56": "5",  "UA-07": "8",
    "UA-12": "9",  "UA-18": "10", "UA-21": "11", "UA-23": "12",
    "UA-26": "13", "UA-32": "14", "UA-35": "15", "UA-09": "16",
    "UA-48": "17", "UA-51": "18", "UA-53": "19", "UA-59": "20",
    "UA-61": "21", "UA-63": "22", "UA-65": "23", "UA-71": "24",
    "UA-74": "25", "UA-77": "26", "UA-46": "27", "UA-14": "28",
    "UA-43": "29", "UA-40": "30", "UA-30": "31",
}

# Ukrainian display names, keyed by alerts.in.ua UID
NAME_UK = {
    "3": "Хмельницька область", "4": "Вінницька область",
    "5": "Рівненська область", "8": "Волинська область",
    "9": "Дніпропетровська область", "10": "Житомирська область",
    "11": "Закарпатська область", "12": "Запорізька область",
    "13": "Івано-Франківська область", "14": "Київська область",
    "15": "Кіровоградська область", "16": "Луганська область",
    "17": "Миколаївська область", "18": "Одеська область",
    "19": "Полтавська область", "20": "Сумська область",
    "21": "Тернопільська область", "22": "Харківська область",
    "23": "Херсонська область", "24": "Черкаська область",
    "25": "Чернігівська область", "26": "Чернівецька область",
    "27": "Львівська область", "28": "Донецька область",
    "29": "Автономна Республіка Крим", "30": "м. Севастополь",
    "31": "м. Київ",
}

FILL = "#cfd8dc"
STROKE = "#37474f"
STROKE_WIDTH = 1.0
VIEW_WIDTH = 1000.0
DEFAULT_EPS = 0.35


def rings_of(geom):
    if geom["type"] == "Polygon":
        return [r for r in geom["coordinates"][:1]]
    out = []
    for poly in geom["coordinates"]:
        if poly:
            out.append(poly[0])
    return out


def rdp(points, eps):
    """Douglas-Peucker, iterative."""
    n = len(points)
    if n < 3:
        return points
    keep = [False] * n
    keep[0] = keep[-1] = True
    stack = [(0, n - 1)]
    while stack:
        a, b = stack.pop()
        if b <= a + 1:
            continue
        ax, ay = points[a]
        bx, by = points[b]
        dx, dy = bx - ax, by - ay
        norm = math.hypot(dx, dy)
        best_i, best_d = -1, -1.0
        for i in range(a + 1, b):
            px, py = points[i]
            if norm == 0.0:
                d = math.hypot(px - ax, py - ay)
            else:
                d = abs(dy * px - dx * py + bx * ay - by * ax) / norm
            if d > best_d:
                best_d, best_i = d, i
        if best_d > eps:
            keep[best_i] = True
            stack.extend(((a, best_i), (best_i, b)))
    return [p for p, k in zip(points, keep) if k]


def project_all(data):
    feats = []
    for f in data["features"]:
        uid = ISO_TO_UID.get(f["properties"].get("shapeISO", ""))
        if not uid:
            print("  ! skipping unknown ISO %r"
                  % f["properties"].get("shapeISO"), file=sys.stderr)
            continue
        feats.append((uid,
                      f["properties"].get("shapeName", ""),
                      rings_of(f["geometry"])))

    lons, lats = [], []
    for _, _, rs in feats:
        for ring in rs:
            for lon, lat in ring:
                lons.append(lon)
                lats.append(lat)

    lon0, lon1 = min(lons), max(lons)
    lat0, lat1 = min(lats), max(lats)
    k = math.cos(math.radians((lat0 + lat1) / 2.0))
    scale = VIEW_WIDTH / ((lon1 - lon0) * k)

    def project(lon, lat):
        return ((lon - lon0) * k * scale, (lat1 - lat) * scale)

    out = []
    for uid, name_en, rs in feats:
        proj = []
        for ring in rs:
            pts = rdp([project(*p) for p in ring], DEFAULT_EPS)
            if len(pts) >= 4:
                proj.append(pts)
        out.append((uid, name_en, proj))
    out.sort(key=lambda t: int(t[0]))
    return out, VIEW_WIDTH, (lat1 - lat0) * scale


def path_d(rings):
    parts = []
    for ring in rings:
        seg = ["M%.1f %.1f" % (ring[0][0], ring[0][1])]
        for x, y in ring[1:]:
            seg.append("L%.1f %.1f" % (x, y))
        seg.append("Z")
        parts.append("".join(seg))
    return "".join(parts)


HEADER = """<?xml version="1.0" encoding="UTF-8"?>
<!--
  Map of the oblasts of Ukraine - flat, machine-colourable.

  GENERATED FILE - do not edit by hand.
  Regenerate with:  tools/gen_svg.py <geoBoundaries UKR ADM1>.geojson

  Each region is exactly one <path> with a stable id:

      id="region-<uid>"   uid = alerts.in.ua region uid (3..31)
      data-uid="<uid>"
      data-name-en="<English name>"
      data-name-uk="<Ukrainian name>"

  Paths carry no colour of their own beyond a neutral default, so a
  consumer can set fill per region, e.g.:

      #region-31 { fill: #e53935; }     /* Kyiv - red alert   */
      #region-14 { fill: #fdd835; }     /* Kyiv oblast - yellow */

  Boundary data: geoBoundaries (UKR / ADM1), Open Data Commons Open
  Database License (ODbL) v1.0 - https://www.geoboundaries.org
  Derived from OpenStreetMap - (c) OpenStreetMap contributors.
  This derived map is distributed under the same ODbL 1.0 terms.
-->
"""


def build_svg(regions, view_w, view_h, only_uid=None):
    body = []
    for uid, name_en, rings in regions:
        if only_uid is not None and uid != only_uid:
            continue
        body.append(
            '  <path id="region-%s" data-uid="%s" data-name-en="%s" '
            'data-name-uk="%s" fill="%s" stroke="%s" stroke-width="%s" '
            'stroke-linejoin="round" vector-effect="non-scaling-stroke" d="%s"/>'
            % (uid, uid,
               name_en.replace("&", "&amp;").replace('"', "&quot;"),
               NAME_UK.get(uid, "").replace("&", "&amp;"),
               FILL, STROKE, STROKE_WIDTH, path_d(rings)))

    return (
        HEADER
        + '<svg xmlns="http://www.w3.org/2000/svg" version="1.1"\n'
        + '     width="%d" height="%d" viewBox="0 0 %.1f %.1f"\n'
          % (int(view_w), int(round(view_h)), view_w, view_h)
        + '     preserveAspectRatio="xMidYMid meet">\n'
        + '  <g id="oblasts">\n'
        + "\n".join(body) + "\n"
        + "  </g>\n</svg>\n"
    )


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 1

    global DEFAULT_EPS

    src = argv[1]
    split = "--split" in argv
    if "--eps" in argv:
        DEFAULT_EPS = float(argv[argv.index("--eps") + 1])

    data = json.load(open(src, encoding="utf-8"))
    regions, w, h = project_all(data)

    out_dir = "resources/map"
    os.makedirs(out_dir, exist_ok=True)

    verts = sum(len(r) for _, _, rs in regions for r in rs)
    combined = os.path.join(out_dir, "ukraine.svg")
    open(combined, "w", encoding="utf-8").write(build_svg(regions, w, h))

    print("regions : %d" % len(regions))
    print("vertices: %d" % verts)
    print("viewBox : 0 0 %.0f %.0f" % (w, h))
    print("wrote   : %s (%.0f KB)"
          % (combined, os.path.getsize(combined) / 1024.0))

    if split:
        rdir = os.path.join(out_dir, "regions")
        os.makedirs(rdir, exist_ok=True)
        for uid, _, _ in regions:
            p = os.path.join(rdir, "region-%s.svg" % uid)
            open(p, "w", encoding="utf-8").write(
                build_svg(regions, w, h, only_uid=uid))
        total = sum(os.path.getsize(os.path.join(rdir, f))
                    for f in os.listdir(rdir))
        print("wrote   : %s/ (%d files, %.0f KB)"
              % (rdir, len(regions), total / 1024.0))

    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
