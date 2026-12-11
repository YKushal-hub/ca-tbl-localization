#!/usr/bin/env python3
"""ZEROGAIN-CATBL analysis (report/PREREG_ZEROGAIN_CATBL.md). Reads only <dir>/<cfg>_<off|on>/s<seed>/ and <dir>/bin, <dir>/build.sha256, <dir>/RUN.md;
writes nothing. Prints every number and the verdict by the registered rule.

Cells: A_cur and B_cur (the current preset + --acquireMirrorTest=true + --lostModeInflate=false on every cell), each with --benefitZeroGainCheapest=false
(dir *_off, replicates MIRROR-CATBL's primary group) and =true (dir *_on, PRIMARY), seeds 3261-3280, arms ca_tbl_full, fixed_threshold, static_2p4.
PRIMARY (the verdict), on the *_on cells only: the BEN win rule, verbatim, paired by seed, ca_tbl_full - fixed_threshold, per configuration:
  CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the
  lower bound of the A(25 m) difference CI is above -0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES.
  Otherwise: DOES NOT BEAT.
The *_off cells get the same statistics, labelled DESCRIPTIVE; they do not enter the verdict.
PREDICTIONS Z1-Z4 and the stated expectation are reported SUPPORTED / FALSIFIED (see main()).
INVALID (no verdict, no prediction claim) if any validity condition fails (see validity()).
Bootstrap: scripts/camp_spec_analyse.ci, B = 10000, numpy default_rng(20261004) re-seeded before EVERY interval.

usage: zerogain_catbl_analyse.py <campaign dir>
       zerogain_catbl_analyse.py --selftest <toy dir>   (toy data only: seeds are the s* directories found, the registered hash is not required;
                                                       the output is headed SELFTEST and is not a campaign result)
"""
import csv
import hashlib
import math
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp_spec_analyse as cs  # noqa: E402
from goal_report import cell as goal_cell  # noqa: E402

REG_SHA = "571c2b0dbcc4bb98c0011b28699c11ccd73ba257dcafdf18f49daee9d66aa64c"
BINNAME = "ns3.47-ca_tbl_causal_sim-optimized"
SEEDS = list(range(3261, 3281))
PRIM = ["A_cur", "B_cur"]
MODES = ["off", "on"]  # --benefitZeroGainCheapest false / true
CB, FT, S24 = "ca_tbl_full", "fixed_threshold", "static_2p4"
ARMS = [CB, FT, S24]
MARGIN = -0.010
LAMBDA = 100.0
Z3_DE_MAX = 0.2         # Z3: B_cur ca_tbl_full |mean dE ON-OFF| below this (J)
Z3_A_BAND = 0.010       # Z3: B_cur ca_tbl_full dA(25 m) ON-OFF CI inside +-this
LOSTFRAC = 100.0        # "lost" = tag-0 cycle with errM > 100 m
SEED0 = 20261004
BASE_FLAGS = ["--arms=ca_tbl_full,fixed_threshold,static_2p4", "--benefitArm=ca_tbl", "--benefitLambda=100", "--benefitSkip868=true",
              "--duration=1800", "--specProfile=true", "--acquireMirrorTest=true", "--lostModeInflate=false"]
SKIP_RE = re.compile(r"TII-1 benefitSkip868 \((\w+), lambda ([0-9.]+) m\^2/J\): 868 MHz slots considered (\d+), skipped (\d+)")
DD79_RE = re.compile(r"^DD79 acquireMirrorTest \((\w+)\): tag-0 windows tested (\d+), reflections applied (\d+)", re.M)
LOST_RE = re.compile(r"LOST-1 lostModeInflate \((\w+)\)")
ZG_RE = re.compile(r"ZG-1 benefitZeroGainCheapest \((\w+)\): escalations (\d+) \(tag 0 (\d+)\)")


def ci(v):
    cs.RNG = np.random.default_rng(SEED0)
    return cs.ci(v)


def fmt(t, p=3):
    return cs.fmt(*t, p=p)


