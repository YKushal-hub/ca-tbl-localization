#!/usr/bin/env python3
"""MIRROR-1 analysis (report/PREREG_MIRROR1.md). usage: python3 scripts/mirror1_analyse.py <outdir>

Registered rule (fixed before the first run; numbers from row MIR-RULE, docs/SOURCES_COLLAPSE.md):
  I   identity: on seed 3101, in every cell, the pre-DD-79 build and the new build with the flag absent and written false give
      identical output files (files.sha256, run.log and run_id.txt excepted). Fails -> VOID (no verdict).
  R   reachability: ours (ca_tbl_full) tests at least one window in every ROAD-type cell. Fails -> VOID.
  P1  locks: for each judged arm, pooled over the ROAD-type cells, runs mirror-locked at 300 s: on < off, or both 0.
  P2  no harm per cell: for each judged arm and every cell, paired mean of on - off time to reach, 95 % bootstrap upper bound < 120 s.
  P3  no harm per seed: for each judged arm, pooled over all cells, seeds worse by > 120 s <= seeds better by > 120 s.
  B   benefit: ours, pooled over the ROAD-type cells, paired mean of on - off time to reach, 95 % bootstrap upper bound < 0.
  Verdict: PASS WITH BENEFIT (I, R, P1-P3, B); PASS, NO HARM ONLY (I, R, P1-P3, not B); FAIL otherwise.
Judged arms: ca_tbl_full (ours), fixed_threshold, static_2p4. Reported only: static_868, poucet_fusion, false reflections,
gross error at 300 s, the test's counters, designs compared with each other.
Time to reach: realistic_analyse.emergency (searcher within 10 m), never = 4200 s. Bootstrap: camp_spec_analyse.ci (10000 resamples).
"""
import csv
import glob
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp_spec_analyse as cs  # noqa: E402
import realistic_analyse as ra  # noqa: E402

CELLS = ("ROAD1", "ROAD3", "CLUS3", "RAND3", "ROAD3F4", "CREW10", "CREW15", "ROAD3MUL", "CLUS3MUL")
ROADS = ("ROAD1", "ROAD3", "ROAD3F4", "CREW10", "CREW15", "ROAD3MUL")  # camp at x = -4000 (report/DIAG_MIRROR_2026-11-27.md)
SEEDS = range(3101, 3141)
ID_SEED = 3101  # identity runs
JUDGED = ("ca_tbl_full", "fixed_threshold", "static_2p4")
ALL = ("ca_tbl_full", "fixed_threshold", "static_868", "static_2p4", "poucet_fusion")
NEVER = 4200.0  # row MIR-RULE
MARGIN = 120.0  # row MIR-RULE
LOCK_T, LOCK_ERR, LOCK_NEAR, CAMP_X = 300.0, 200.0, 100.0, -4000.0  # row MIR-RULE
CORRECT = 50.0  # row MIR-RULE
EXCL = ("run.log", "run_id.txt")


def trace(d, arm, s):
    return list(csv.DictReader(open(f"{d}/trace_{arm}_seed{s}.csv")))


def at300(d, arm, s):
    for r in csv.DictReader(open(f"{d}/trace_{arm}_seed{s}.csv")):
        if float(r["t"]) == LOCK_T:
            T = (float(r["trueX"]), float(r["trueY"]))
            E = (float(r["estX"]), float(r["estY"]))
            err = float(r["errM"])
            return err > LOCK_ERR and math.dist(E, (2 * CAMP_X - T[0], T[1])) < LOCK_NEAR, err > LOCK_ERR
    return None, None


def hashes(d):
    return {ln.split()[1]: ln.split()[0] for ln in open(f"{d}/files.sha256") if ln.split()[1] not in EXCL}


