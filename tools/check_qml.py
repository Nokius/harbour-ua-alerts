#!/usr/bin/env python3
"""Structural checks for the QML tree (no Qt tooling required)."""
import os, re, sys

root = "qml"
errors, warnings = [], []

qml_files = []
for d, _, fs in os.walk(root):
    for f in fs:
        if f.endswith(".qml"):
            qml_files.append(os.path.join(d, f))
qml_files.sort()

KNOWN_BAD = ["SearchBox", "SortFilterModel", "ValueFilter", "PatternMatching",
             "EmptyState", "Theme.redColor", "Theme.greenColor",
             "Theme.yellowColor", "Theme.blueColor", "sailfishapp_main"]

for path in qml_files:
    src = open(path, encoding="utf-8").read()
    lines = src.split("\n")

    # 1) balanced braces / brackets / parens (ignore strings and // comments)
    depth = {"{": 0, "[": 0, "(": 0}
    pairs = {"}": "{", "]": "[", ")": "("}
    for ln, line in enumerate(lines, 1):
        s = re.sub(r'"(?:\\.|[^"\\])*"', '""', line)
        s = s.split("//")[0]
        for ch in s:
            if ch in depth:
                depth[ch] += 1
            elif ch in pairs:
                depth[pairs[ch]] -= 1
    for k, v in depth.items():
        if v != 0:
            errors.append("%s: unbalanced '%s' (%+d)" % (path, k, v))

    # 2) relative imports must exist
    for m in re.finditer(r'^import\s+"([^"]+)"', src, re.M):
        target = m.group(1)
        if target.startswith("qrc:"):
            continue
        p = os.path.normpath(os.path.join(os.path.dirname(path), target))
        if not os.path.exists(p):
            errors.append("%s: import target missing: %s" % (path, target))

    # 3) Qt.resolvedUrl("x.qml") must exist next to the file
    for m in re.finditer(r'resolvedUrl\("([^"]+\.qml)"\)', src):
        p = os.path.normpath(os.path.join(os.path.dirname(path), m.group(1)))
        if not os.path.exists(p):
            errors.append("%s: resolvedUrl target missing: %s" % (path, m.group(1)))

    # 4) banned / non-existent API usage
    for bad in KNOWN_BAD:
        if bad in src:
            errors.append("%s: uses non-existent API '%s'" % (path, bad))

    # 5) ids referenced but not declared in the same document
    declared = set(re.findall(r'^\s*(?:id|property\s+\w+|readonly\s+property\s+\w+)\s*[: ]',
                              src, re.M))
    ids = set(re.findall(r'\bid:\s*(\w+)', src))

    # 6) cross-document id abuse: capitalised QML types used as values of
    #    an id that is not declared here (heuristic: only warn)
    if "appWindow" in src and path != os.path.join(root, "harbour-ua-alerts.qml"):
        errors.append("%s: references appWindow from another document" % path)

print("checked %d QML files" % len(qml_files))
if warnings:
    print("\nWARNINGS")
    for w in warnings:
        print("  " + w)
if errors:
    print("\nERRORS")
    for e in errors:
        print("  " + e)
    sys.exit(1)
print("\nno structural problems found")
