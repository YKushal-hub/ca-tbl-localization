#!/usr/bin/env python3
"""TIER-ABLATION (report/PREREG_TIER_ABLATION.md): each tier removed in turn against ca_tbl_full (FULL), nine emergency cells, seeds 2401-2420.
FULL and no-UWB (CAP) come from the UWB-off campaign, no-2.4 and no-868 from this one. Loading, censoring ("never" = 4200 s), approach error and the
paired bootstrap are uwboff_analyse.py's. All differences are variant - FULL, so positive is later / less accurate / dearer.
  V1  no-2.4 treach_s more than +120 s in >= 5 of 9 cells
  V2  no-868 subjJ_per_h at least 20 % above FULL in every cell
  V3  no-868 treach_s within +/-120 s in >= 7 of 9 cells
  V4  cells with approach error worse by >= 1.0 m, lower bound > 0 (>= 10 seeds both arrived): strictly most for no-UWB
usage: tier_ablation_analyse.py <uwboff outdir> <tier-ablation outdir>
"""
import csv, filecmp, math, os, sys
from multiprocessing import Pool
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp_spec_analyse as cs  # noqa: E402
import uwboff_analyse as ub  # noqa: E402

VAR = [("no-UWB", "CAP", "ca_tbl_full"), ("no-2.4", "NO24", "ca_tbl_two_tier"), ("no-868", "NO868", "ca_tbl_no868")]


def leaks(out, st, v, arm, cols, problems):
    """The removed radio must have neither active cycles nor transmit energy on any subject."""
    for s in ub.SEEDS:
        f = os.path.join(out, f"E_{st}_{v}", f"s{s}", "subject_summary.csv")
        if os.path.exists(f):
            rows = [r for r in csv.DictReader(open(f)) if r["arm"] == arm]
            if not rows:
                problems.append(f"{f}: no {arm} rows")
            elif sum(float(r[c]) for r in rows for c in cols) > 0:
                problems.append(f"LEAK {f}: {'/'.join(cols)} above zero")


def verify(o1, o2, st, problems):
    """Same ca_tbl_full trace from both binaries, and the same two-tier trace alone and beside another arm."""
    v = os.path.join(o2, f"E_{st}_VERIFY", "s2401")
    pairs = [(os.path.join(o1, f"E_{st}_FULL", "s2401"), "ca_tbl_full"), (os.path.join(o2, f"E_{st}_NO24", "s2401"), "ca_tbl_two_tier")]
    good = True
    for d, arm in pairs:
        a, b = (os.path.join(x, f"trace_{arm}_seed2401.csv") for x in (d, v))
        same = os.path.exists(a) and os.path.exists(b) and os.path.getsize(a) > 0 and filecmp.cmp(a, b, shallow=False)
        if not same:
            problems.append(f"INDEPENDENCE {st}: {arm} trace differs or is missing ({a} vs {b})")
        good = good and same
    return good


def load(a):
    P = []
    return ub.load(*a, P), P


