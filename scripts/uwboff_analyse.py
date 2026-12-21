#!/usr/bin/env python3
"""UWB-OFF (report/PREREG_UWB_OFF.md): ca_tbl_full with the default ladder (FULL) against --maxActiveTier=2 (CAP), REALISTIC-14's nine emergency
cells, seeds 2401-2420. Paired 95 % bootstrap over seeds (camp_spec_analyse.ci); "never" = 4200 s.
  U1  CAP - FULL treach_s within +/-120 s in >= 7 of 9 cells
  U2  approach error (median errM of tag 0 over the 48 cycles ending at the cycle treach_s is met; seeds on which both runs arrived; cell excluded
      below 10 such seeds): CAP worse by >= 1.0 m with the interval's lower bound > 0, in >= 5 of 9 cells
  U3  subjJ_per_h: CAP below FULL in every cell by 1 to 8 % of the FULL mean
usage: uwboff_analyse.py <outdir>
"""
import csv, math, os, re, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp_spec_analyse as cs  # noqa: E402
import realistic_analyse as ra  # noqa: E402

SITES = ["ROAD1", "ROAD3", "CLUS3", "RAND3", "ROAD3F4", "CREW10", "CREW15", "ROAD3MUL", "CLUS3MUL"]
SEEDS = list(range(2401, 2421))
CENS = 4200.0
CYC = 2.5


def approach_err(d, arm, treach):
    seed = re.search(r"s(\d+)/?$", d).group(1)
    ta = ra.alarm_time(d)
    t_end = ta + treach
    rows = [(round(float(r["t"]), 2), float(r["errM"])) for r in csv.DictReader(open(os.path.join(d, f"trace_{arm}_seed{seed}.csv")))]
    w = [e for t, e in rows if t_end - 48 * CYC < t <= t_end]
    return float(np.median(w)) if w else float("nan")


def uwb_leak(d):
    n = 0.0
    for r in csv.DictReader(open(os.path.join(d, "subject_summary.csv"))):
        n += float(r.get("cycles_uwb", 0) or 0) + float(r.get("tx_uwb", 0) or 0)
    return n


def load(out, st, v, arm, problems):
    X = {}
    for s in SEEDS:
        d = os.path.join(out, f"E_{st}_{v}", f"s{s}")
        if not cs.ok(d):
            problems.append(f"{d}: missing or rc not 0"); continue
        m = re.search(r"^source (\S+) dirty (\d+)", open(os.path.join(d, "run_id.txt")).read(), re.M) if os.path.exists(os.path.join(d, "run_id.txt")) else None
        if not m or m.group(2) != "0":
            problems.append(f"{d}: not dirty 0")
        if v == "CAP" and arm == "ca_tbl_full":
            rows = [r for r in csv.DictReader(open(os.path.join(d, "subject_summary.csv"))) if r["arm"] == arm]
            leak = sum(float(r.get("cycles_uwb", 0) or 0) + float(r.get("tx_uwb", 0) or 0) for r in rows)
            if leak > 0:
                problems.append(f"LEAK {d}: UWB cycles or tx above zero in a CAP run")
        x = dict(ra.quiet(d, arm)); x.update(ra.emergency(d, arm))
        arrived = not math.isnan(x["treach_s"])
        x["arrived"] = arrived
        x["treach_s"] = x["treach_s"] if arrived else CENS
        for k in ("t25_s", "t5_s"):
            x[k] = CENS if math.isnan(x[k]) else x[k]
        x["appr"] = approach_err(d, arm, x["treach_s"]) if arrived else float("nan")
        x["uwbcyc"] = sum(float(r["cycles_uwb"]) for r in csv.DictReader(open(os.path.join(d, "subject_summary.csv"))) if r["arm"] == arm)
        t = open(os.path.join(d, "run.log"), errors="replace").read()
        mm = re.search(r"MT-1 maxActiveTier \(%s\): cap 2, steps into UWB refused (\d+)" % arm, t)
        x["refused"] = float(mm.group(1)) if mm else float("nan")
        X[s] = x
    return X


def pr(A, B, k):
    s = sorted(set(A) & set(B))
    return cs.ci([A[i][k] - B[i][k] for i in s]) if s else (float("nan"),) * 3


