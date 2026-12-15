#!/usr/bin/env python3
"""
Sanity check for a RPM spec file.

Catches the failure that broke the first OBS build: a tag left empty because
the author tried to continue it on the following lines (RPM spec has no
multi-line continuation).
"""
import re
import sys

TAG_RE = re.compile(r'^([A-Za-z][A-Za-z0-9_]*):(.*)$')


def check(path):
    problems = []
    in_description = False

    for lineno, raw in enumerate(open(path, encoding="utf-8"), 1):
        line = raw.rstrip("\n")

        # section macros: %description, %prep, %build, %install, %files, %changelog
        if line.startswith("%"):
            in_description = line.strip().startswith("%description")
            continue

        if in_description:
            continue

        if not line.strip() or line.lstrip().startswith("#"):
            continue

        m = TAG_RE.match(line)
        if m:
            if m.group(2).strip() == "":
                problems.append("line %d: empty tag '%s:'"
                                % (lineno, m.group(1)))

    return problems


if __name__ == "__main__":
    path = sys.argv[1] if len(sys.argv) > 1 else "rpm/harbour-ua-alerts.spec"
    problems = check(path)
    if problems:
        print("%s: %d problem(s)" % (path, len(problems)))
        for p in problems:
            print("  " + p)
        sys.exit(1)
    print("%s: no empty tags" % path)