def read(p):
    try:
        return open(p, errors="replace").read()
    except OSError:
        return ""


def cdir(out, cfg, mode, s):
    return os.path.join(out, f"{cfg}_{mode}", f"s{s}")


def tag0_errs(d, arm, seed):
    p = os.path.join(d, f"trace_{arm}_seed{seed}.csv")
    return np.array([float(r["errM"]) for r in csv.DictReader(open(p))], dtype=float)


def subj_occ(d, arm, seed):
    """Mean over subjects 2-5 of the fraction of cycles whose ACTIVE tier is 868 MHz, and mean 868<->2.4 GHz switches per subject."""
    occ, sw = [], []
    for k in range(2, 6):
        p = os.path.join(d, f"subjtrace_{arm}_seed{seed}_subj{k}.csv")
        t = [r["activeTier"] for r in csv.DictReader(open(p))]
        occ.append(float(np.mean([x == "868MHz" for x in t])))
        sw.append(float(sum(1 for i in range(1, len(t)) if t[i] != t[i - 1] and {t[i], t[i - 1]} == {"868MHz", "2.4GHz"})))
    return float(np.mean(occ)), float(np.mean(sw))


def row(d, arm, seed, zg_line):
    g = goal_cell(d, arm)
    if not g:
        return None
    e = tag0_errs(d, arm, seed)
    esc, esc0 = zg_line.get(arm, (float("nan"), float("nan")))
    occ, sw = subj_occ(d, arm, seed)
    return {"a0": g[0], "a5": g[1], "cep95": g[2], "E": g[3], "lost0": float(np.mean(e > LOSTFRAC)), "cycles0": float(len(e)),
            "esc": esc, "esc0": esc0, "occ": occ, "sw": sw}


def flat_identical(out, seeds):
    """Z4 evidence: for every cell and seed, every per-arm output file of fixed_threshold and static_2p4 is byte-identical OFF vs ON
    (cmp on files whose name carries the arm), and their arm_summary / subject_summary rows are equal. Returns (files compared, differing list)."""
    n, bad = 0, []
    for g in PRIM:
        for s in seeds:
            a, b = cdir(out, g, "off", s), cdir(out, g, "on", s)
            if not (os.path.isdir(a) and os.path.isdir(b)):
                continue
            for arm in (FT, S24):
                for f in sorted(os.listdir(a)):
                    if f"_{arm}_" in f:
                        n += 1
                        fb = os.path.join(b, f)
                        if not os.path.exists(fb) or open(os.path.join(a, f), "rb").read() != open(fb, "rb").read():
                            bad.append(f"{g}/s{s}/{f}")
                for sumf in ("arm_summary.csv", "subject_summary.csv"):
                    ra = [ln for ln in read(os.path.join(a, sumf)).splitlines() if ln.startswith(arm + ",")]
                    rb = [ln for ln in read(os.path.join(b, sumf)).splitlines() if ln.startswith(arm + ",")]
                    n += 1
                    if ra != rb or not ra:
                        bad.append(f"{g}/s{s}/{sumf}:{arm}")
    return n, bad


