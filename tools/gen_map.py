#!/usr/bin/env python3
"""
Generate qml/js/UkraineRegions.js from geoBoundaries UKR ADM1 GeoJSON.

Data source : https://www.geoboundaries.org  (UKR / ADM1)
License     : ODbL 1.0 (attribution required)

Output: projected, simplified polygons in a 1000-wide coordinate space,
keyed by alerts.in.ua region UID.
"""
import json, math, sys

ISO_TO_UID = {
    "UA-68": "3",  "UA-05": "4",  "UA-56": "5",  "UA-07": "8",
    "UA-12": "9",  "UA-18": "10", "UA-21": "11", "UA-23": "12",
    "UA-26": "13", "UA-32": "14", "UA-35": "15", "UA-09": "16",
    "UA-48": "17", "UA-51": "18", "UA-53": "19", "UA-59": "20",
    "UA-61": "21", "UA-63": "22", "UA-65": "23", "UA-71": "24",
    "UA-74": "25", "UA-77": "26", "UA-46": "27", "UA-14": "28",
    "UA-43": "29", "UA-40": "30", "UA-30": "31",
}

def rings(geom):
    if geom["type"] == "Polygon":
        return [geom["coordinates"][0]]
    out = []
    for poly in geom["coordinates"]:
        out.append(poly[0])
    return out

def rdp(pts, eps):
    if len(pts) < 3:
        return pts
    # iterative Douglas-Peucker
    keep = [False] * len(pts)
    keep[0] = keep[-1] = True
    stack = [(0, len(pts) - 1)]
    while stack:
        a, b = stack.pop()
        if b <= a + 1:
            continue
        ax, ay = pts[a]; bx, by = pts[b]
        dx, dy = bx - ax, by - ay
        norm = math.hypot(dx, dy)
        best_i, best_d = -1, -1.0
        for i in range(a + 1, b):
            px, py = pts[i]
            if norm == 0:
                d = math.hypot(px - ax, py - ay)
            else:
                d = abs(dy * px - dx * py + bx * ay - by * ax) / norm
            if d > best_d:
                best_d, best_i = d, i
        if best_d > eps:
            keep[best_i] = True
            stack.append((a, best_i))
            stack.append((best_i, b))
    return [p for p, k in zip(pts, keep) if k]

def main(path, out, target_width=1000.0, eps=0.55):
    data = json.load(open(path))

    # --- collect raw lon/lat rings
    feats = []
    for f in data["features"]:
        iso = f["properties"].get("shapeISO")
        uid = ISO_TO_UID.get(iso)
        if not uid:
            print("  ! no UID for", iso, f["properties"].get("shapeName"), file=sys.stderr)
            continue
        feats.append((uid, f["properties"].get("shapeName"), rings(f["geometry"])))

    all_pts = [p for _, _, rs in feats for r in rs for p in r]
    lons = [p[0] for p in all_pts]; lats = [p[1] for p in all_pts]
    lon0, lon1 = min(lons), max(lons)
    lat0, lat1 = min(lats), max(lats)
    lat_mid = math.radians((lat0 + lat1) / 2.0)
    k = math.cos(lat_mid)          # equirectangular correction

    w = (lon1 - lon0) * k
    h = (lat1 - lat0)
    scale = target_width / w

    def project(lon, lat):
        return ((lon - lon0) * k * scale, (lat1 - lat) * scale)

    # --- project + simplify
    out_regions = {}
    total = 0
    for uid, name, rs in feats:
        proj_rings = []
        for r in rs:
            pts = [project(*p) for p in r]
            pts = rdp(pts, eps)
            pts = [(round(x, 1), round(y, 1)) for x, y in pts]
            if len(pts) >= 4:
                proj_rings.append(pts)
                total += len(pts)
        out_regions[uid] = {"name": name, "rings": proj_rings}

    height = h * scale
    print("regions: %d  vertices: %d  view: %.0fx%.0f" % (len(out_regions), total, target_width, height))

    # --- emit JS
    lines = []
    lines.append("// GENERATED - do not edit.  Regenerate with tools/gen_map.py")
    lines.append("//")
    lines.append("// Boundary data: geoBoundaries (UKR / ADM1)")
    lines.append("//   https://www.geoboundaries.org")
    lines.append("//   License: Open Data Commons Open Database License (ODbL) v1.0")
    lines.append("//   Source : OpenStreetMap, Wambacher")
    lines.append("//")
    lines.append("// Polygons are projected (equirectangular, cos-lat corrected) and")
    lines.append("// simplified to a %.0f px wide coordinate space." % target_width)
    lines.append("")
    lines.append(".pragma library")
    lines.append("")
    lines.append("var VIEW_WIDTH = %.1f" % target_width)
    lines.append("var VIEW_HEIGHT = %.1f" % height)
    lines.append("")
    lines.append("var REGIONS = {")
    keys = sorted(out_regions, key=lambda u: int(u))
    for idx, uid in enumerate(keys):
        reg = out_regions[uid]
        lines.append('    "%s": [' % uid)
        for ri, ring in enumerate(reg["rings"]):
            nums = ", ".join("%s,%s" % (x, y) for x, y in ring)
            lines.append("        [%s]%s" % (nums, "," if ri < len(reg["rings"]) - 1 else ""))
        lines.append("    ]%s" % ("," if idx < len(keys) - 1 else ""))
    lines.append("}")
    lines.append("")

    open(out, "w").write("\n".join(lines))
    print("wrote", out)

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
