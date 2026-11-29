#!/usr/bin/env python3
"""G193 (DD 81: DD 75's shadow state starts empty in every arm). Checks, each printed as "G193 PASS|FAIL <name> ...":
  RUNS      every run rc 0
  SHADOW    the DD75 line in both logs with raised > 0 (the shadow ran and raised traceSigma: the check is not vacuous)
  ARMORDER  every ca_tbl_full csv of the solo run (--arms=ca_tbl_full) is present in the run where other arms ran first,
            and byte-identical to it (RunArm's arm-selection rule: an arm's output does not depend on the arms before it)
  TRACESIG  the traceSigma column of ca_tbl_full's trace and subject traces identical in the two runs (named separately,
            because it is the column the pointer-keyed shadow state leaked into before DD 81)
usage: shadow_arm_order_gate.py <dir>"""
import csv, filecmp, glob, os, re, sys


def main():
    d = sys.argv[1]
    bad = []

    def rep(name, ok, msg=""):
        print(f"G193 {'PASS' if ok else 'FAIL'} {name} {msg}")
        if not ok:
            bad.append(name)

    names = ("solo", "after")
    rcs = {n: (open(os.path.join(d, n + ".rc")).read().strip() if os.path.exists(os.path.join(d, n + ".rc")) else "missing") for n in names}
    rep("RUNS", all(v == "0" for v in rcs.values()), str(rcs))

    raised = {}
    for n in names:
        p = os.path.join(d, n + ".log")
        txt = open(p, errors="replace").read() if os.path.exists(p) else ""
        m = re.search(r"DD75 sigmaShadow cycles=(\d+) raised=(\d+)", txt)
        raised[n] = int(m.group(2)) if m else -1
    rep("SHADOW", all(v > 0 for v in raised.values()), str(raised))

    solo = sorted(os.path.basename(f) for f in glob.glob(os.path.join(d, "solo", "*_ca_tbl_full_*.csv")))
    missing = [f for f in solo if not os.path.exists(os.path.join(d, "after", f))]
    differ = [f for f in solo if f not in missing and not filecmp.cmp(os.path.join(d, "solo", f), os.path.join(d, "after", f), shallow=False)]
    rep("ARMORDER", len(solo) > 0 and not missing and not differ,
        f"{len(solo)} csv, {len(missing)} missing, {len(differ)} differ {differ[:4]}")

    traces = [f for f in solo if f.startswith("trace_") or f.startswith("subjtrace_")]
    rows = diff = 0
    for f in traces:
        a, b = os.path.join(d, "solo", f), os.path.join(d, "after", f)
        if not os.path.exists(b):
            diff += 1
            continue
        ra, rb = list(csv.DictReader(open(a))), list(csv.DictReader(open(b)))
        if len(ra) != len(rb) or not ra or "traceSigma" not in ra[0]:
            diff += 1
            continue
        rows += len(ra)
        diff += sum(1 for x, y in zip(ra, rb) if x["traceSigma"] != y["traceSigma"])
    rep("TRACESIG", len(traces) > 0 and rows > 0 and diff == 0, f"{len(traces)} traces, {rows} rows, {diff} differ")

    print(f"G193 {'PASS' if not bad else 'FAIL'} ({len(bad)} failing: {' '.join(bad)})")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