def validity(out, seeds, selftest):
    P = []
    man = os.path.join(out, "build.sha256")
    binhash = None
    if not os.path.exists(man):
        P.append("build.sha256 missing: no frozen-binary manifest")
    else:
        for ln in read(man).splitlines():
            h, _, rel = ln.partition("  ")
            f = os.path.join(out, "bin", rel)
            if not os.path.exists(f):
                P.append(f"manifest file missing: {rel}")
                continue
            if hashlib.sha256(open(f, "rb").read()).hexdigest() != h:
                P.append(f"HASH MISMATCH: {rel}")
            if rel == BINNAME:
                binhash = h
        if binhash is None:
            P.append("manifest has no line for the binary")
        elif binhash != REG_SHA and not selftest:
            P.append(f"manifest binary {binhash[:12]} is not the registered {REG_SHA[:12]}")
    if "manifest mismatch" in read(os.path.join(out, "RUN.md")):
        P.append("RUN.md records a manifest mismatch before a cell")
    sources, skipinfo, lost = set(), {}, {}  # lost: ZG-1 lines of the ON cells
    dd79 = {}
    for g in PRIM:
        for mode in MODES:
            for s in seeds:
                d = cdir(out, g, mode, s)
                tag = f"{g}_{mode}/s{s}"
                rc = read(os.path.join(d, "rc")).strip()
                if rc == "":
                    P.append(f"{tag}: no rc file (cell missing or unfinished)")
                    continue
                if rc != "0":
                    P.append(f"{tag}: exit status {rc}, not 0")
                    continue
                rid = read(os.path.join(d, "run_id.txt"))
                m = re.search(r"^source (\S+) dirty (\d+)", rid, re.M)
                if not m or m.group(2) != "0":
                    P.append(f"{tag}: run_id.txt not 'dirty 0'")
                else:
                    sources.add(m.group(1))
                mb = re.search(r"^binary sha256 (\w+)", rid, re.M)
                if not mb or (binhash and mb.group(1) != binhash):
                    P.append(f"{tag}: run_id.txt binary hash is not the manifest's")
                cmd = next((ln for ln in rid.splitlines() if "--arms=" in ln), "")
                want = BASE_FLAGS + [f"--benefitZeroGainCheapest={'true' if mode == 'on' else 'false'}"]
                if g == "B_cur":
                    want += ["--boxHalf=750", "--finderMode=1"]
                for fl in want:
                    if not re.search(re.escape(fl) + r"(\s|$)", cmd):
                        P.append(f"{tag}: command line lacks {fl}")
                if f"--seed={s}" not in cmd.split():
                    P.append(f"{tag}: command line lacks --seed={s}")
                lg = read(os.path.join(d, "run.log"))
                lines = {m2.group(1): (float(m2.group(2)), int(m2.group(3)), int(m2.group(4))) for m2 in SKIP_RE.finditer(lg)}
                if CB not in lines:
                    P.append(f"{tag}: no TII-1 line for ca_tbl_full (the mechanism did not run)")
                else:
                    lam, cons, sk = lines[CB]
                    skipinfo[(g, mode, s)] = (cons, sk)
                    if sk <= 0:
                        P.append(f"{tag}: TII-1 reports 0 skipped 868 MHz slots for ca_tbl_full")
                    if abs(lam - LAMBDA) > 1e-9:
                        P.append(f"{tag}: TII-1 lambda {lam}, not 100")
                if FT in lines:
                    P.append(f"{tag}: a TII-1 line for fixed_threshold: the flat arm ran the benefit rule")
                if LOST_RE.search(lg):
                    P.append(f"{tag}: a LOST-1 line (the detector ran; it is registered off on every cell)")
                zl = {m3.group(1): (int(m3.group(2)), int(m3.group(3))) for m3 in ZG_RE.finditer(lg)}
                if mode == "on":
                    for arm in ARMS:
                        if arm not in zl:
                            P.append(f"{tag}: no ZG-1 line for {arm} on a flag-ON cell")
                    lost[(g, mode, s)] = zl
                elif zl:
                    P.append(f"{tag}: a ZG-1 line on a flag-OFF cell (the flag leaked)")
                dd = {m4.group(1): (int(m4.group(2)), int(m4.group(3))) for m4 in DD79_RE.finditer(lg)}
                for arm in ARMS:
                    if arm not in dd:
                        P.append(f"{tag}: no DD79 acquireMirrorTest line for {arm}")
                dd79[(g, mode, s)] = dd
                if not os.path.exists(os.path.join(d, "arm_summary.csv")):
                    P.append(f"{tag}: arm_summary.csv missing")
    if len(sources) > 1:
        P.append(f"more than one source commit: {sorted(sources)}")
    if seeds and all(((g, "on", s) in lost) for g in PRIM for s in seeds):
        tot = sum(lost[("A_cur", "on", s)].get(CB, (0, 0))[0] for s in seeds)
        if tot <= 0:
            P.append("A_cur ON: ZG-1 escalations total 0 for ca_tbl_full (the mechanism never fired)")
    return P, sources, skipinfo, lost, dd79


