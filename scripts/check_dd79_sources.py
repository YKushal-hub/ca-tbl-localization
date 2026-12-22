#!/usr/bin/env python3
"""DD 79 sources check: code constants against docs/SOURCES_COLLAPSE.md, section 11.

Every line of the DD 79 code that carries a constant names its row in a comment ("row ID" or "rows ID1, ID2").
For each such line this script checks that:
  1. every named row exists in docs/SOURCES_COLLAPSE.md;
  2. every number in the line's code part (before the comment) appears among the numbers of the named rows' text.
Ignored in the code part: numbers inside [...] (array indices) and the literal 0 (loop starts, zero initialisers).
It also checks that every section-11 row except MIR-RULE is named by at least one code line, and MIR-RULE by the analysis script.
Exit 0 only if all checks pass. Usage: python3 scripts/check_dd79_sources.py
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOG = os.path.join(ROOT, "docs", "SOURCES_COLLAPSE.md")
CODE = ["src/lora-physics-engine/model/ca-tbl-imu-ekf.cc", "src/lora-physics-engine/model/ca-tbl-imu-ekf-walk.cc"]
ANALYSIS = ["scripts/mirror1_analyse.py"]
SECTION = "## 11. DD 79 mirror test"
NUM = re.compile(r"(?<![\w.])(\d+(?:\.\d*)?(?:[eE][-+]?\d+)?)(?![\w.])")
TAG = re.compile(r"(?://|#)\s.*?\brows?\s+((?:[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)+)(?:\s*,\s*[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)+)*)")


def numbers(text):
    out = set()
    for m in NUM.finditer(text.replace("−", "-")):
        try:
            out.add(float(m.group(1)))
        except ValueError:
            pass
    return out


def rows(log):
    r = {}
    for line in log.splitlines():
        m = re.match(r"\| ([A-Z0-9]+(?:-[A-Z0-9]+)+) \|", line)
        if m:
            r[m.group(1)] = line
    return r


def section_ids(log):
    i = log.index(SECTION)
    j = log.find("\n## ", i + 1)
    return set(rows(log[i: j if j > 0 else len(log)]))


def code_part(line, py):
    k = line.find("#" if py else "//")
    return line if k < 0 else line[:k]


def main():
    log = open(LOG, encoding="utf-8").read()
    R = rows(log)
    want = section_ids(log)
    bad, used, n = [], {}, 0
    for rel in CODE + ANALYSIS:
        py = rel.endswith(".py")
        for no, line in enumerate(open(os.path.join(ROOT, rel), encoding="utf-8"), 1):
            m = TAG.search(line)
            if not m:
                continue
            ids = [x.strip() for x in m.group(1).split(",")]
            n += 1
            for rid in ids:
                used.setdefault(rid, set()).add("analysis" if py else "code")
                if rid not in R:
                    bad.append(f"{rel}:{no}: row {rid} not in {os.path.relpath(LOG, ROOT)}")
            have = set().union(*(numbers(R[r]) for r in ids if r in R))
            code = re.sub(r"\[[^\]]*\]", "", code_part(line, py))
            for v in sorted(numbers(code) - {0.0}):
                if not any(abs(v - h) <= 1e-12 * max(1.0, abs(v)) for h in have):
                    bad.append(f"{rel}:{no}: {v:g} not in row(s) {', '.join(ids)}")
    for rid in sorted(want):
        where = "analysis" if rid == "MIR-RULE" else "code"
        if where not in used.get(rid, set()):
            bad.append(f"row {rid}: no {where} line names it")
    for b in bad:
        print("FAIL", b)
    print(f"DD 79 sources check: {n} tagged lines, {len(want)} section-11 rows, {len(bad)} problem(s)")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
