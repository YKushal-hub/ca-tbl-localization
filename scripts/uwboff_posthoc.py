#!/usr/bin/env python3
"""UWB-OFF, exploratory (written after the registered verdicts were seen; tests no registered prediction).
Asks why U2 failed: tag 0 of ca_tbl_full, FULL against CAP, in three windows of 48 cycles (120 s) or fewer:
  pre    the 48 cycles ending at arrival (the U2 window)
  post   the 48 cycles after arrival
  close  every cycle after the alarm with a searcher within 5.4 m (UWB's 80 % delivery range)
usage: uwboff_posthoc.py <outdir>
"""
import csv, math, os, sys
from multiprocessing import Pool
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp_spec_analyse as cs  # noqa: E402
import realistic_analyse as ra  # noqa: E402
import uwboff_analyse as ub  # noqa: E402

ARM = "ca_tbl_full"


def one(a):
    out, st, v, s = a
    d = os.path.join(out, f"E_{st}_{v}", f"s{s}")
    ta = ra.alarm_time(d)
    pos = {}
    for r in csv.DictReader(open(os.path.join(d, f"nodes_{ARM}_seed{s}.csv"))):
        pos.setdefault(round(float(r["t"]), 2), {})[int(r["nodeId"])] = (float(r["x"]), float(r["y"]))
    R = []
    for r in csv.DictReader(open(os.path.join(d, f"trace_{ARM}_seed{s}.csv"))):
        t = round(float(r["t"]), 2)
        p = pos.get(t, {})
        if t < ta or 1 not in p:
            continue
        dist = min((math.dist(q, p[1]) for i, q in p.items() if i >= 500), default=float("inf"))
        R.append((t, dist, float(r["errM"]), r["activeTier"] == "UWB", r["fixTier"] == "UWB" and r["hadFix"] == "1"))
    ta2 = next((t for t, dist, *_ in R if dist <= ra.REACH_M), None)
    res = {"dmin": min((x[1] for x in R), default=float("nan")), "arrived": ta2 is not None}
    if ta2 is not None:
        w = {"pre": [x for x in R if ta2 - 48 * ub.CYC < x[0] <= ta2], "post": [x for x in R if ta2 < x[0] <= ta2 + 48 * ub.CYC],
             "close": [x for x in R if x[1] <= 5.4]}
        for k, x in w.items():
            res[k] = (len(x), float(np.median([y[2] for y in x])) if x else float("nan"), sum(y[3] for y in x), sum(y[4] for y in x))
    return (st, v, s), res


def main():
    out = sys.argv[1]
    jobs = [(out, st, v, s) for st in ub.SITES for v in ("FULL", "CAP") for s in ub.SEEDS]
    with Pool(4) as p:
        D = dict(p.map(one, jobs, chunksize=4))
    for k in ("pre", "post", "close"):
        print(f"\n## {k}\n\n| cell | seeds | FULL median err (m) | CAP median err (m) | CAP - FULL [95 %] | FULL cycles | UWB active | UWB fix |\n|---|---|---|---|---|---|---|---|")
        for st in ub.SITES:
            S = [s for s in ub.SEEDS if all(D[st, v, s]["arrived"] and D[st, v, s][k][0] > 0 for v in ("FULL", "CAP"))]
            if not S:
                print(f"| {st} | 0 | - | - | - | - | - | - |"); continue
            f, c = [[D[st, v, s][k] for s in S] for v in ("FULL", "CAP")]
            diff = cs.ci([a[1] - b[1] for a, b in zip(c, f)])
            print(f"| {st} | {len(S)} | {np.mean([x[1] for x in f]):.2f} | {np.mean([x[1] for x in c]):.2f} | {cs.fmt(*diff, p=2)} | "
                  f"{sum(x[0] for x in f)} | {sum(x[2] for x in f)} | {sum(x[3] for x in f)} |")
    print("\n## closest approach of a searcher, FULL, arrived seeds (m): median, max")
    for st in ub.SITES:
        x = [D[st, "FULL", s]["dmin"] for s in ub.SEEDS if D[st, "FULL", s]["arrived"]]
        print(f"- {st}: {np.median(x):.2f}, {max(x):.2f} (n={len(x)})" if x else f"- {st}: none arrived")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__); sys.exit(2)
    main()