def main():
    a = sys.argv[1:]
    selftest = bool(a) and a[0] == "--selftest"
    if selftest:
        a = a[1:]
    if len(a) != 1:
        print(__doc__)
        return 2
    out = a[0]
    seeds = SEEDS
    if selftest:
        seeds = sorted({int(x[1:]) for x in os.listdir(os.path.join(out, "A_cur_on")) if re.fullmatch(r"s\d+", x)}) \
            if os.path.isdir(os.path.join(out, "A_cur_on")) else []
    problems, sources, skipinfo, lost, dd79 = validity(out, seeds, selftest)
    D = {}
    for g in PRIM:
        for mode in MODES:
            for arm in ARMS:
                D[(g, mode, arm)] = {}
                for s in seeds:
                    d = cdir(out, g, mode, s)
                    if read(os.path.join(d, "rc")).strip() != "0":
                        continue
                    ll = lost.get((g, mode, s), {})
                    try:
                        r = row(d, arm, s, ll)
                    except Exception as e:
                        r = None
                        problems.append(f"{g}_{mode}/s{s}: {arm}: unreadable ({type(e).__name__}: {e})")
                    if r is None:
                        problems.append(f"{g}_{mode}/s{s}: {arm}: no arm_summary row or no trace")
                    else:
                        D[(g, mode, arm)][s] = r
                if len(D[(g, mode, arm)]) != len(seeds):
                    problems.append(f"{g}_{mode} {arm}: {len(D[(g, mode, arm)])} seeds usable, not {len(seeds)}")
    md = []
    if selftest:
        md += ["**SELFTEST on toy data: not a campaign result.**", ""]
    md += ["# ZEROGAIN-CATBL: --benefitZeroGainCheapest (ZG-1) on top of DD 79, CA-TBL against the flat threshold", "", f"Directory: {out}",
           f"Seeds: {seeds[0] if seeds else 'none'}-{seeds[-1] if seeds else 'none'} ({len(seeds)}); configurations A_cur, B_cur; --acquireMirrorTest=true and --lostModeInflate=false everywhere; --benefitZeroGainCheapest on (PRIMARY, dirs *_on) and off (replicates MIRROR-CATBL, dirs *_off).",
           f"Source commit(s): {', '.join(sorted(sources)) or 'none'}.  Registered binary sha256 {REG_SHA}.",
           f"Bootstrap: B = {cs.NBOOT}, numpy default_rng({SEED0}) re-seeded per interval; paired by seed; 95 % percentile interval.", ""]

    def col(g, mode, arm, k):
        return {s: r[k] for s, r in D[(g, mode, arm)].items()}

    def mean(g, mode, arm, k):
        v = [x for x in col(g, mode, arm, k).values() if not math.isnan(x)]
        return float(np.mean(v)) if v else float("nan")

    def pair(x, y, k):
        """x, y = (cfg, mode, arm); paired CI of x - y over seeds where both are defined, and n."""
        cx, cy = col(*x, k), col(*y, k)
        v = [cx[s] - cy[s] for s in sorted(set(cx) & set(cy)) if not (math.isnan(cx[s]) or math.isnan(cy[s]))]
        return (ci(v) if v else (float("nan"),) * 3), len(v)

    md += ["## Validity", "", f"Problems: {len(problems)}" + ("" if problems else " (none)")] + [f"- {p}" for p in problems[:60]]
    if len(problems) > 60:
        md.append(f"- ... and {len(problems) - 60} more")
    md.append("")
    md += ["## Arm means", "",
           "| cfg | ZG flag | arm | A(25 m) five | tag-0 frac errM>100 | E five-worker J | subjects 2-5 active-868 occupancy | 868<->2.4 switches per subject | CEP95 tag 0 (m) | ZG escalations per run (all / tag 0) |",
           "|---|---|---|---|---|---|---|---|---|---|"]
    for g in PRIM:
        for mode in MODES:
            for arm in ARMS:
                fa = f"{mean(g, mode, arm, 'esc'):.1f} / {mean(g, mode, arm, 'esc0'):.1f}" if mode == "on" else "-"
                md.append(f"| {g} | {mode} | {arm} | {mean(g, mode, arm, 'a5'):.3f} | {mean(g, mode, arm, 'lost0'):.4f} | "
                          f"{mean(g, mode, arm, 'E'):.2f} | {mean(g, mode, arm, 'occ'):.3f} | {mean(g, mode, arm, 'sw'):.1f} | {mean(g, mode, arm, 'cep95'):.1f} | {fa} |")
    md.append("")
    verdicts = {}
    for mode, label in (("on", "PRIMARY (--benefitZeroGainCheapest=true cells, the verdict)"),
                        ("off", "DESCRIPTIVE (--benefitZeroGainCheapest=false cells, a replication of MIRROR-CATBL's primary; NOT part of the verdict)")):
        md += [f"## {label}: ca_tbl_full - fixed_threshold, paired by seed", "",
               f"| cfg | n | dE (J) mean [95 % CI] | energy lower (upper bound < 0) | dA(25 m) five mean [95 % CI] | A margin met (lower bound > {MARGIN}) |",
               "|---|---|---|---|---|---|"]
        e_ok, a_ok = {}, {}
        for g in PRIM:
            (dE, nE), (dA, nA) = pair((g, mode, CB), (g, mode, FT), "E"), pair((g, mode, CB), (g, mode, FT), "a5")
            e_ok[g] = (not math.isnan(dE[2])) and dE[2] < 0
            a_ok[g] = (not math.isnan(dA[1])) and dA[1] > MARGIN
            md.append(f"| {g} | {min(nE, nA)} | {fmt(dE, 2)} | {e_ok[g]} | {fmt(dA)} | {a_ok[g]} |")
        md.append("")
        if problems:
            v, detail = "INVALID", "the campaign is reported INVALID, not a verdict or a prediction claim; every table is descriptive only"
        elif all(e_ok[g] and a_ok[g] for g in PRIM):
            v, detail = "CA-TBL BEATS the flat threshold", "energy upper bound below 0 and A(25 m) lower bound above -0.010 in every primary configuration"
        elif all(e_ok[g] for g in PRIM):
            v, detail = "TRADES", "energy is lower everywhere but A(25 m) fails the margin in: " + ", ".join(g for g in PRIM if not a_ok[g])
        else:
            v, detail = "DOES NOT BEAT", "energy is not lower with a CI upper bound below 0 in: " + ", ".join(g for g in PRIM if not e_ok[g])
        verdicts[mode] = v
        tag = "VERDICT" if mode == "on" else "DESCRIPTIVE (not the verdict) rule outcome"
        md += [f"**{tag}: {v}** ({detail}).", ""]
    # ---- PREDICTIONS
    sup = lambda b: "INVALID" if problems else ("SUPPORTED" if b else "FALSIFIED")  # noqa: E731
    on_off = lambda g, arm, k: pair((g, "on", arm), (g, "off", arm), k)[0]  # noqa: E731
    z1, z2 = on_off("A_cur", CB, "occ"), on_off("A_cur", CB, "E")
    z3e, z3a = on_off("B_cur", CB, "E"), on_off("B_cur", CB, "a5")
    z1ok = (not math.isnan(z1[2])) and z1[2] < 0
    z2ok = (not math.isnan(z2[2])) and z2[2] < 0
    z3ok = (not math.isnan(z3e[0])) and abs(z3e[0]) < Z3_DE_MAX and z3a[1] >= -Z3_A_BAND and z3a[2] <= Z3_A_BAND
    nflat, badflat = flat_identical(out, seeds)
    z4ok = nflat > 0 and not badflat
    md += ["## PREDICTIONS (ON minus OFF, paired by seed)", "",
           "| id | quantity | value | result |", "|---|---|---|---|",
           f"| Z1 | A_cur ca_tbl_full subjects 2-5 mean active-868 occupancy, ON-OFF (CI upper bound < 0) | {fmt(z1, 3)} | {sup(z1ok)} |",
           f"| Z2 | A_cur ca_tbl_full five-worker E (J), ON-OFF (CI upper bound < 0) | {fmt(z2, 2)} | {sup(z2ok)} |",
           f"| Z3 | B_cur ca_tbl_full: |mean dE| < {Z3_DE_MAX} J and dA(25 m) CI within +-{Z3_A_BAND} | dE {fmt(z3e, 2)}; dA {fmt(z3a, 3)} | {sup(z3ok)} |",
           f"| Z4 | fixed_threshold and static_2p4 byte-identical OFF vs ON (per-arm files cmp'd, summary rows compared) | {nflat} comparisons, {len(badflat)} differing | {sup(z4ok)} |"]
    if badflat:
        md += ["", "Differing: " + ", ".join(badflat[:10])]
    dE_a = pair(("A_cur", "on", CB), ("A_cur", "on", FT), "E")[0]
    dA_a = pair(("A_cur", "on", CB), ("A_cur", "on", FT), "a5")[0]
    md += ["", "Stated expectation (written before any run): the energy rule is likely to be met in A_cur (ON dE below 0) and BEATS is unlikely, "
           "because the A(25 m) margin needs a lower CI bound above -0.010 and MIRROR-CATBL's A_cur dA CI was [-0.049, 0.020]; the expected verdict is TRADES. "
           f"Observed A_cur ON dE = {fmt(dE_a, 2)}, dA = {fmt(dA_a, 3)}; verdict {verdicts.get('on')}. Expectation "
           + ("HELD" if (not problems and verdicts.get("on") == "TRADES" and dE_a[2] < 0) else ("NOT HELD" if not problems else "INVALID"))
           + " (held iff the verdict is TRADES with the A_cur energy upper bound below 0).", ""]
    md += ["## Descriptive: ON minus OFF, every arm", "",
           "| cfg | arm | dE (J) | dA(25 m) five | d tag-0 frac errM>100 | d active-868 occupancy (subjects 2-5) | d switches per subject |", "|---|---|---|---|---|---|---|"]
    for g in PRIM:
        for arm in ARMS:
            md.append(f"| {g} | {arm} | {fmt(on_off(g, arm, 'E'), 2)} | {fmt(on_off(g, arm, 'a5'))} | {fmt(on_off(g, arm, 'lost0'), 4)} | "
                      f"{fmt(on_off(g, arm, 'occ'), 3)} | {fmt(on_off(g, arm, 'sw'), 1)} |")
    md += ["", "### DD 79 reflections applied / windows tested, ca_tbl_full tag 0 (summed over seeds)", "",
           "| cell group | windows tested | reflections applied |", "|---|---|---|"]
    for g in PRIM:
        for mode in MODES:
            w = sum(dd79.get((g, mode, s), {}).get(CB, (0, 0))[0] for s in seeds)
            f = sum(dd79.get((g, mode, s), {}).get(CB, (0, 0))[1] for s in seeds)
            md.append(f"| {g}_{mode} | {w} | {f} |")
    md += ["", "### 868 MHz skips by ca_tbl_full (TII-1: considered / skipped, all measured nodes), per cell group", "",
           "| cell group | cells with the line | total considered | total skipped | share |", "|---|---|---|---|---|"]
    for g in PRIM:
        for mode in MODES:
            v = [skipinfo[(g, mode, s)] for s in seeds if (g, mode, s) in skipinfo]
            c, k = sum(x[0] for x in v), sum(x[1] for x in v)
            md.append(f"| {g}_{mode} | {len(v)}/{len(seeds)} | {c} | {k} | {(k / c if c else float('nan')):.3f} |")
    print("\n".join(md))
    return 0


if __name__ == "__main__":
    sys.exit(main())