def main():
    o1, o2 = sys.argv[1:3]
    P, D = [], {}
    jobs = {(st, lab): (o1 if lab in ("full", "no-UWB") else o2, st, v, arm) for st in ub.SITES for lab, v, arm in [("full", "FULL", "ca_tbl_full")] + VAR}
    with Pool(6) as pool:
        L = dict(zip(jobs, pool.map(load, jobs.values(), chunksize=1)))
    for st in ub.SITES:
        for lab in ["full"] + [x[0] for x in VAR]:
            D[st, lab], q = L[st, lab]
            P += q
        leaks(o2, st, "NO24", "ca_tbl_two_tier", ("cycles_2p4", "tx_2p4"), P)
        leaks(o2, st, "NO868", "ca_tbl_no868", ("cycles_868", "tx_868"), P)
    nv = sum(verify(o1, o2, st, P) for st in ub.SITES)
    labs = [x[0] for x in VAR]
    md = ["# TIER-ABLATION result tables", "", f"Problems: {len(P)}"] + [f"- {p}" for p in P[:60]]
    md += ["", f"Independence check: {nv} of 9 cells identical."]

    reach, appr, energy = {l: {} for l in labs}, {l: {} for l in labs}, {l: {} for l in labs}
    md += ["", "## Arrival: variant - FULL, treach_s (s) [95 %]", "", "| cell | " + " | ".join(labs) + " | arrived FULL / " + " / ".join(labs) + " |", "|---|---|---|---|---|"]
    for st in ub.SITES:
        for l in labs:
            reach[l][st] = ub.pr(D[st, l], D[st, "full"], "treach_s")
        arr = " / ".join(str(sum(x["arrived"] for x in D[st, l].values())) for l in ["full"] + labs)
        md.append(f"| {st} | " + " | ".join(cs.fmt(*reach[l][st], p=0) for l in labs) + f" | {arr} |")
    v1 = sum(m[0] > 120 for m in reach["no-2.4"].values())
    v3 = sum(abs(m[0]) <= 120 for m in reach["no-868"].values())
    md += ["", f"**V1: {'HOLDS' if v1 >= 5 else 'FAILS'}** ({v1} of 9 cells more than 120 s later)", "", f"**V3: {'HOLDS' if v3 >= 7 else 'FAILS'}** ({v3} of 9 cells within 120 s)"]

    md += ["", "## Energy: J/h, and variant - FULL as % of FULL [95 %]", "", "| cell | FULL J/h | " + " | ".join(labs) + " |", "|---|---|---|---|---|"]
    for st in ub.SITES:
        mf = float(np.mean([x["subjJ_per_h"] for x in D[st, "full"].values()])) if D[st, "full"] else float("nan")
        for l in labs:
            energy[l][st] = tuple(100 * q / mf for q in ub.pr(D[st, l], D[st, "full"], "subjJ_per_h"))
        md.append(f"| {st} | {mf:.1f} | " + " | ".join(cs.fmt(*energy[l][st], p=1) for l in labs) + " |")
    v2 = sum(m[0] >= 20 for m in energy["no-868"].values())
    md += ["", f"**V2: {'HOLDS' if v2 == 9 else 'FAILS'}** ({v2} of 9 cells at least 20 % above FULL)"]

    md += ["", "## Approach error: variant - FULL, median error of tag 0 over the 120 s before arrival (m) [95 %] (seeds both arrived)", "", "| cell | " + " | ".join(labs) + " |", "|---|---|---|---|"]
    cnt = dict.fromkeys(labs, 0)
    for st in ub.SITES:
        c = []
        for l in labs:
            A = {s: x for s, x in D[st, l].items() if x["arrived"]}
            B = {s: x for s, x in D[st, "full"].items() if x["arrived"]}
            n = len(set(A) & set(B))
            if n < 10:
                c.append(f"excluded ({n})"); continue
            m, lo, hi = ub.pr(A, B, "appr")
            w = m >= 1.0 and lo > 0
            cnt[l] += w
            c.append(cs.fmt(m, lo, hi, p=2) + f" ({n})" + (" **worse**" if w else ""))
        md.append(f"| {st} | " + " | ".join(c) + " |")
    v4 = cnt["no-UWB"] > max(cnt["no-2.4"], cnt["no-868"])
    md += ["", f"**V4: {'HOLDS' if v4 else 'FAILS'}** (cells worse by >= 1 m: " + ", ".join(f"{l} {cnt[l]}" for l in labs) + ")"]

    md += ["", "## Reported without a prediction (variant - FULL)", "", "| cell | metric | " + " | ".join(labs) + " |", "|---|---|---|---|---|"]
    for st in ub.SITES:
        for k, p in (("t25_s", 0), ("t5_s", 0), ("A25_five", 3), ("A250_five", 3)):
            md.append(f"| {st} | {k} | " + " | ".join(cs.fmt(*ub.pr(D[st, l], D[st, "full"], k), p=p) for l in labs) + " |")
        u = [np.mean([x["uwbcyc"] for x in D[st, l].values()]) if D[st, l] else math.nan for l in ["full"] + labs]
        md.append(f"| {st} | UWB cycles per run (FULL {u[0]:.1f}) | " + " | ".join(f"{q:.1f}" for q in u[1:]) + " |")
    f = os.path.join(o2, "TIER_ABLATION.md")
    open(f, "w").write("\n".join(md) + "\n")
    print("\n".join(x for x in md if x.startswith(("**V", "Problems", "Indep"))))
    print("wrote", f)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(__doc__); sys.exit(2)
    main()