def main():
    out = sys.argv[1]
    problems, D = [], {}
    for st in SITES:
        for lab, v, arm in (("full", "FULL", "ca_tbl_full"), ("cap", "CAP", "ca_tbl_full"), ("fthr_full", "FULL", "fixed_threshold"),
                            ("fthr_cap", "CAP", "fixed_threshold"), ("2.4", "FULL", "static_2p4")):
            D[(st, lab)] = load(out, st, v, arm, problems)
    md = ["# UWB-OFF result tables", "", f"Problems: {len(problems)}"] + [f"- {p}" for p in problems[:60]]
    md += ["", "## U1 (CAP - FULL, ca_tbl_full, treach_s)", "", "| cell | mean diff (s) [95 %] | within +/-120 s |", "|---|---|---|"]
    u1n = 0
    for st in SITES:
        m, lo, hi = pr(D[(st, "cap")], D[(st, "full")], "treach_s")
        ok = abs(m) <= 120 if not math.isnan(m) else False
        u1n += ok
        md.append(f"| {st} | {cs.fmt(m, lo, hi, p=0)} | {'yes' if ok else 'NO'} |")
    md += ["", f"**U1: {'HOLDS' if u1n >= 7 else 'FAILS'}** ({u1n} of 9 cells within 120 s)"]
    md += ["", "## U2 (CAP - FULL, ca_tbl_full, median error of tag 0 over the 120 s before arrival, m)", "", "| cell | seeds both arrived | mean diff [95 %] | worse by >= 1 m, lower bound > 0 |", "|---|---|---|---|"]
    u2n, u2x = 0, 0
    for st in SITES:
        A = {s: x for s, x in D[(st, "cap")].items() if x["arrived"]}
        B = {s: x for s, x in D[(st, "full")].items() if x["arrived"]}
        n = len(set(A) & set(B))
        if n < 10:
            u2x += 1
            md.append(f"| {st} | {n} | excluded (< 10 seeds) | - |"); continue
        m, lo, hi = pr(A, B, "appr")
        ok = m >= 1.0 and lo > 0
        u2n += ok
        md.append(f"| {st} | {n} | {cs.fmt(m, lo, hi, p=2)} | {'yes' if ok else 'no'} |")
    md += ["", f"**U2: {'HOLDS' if u2n >= 5 else 'FAILS'}** ({u2n} of {9 - u2x} evaluated cells; {u2x} excluded)"]
    md += ["", "## U3 (ca_tbl_full J/h, CAP vs FULL)", "", "| cell | FULL J/h | CAP J/h | saving % [95 %] | in 1-8 % |", "|---|---|---|---|---|"]
    u3 = True
    for st in SITES:
        A, B = D[(st, "cap")], D[(st, "full")]
        mf = float(np.mean([x["subjJ_per_h"] for x in B.values()]))
        mc = float(np.mean([x["subjJ_per_h"] for x in A.values()]))
        m, lo, hi = pr(B, A, "subjJ_per_h")  # FULL - CAP, positive = CAP saves
        pct = 100 * m / mf
        ok = 1.0 <= pct <= 8.0
        u3 = u3 and ok
        md.append(f"| {st} | {mf:.1f} | {mc:.1f} | {pct:.1f} [{100*lo/mf:.1f}, {100*hi/mf:.1f}] | {'yes' if ok else 'NO'} |")
    md += ["", f"**U3: {'HOLDS' if u3 else 'FAILS'}**"]
    md += ["", "## Reported without a prediction", "", "| cell | metric | CAP - FULL (ours) | CAP - FULL (flat threshold) | 2.4 only - FULL (ours) |", "|---|---|---|---|---|"]
    for st in SITES:
        for k, p in (("t25_s", 0), ("t5_s", 0), ("A25_five", 3), ("A250_five", 3), ("treach_s", 0), ("subjJ_per_h", 1)):
            md.append(f"| {st} | {k} | {cs.fmt(*pr(D[(st,'cap')], D[(st,'full')], k), p=p)} | {cs.fmt(*pr(D[(st,'fthr_cap')], D[(st,'fthr_full')], k), p=p)} | {cs.fmt(*pr(D[(st,'2.4')], D[(st,'full')], k), p=p)} |")
    md += ["", "## UWB activity", "", "| cell | FULL UWB cycles per run | CAP steps refused per run |", "|---|---|---|"]
    for st in SITES:
        md.append(f"| {st} | {np.mean([x['uwbcyc'] for x in D[(st,'full')].values()]):.1f} | {np.nanmean([x['refused'] for x in D[(st,'cap')].values()]):.1f} |")
    open(os.path.join(out, "UWBOFF.md"), "w").write("\n".join(md) + "\n")
    print("\n".join(md[:6]))
    print("wrote", os.path.join(out, "UWBOFF.md"))


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__); sys.exit(2)
    main()
