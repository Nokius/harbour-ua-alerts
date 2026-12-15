#!/usr/bin/env python3
"""
Turn resources/map/ukraine.svg into the QML polygon module used at runtime.

The SVG is the single source of truth for the map geometry:

    geoBoundaries GeoJSON  --(tools/gen_svg.py)-->  resources/map/ukraine.svg
                           --(tools/svg_to_qml.py)--> qml/js/UkraineRegions.js

The app draws that data on a Canvas, because QML cannot colour the paths of
an SVG at runtime (there is no SVG DOM) and stacking 27 tinted images would
be much heavier.

Usage: tools/svg_to_qml.py [resources/map/ukraine.svg] [qml/js/UkraineRegions.js]
"""
import os
import re
import sys
import xml.etree.ElementTree as ET

SVG_NS = "{http://www.w3.org/2000/svg}"

TOKEN_RE = re.compile(r"([MLZmlz])|(-?\d+(?:\.\d+)?)")


def parse_d(d):
    """Parse a path made of M/L/Z into a list of rings (flat [x,y,...])."""
    rings = []
    current = []
    numbers = []
    cmds = []

    for m in TOKEN_RE.finditer(d):
        if m.group(1):
            cmds.append((m.group(1), len(numbers)))
        else:
            numbers.append(float(m.group(2)))

    # walk the commands with their number offsets
    idx = 0
    ring_open = False
    for k, (cmd, _) in enumerate(cmds):
        end = cmds[k + 1][1] if k + 1 < len(cmds) else len(numbers)
        chunk = numbers[idx:end]
        idx = end

        if cmd in ("M", "m"):
            if ring_open and len(current) >= 6:
                rings.append(current)
            current = []
            ring_open = True
            for i in range(0, len(chunk) - 1, 2):
                current.extend((chunk[i], chunk[i + 1]))
        elif cmd in ("L", "l"):
            for i in range(0, len(chunk) - 1, 2):
                current.extend((chunk[i], chunk[i + 1]))
        elif cmd in ("Z", "z"):
            if ring_open and len(current) >= 6:
                rings.append(current)
            current = []
            ring_open = False

    if ring_open and len(current) >= 6:
        rings.append(current)
    return rings


def main(svg_path, out_path):
    root = ET.parse(svg_path).getroot()

    vb = root.get("viewBox") or ""
    parts = [float(v) for v in vb.replace(",", " ").split()]
    if len(parts) != 4:
        raise SystemExit("no usable viewBox in %s" % svg_path)
    view_w, view_h = parts[2], parts[3]

    regions = {}
    for p in root.iter(SVG_NS + "path"):
        uid = p.get("data-uid") or (p.get("id") or "").replace("region-", "")
        if not uid.isdigit():
            continue
        rings = parse_d(p.get("d", ""))
        if rings:
            regions[uid] = rings

    if not regions:
        raise SystemExit("no region paths found in %s" % svg_path)

    lines = [
        "// GENERATED - do not edit.",
        "//",
        "// Chain of custody for the map geometry:",
        "//   geoBoundaries UKR/ADM1 (ODbL 1.0)",
        "//     -> tools/gen_svg.py      -> resources/map/ukraine.svg",
        "//     -> tools/svg_to_qml.py   -> this file",
        "//",
        "// Coordinates are in the SVG viewBox space (%d x %d)."
        % (round(view_w), round(view_h)),
        "",
        ".pragma library",
        "",
        "var VIEW_WIDTH = %.1f" % view_w,
        "var VIEW_HEIGHT = %.1f" % view_h,
        "",
        "var REGIONS = {",
    ]

    keys = sorted(regions, key=lambda u: int(u))
    for n, uid in enumerate(keys):
        lines.append('    "%s": [' % uid)
        for ri, ring in enumerate(regions[uid]):
            nums = ",".join("%g" % v for v in ring)
            lines.append("        [%s]%s"
                         % (nums, "," if ri < len(regions[uid]) - 1 else ""))
        lines.append("    ]%s" % ("," if n < len(keys) - 1 else ""))
    lines.append("}")
    lines.append("")

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    open(out_path, "w", encoding="utf-8").write("\n".join(lines))

    pts = sum(len(r) // 2 for rs in regions.values() for r in rs)
    print("%s -> %s: %d regions, %d points, %.0f KB"
          % (svg_path, out_path, len(regions), pts,
             os.path.getsize(out_path) / 1024.0))


if __name__ == "__main__":
    svg = sys.argv[1] if len(sys.argv) > 1 else "resources/map/ukraine.svg"
    out = sys.argv[2] if len(sys.argv) > 2 else "qml/js/UkraineRegions.js"
    main(svg, out)