def main():
    out = sys.argv[1]
    md, problems = ["# MIRROR-1 (scripts/mirror1_analyse.py)", ""], []
    # completeness and build stamps
    dirs = [f"{out}/{c}/{x}_s{s}" for c in CELLS for x in ("off", "on") for s in SEEDS]
    dirs += [f"{out}/{c}/{x}_s{ID_SEED}" for c in CELLS for x in ("base", "false")]
    stamps = set()
    for d in dirs:
        if not os.path.isfile(f"{d}/rc") or open(f"{d}/rc").read().strip() != "0":
            problems.append(f"{d}: missing or non-zero rc")
            continue
        if "/base_s" not in d:
            m = re.search(r"build source (\S+) dirty (\d+)", open(f"{d}/run_id.txt").read())
            stamps.add(m.groups() if m else None)
    md += [f"Runs expected {len(dirs)}; problems {len(problems)}; build stamps of the new build: {sorted(map(str, stamps))}", ""]
    if problems:
        md += ["**INCOMPLETE: no verdict.**", ""] + [f"- {p}" for p in problems[:50]]
        print("\n".join(md))
        return 1
    if len(stamps) != 1 or None in stamps or next(iter(stamps))[1] != "0":
        md += ["**VOID: the new build's stamp is not one clean commit.**"]
        print("\n".join(md))
        return 1
    # I
    idok = True
    md += [f"## I (identity, seed {ID_SEED})", "", "| cell | files compared | base = absent | absent = false |", "|---|---|---|---|"]
    for c in CELLS:
        b, a, f = (hashes(f"{out}/{c}/{x}_s{ID_SEED}") for x in ("base", "off", "false"))
        ok1, ok2 = b == a, a == f
        idok &= ok1 and ok2
        md.append(f"| {c} | {len(b)} | {ok1} | {ok2} |")
    md += ["", f"**I: {'HOLDS' if idok else 'FAILS'}**", ""]
    # R and counters
    cnt = {}
    for c in CELLS:
        for s in SEEDS:
            for ln in open(f"{out}/{c}/on_s{s}/run.log"):
                m = re.match(r"DD79 acquireMirrorTest \((\w+)\): tag-0 windows tested (\d+), reflections applied (\d+);.*skipped "
                             r"\(ranges separate the sides\) (\d+), voided \(reflected solve not at the mirror root\) (\d+); "
                             r"v9: blocked \(no motion evidence\) (\d+)", ln)
                if m:
                    cnt[(c, s, m.group(1))] = tuple(int(v) for v in m.groups()[1:])
    missing = [(c, s, arm) for c in CELLS for s in SEEDS for arm in ALL if (c, s, arm) not in cnt]
    tested = {c: sum(cnt.get((c, s, "ca_tbl_full"), (0,))[0] for s in SEEDS) for c in CELLS}
    rok = all(tested[c] > 0 for c in ROADS) and not missing
    md += ["## R (reachability)", "", f"ours, windows tested per cell: {tested}; DD79 lines missing: {len(missing)}", "",
           f"**R: {'HOLDS' if rok else 'FAILS'}**", ""]
    # per run measures
    T = {}
    for c in CELLS:
        for x in ("off", "on"):
            for s in SEEDS:
                d = f"{out}/{c}/{x}_s{s}"
                for arm in ALL:
                    t = ra.emergency(d, arm)["treach_s"]
                    lock, gross = at300(d, arm, s)
                    if lock is None:
                        problems.append(f"{d} {arm}: no trace row at t = {LOCK_T}")
                    T[(c, x, s, arm)] = (bool(lock) and c in ROADS, bool(gross), NEVER if math.isnan(t) else t)
    p1 = p2 = p3 = True
    md += ["## P1-P3 (judged arms)", "", "| arm | locks off -> on (ROAD-type) | P1 | worse / better by > 120 s | P3 |", "|---|---|---|---|---|"]
    for arm in JUDGED:
        lo = sum(T[(c, "off", s, arm)][0] for c in ROADS for s in SEEDS)
        ln = sum(T[(c, "on", s, arm)][0] for c in ROADS for s in SEEDS)
        a = ln < lo or (lo == 0 and ln == 0)
        dv = [T[(c, "on", s, arm)][2] - T[(c, "off", s, arm)][2] for c in CELLS for s in SEEDS]
        w, b = sum(v > MARGIN for v in dv), sum(v < -MARGIN for v in dv)
        p1 &= a
        p3 &= w <= b
        md.append(f"| {arm} | {lo} -> {ln} | {a} | {w} / {b} | {w <= b} |")
    md += ["", "Paired mean on - off time to reach (s) [95 % bootstrap]; P2 needs every upper bound < 120 s:", "",
           "| cell | " + " | ".join(JUDGED) + " |", "|---|" + "---|" * len(JUDGED)]
    for c in CELLS:
        row = []
        for arm in JUDGED:
            m, l, h = cs.ci([T[(c, "on", s, arm)][2] - T[(c, "off", s, arm)][2] for s in SEEDS])
            ok = h < MARGIN if not math.isnan(h) else m < MARGIN
            p2 &= ok
            row.append(f"{m:+.0f} [{l:+.0f}, {h:+.0f}]{'' if ok else ' **x**'}")
        md.append(f"| {c} | " + " | ".join(row) + " |")
    m, l, h = cs.ci([T[(c, "on", s, "ca_tbl_full")][2] - T[(c, "off", s, "ca_tbl_full")][2] for c in ROADS for s in SEEDS])
    bok = h < 0.0
    md += ["", f"**P1: {'HOLDS' if p1 else 'FAILS'}  P2: {'HOLDS' if p2 else 'FAILS'}  P3: {'HOLDS' if p3 else 'FAILS'}**", "",
           f"B: ours, ROAD-type cells pooled ({len(ROADS) * len(SEEDS)} paired runs): {m:+.1f} s [{l:+.1f}, {h:+.1f}] -> "
           f"**B: {'HOLDS' if bok else 'FAILS'}**", ""]
    if problems:
        md += ["**Problems (no verdict):**"] + [f"- {p}" for p in problems[:50]]
        verdict = "NO VERDICT (problems)"
    elif not (idok and rok):
        verdict = "VOID (I or R fails)"
    elif p1 and p2 and p3:
        verdict = "PASS WITH BENEFIT" if bok else "PASS, NO HARM ONLY"
    else:
        verdict = "FAIL"
    md += [f"## Verdict: {verdict}", ""]
    # report only
    md += ["## Reported, no prediction", "", "Reflections (every arm): time of the first trace difference, error off -> on there; "
           "correct track = off error < 50 m.", ""]
    nfalse = nall = 0
    for c in CELLS:
        for s in SEEDS:
            for arm in ALL:
                k = cnt.get((c, s, arm), (0, 0))[1]
                if k == 0:
                    continue
                A_, B_ = trace(f"{out}/{c}/off_s{s}", arm, s), trace(f"{out}/{c}/on_s{s}", arm, s)
                i = next((j for j in range(min(len(A_), len(B_))) if (A_[j]["estX"], A_[j]["estY"]) != (B_[j]["estX"], B_[j]["estY"])), None)
                nall += 1
                if i is None:
                    md.append(f"- {c} s{s} {arm} x{k}: no divergence")
                    continue
                eo, en = float(A_[i]["errM"]), float(B_[i]["errM"])
                bad = eo < CORRECT
                nfalse += bad
                md.append(f"- {c} s{s} {arm} x{k}: t = {float(A_[i]['t']):.0f} s, error {eo:.0f} -> {en:.0f} m"
                          f"{' **reflected a correct track**' if bad else ''}; time to reach {T[(c, 'off', s, arm)][2]:.0f} -> {T[(c, 'on', s, arm)][2]:.0f} s")
    pr = len(CELLS) * len(SEEDS) * len(ALL)
    md += ["", f"Policy-runs with a reflection: {nall} of {pr}; of correct tracks: {nfalse} (budget: at most 0.001 per policy-run, "
           f"i.e. {0.001 * pr:.2f} expected at most)", ""]
    md += ["Counters (on runs, sum over seeds): tested / reflections / skipped (C2') / voided (C3) / blocked (C4)", "",
           "| cell | " + " | ".join(ALL) + " |", "|---|" + "---|" * len(ALL)]
    for c in CELLS:
        md.append(f"| {c} | " + " | ".join("/".join(str(sum(cnt.get((c, s, arm), (0,) * 5)[q] for s in SEEDS)) for q in range(5))
                                         for arm in ALL) + " |")
    md += ["", "Error > 200 m at 300 s, runs off -> on:", "", "| cell | " + " | ".join(ALL) + " |", "|---|" + "---|" * len(ALL)]
    for c in CELLS:
        md.append(f"| {c} | " + " | ".join(f"{sum(T[(c, 'off', s, a)][1] for s in SEEDS)} -> {sum(T[(c, 'on', s, a)][1] for s in SEEDS)}"
                                         for a in ALL) + " |")
    md += ["", "Unjudged arms, paired mean on - off time to reach (s) [95 %]:", "", "| cell | static_868 | poucet_fusion |", "|---|---|---|"]
    for c in CELLS:
        md.append(f"| {c} | " + " | ".join("{:+.0f} [{:+.0f}, {:+.0f}]".format(*cs.ci([T[(c, 'on', s, a)][2] - T[(c, 'off', s, a)][2] for s in SEEDS]))
                                         for a in ("static_868", "poucet_fusion")) + " |")
    md += ["", "Designs compared, mean time to reach difference (s) [95 %], off and on:", "",
           "| cell | ours - threshold off | on | ours - 2.4 only off | on |", "|---|---|---|---|---|"]
    for c in CELLS:
        cells = []
        for other in ("fixed_threshold", "static_2p4"):
            for x in ("off", "on"):
                cells.append("{:+.0f} [{:+.0f}, {:+.0f}]".format(*cs.ci([T[(c, x, s, 'ca_tbl_full')][2] - T[(c, x, s, other)][2] for s in SEEDS])))
        md.append(f"| {c} | " + " | ".join(cells) + " |")
    text = "\n".join(md) + "\n"
    open(os.path.join(out, "MIRROR1.md"), "w").write(text)
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
