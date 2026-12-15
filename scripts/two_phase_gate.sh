#!/usr/bin/env bash
# G199: the two-phase switching mechanisms and their companions (docs/DESIGN_DECISIONS.md sections 83-91). One gate for the whole
# branch work/2026-12-13-two-phase: TP-1 --twoPhaseFlatUntilLock, TP-2 --twoPhaseLockLevelM2 / --twoPhaseReentryM2 / --twoPhaseExitDwell,
# RS-2 --caFilterReseed, DV-1 --subjDeadPollVeto*, and the log-only --shadowFloorVeto / --shadowFinderContact.
#
# usage: bash scripts/two_phase_gate.sh [<binary> [<workdir> [<reference binary> [<zerogain test binary>]]]]
#   binary     default build/scratch/ns3.47-ca_tbl_causal_sim-optimized
#   workdir    default a fresh temp dir (kept off results/); created if absent
#   reference  default $TWO_PHASE_REF. A binary built WITHOUT any of the flags above that this tree adds (the REG-B binary,
#              pilot_J/bin, knows --twoPhaseFlatUntilLock only and is fine: it is run with no flags at all). Without one the
#              byte-identity checks N0r/N1r are reported NOT RUN and do not count as a pass; the internal checks still run.
#   test       default build/scratch/ns3.47-ca_tbl_zerogain_test-optimized (the fixture suite for the policy rules; in no
#              other gate before G199)
# Exit 0 PASS, 1 FAIL, 2 ERROR (a run that must succeed did not, or produced nothing: never a vacuous pass).
#
# Checks. Runs 1-6 are the preset at seed 7, 300 s, arms ca_tbl_full + fixed_threshold, trace off:
#   U1   the fixture suite exits 0 and prints "N passed, 0 failed" with N > 0
#   N0r  reference (no flags) == new (no flags), byte for byte                       [needs a reference]
#   N1r  reference (no flags) == new with every flag of this branch (all twenty, DD 82-91) set EXPLICITLY to its off value  [needs a reference]
#   N2   TP-2 knobs without --twoPhaseFlatUntilLock change nothing (new default == new + TP-2 knobs)
#   N3   DV-1 sub-knobs without --subjDeadPollVeto change nothing
#   N4   the two shadow flags on: every file except shadow*.csv is byte-identical to the default run, and shadow files exist
# Runs 7-9 are the A_cur registered command (REG-C scripts/reg_c/runone.py: CC, V, W8, W14), 300 s, seed 7, jitter key 1, trace on:
#   T1   W14 == FT: every csv/json file of the W14 run equals the FT run's with the arm column dropped (file count printed)
#   T2   W8 (no dwell) does NOT equal FT in at least one trace file: T1 can tell the two apart, so it is not vacuous
#   V    not checked: the flags do not validate their values (a negative --twoPhaseExitDwell wraps as uint32, 0 is accepted).
#        That is recorded in docs/TECH_DEBT.md; the engine is not changed here. The gate prints a NOTE, not a PASS.
# Every run that must succeed is also checked to have exited 0 and to have written arm_summary.csv.
# Negative fixtures for every check: scripts/two_phase_gate_selftest.sh (RULES rule 6).
set -u
cd "$(dirname "$0")/.." || exit 2
BIN=${1:-build/scratch/ns3.47-ca_tbl_causal_sim-optimized}
REF=${3:-${TWO_PHASE_REF:-}}
TST=${4:-build/scratch/ns3.47-ca_tbl_zerogain_test-optimized}
case $BIN in /*) ;; *) BIN=$(pwd)/$BIN ;; esac
case $TST in /*) ;; *) TST=$(pwd)/$TST ;; esac
if [ $# -ge 2 ]; then
    W=$2; mkdir -p "$W" || exit 2
else
    W=$(mktemp -d "${TMPDIR:-/tmp}/g199.XXXXXX") || exit 2
fi
case $W in /*) ;; *) W=$(pwd)/$W ;; esac
[ -x "$BIN" ] || { echo "  G199 ERROR: binary not executable: $BIN"; exit 2; }
[ -x "$TST" ] || { echo "  G199 ERROR: fixture suite not executable: $TST"; exit 2; }
if [ -n "$REF" ]; then
    case $REF in /*) ;; *) REF=$(pwd)/$REF ;; esac
    [ -x "$REF" ] || { echo "  G199 ERROR: reference binary not executable: $REF"; exit 2; }
fi

PRE="--specProfile=true --seed=7 --duration=300 --trace=false --arms=ca_tbl_full,fixed_threshold"
OFF="--benefitArm=fixed_threshold --benefitZeroGainCheapest=false --benefitSkipKeepLift=false --benefitReachSigma=false --benefitReachSigmaEscOnly=false --worldJitterM=0 --worldJitterKey=0 --lostModeInflate=false --nisLog=false --floorLog=false --twoPhaseFlatUntilLock=false --twoPhaseLockLevelM2=0 --twoPhaseReentryM2=0 --twoPhaseExitDwell=1 --caFilterReseed=false --subjDeadPollVeto=0 --subjDeadPollVetoAfterFix=false --subjDeadPollVetoProbeEvery=4 --shadowFloorVeto=false --shadowFinderContact=false"
TP2="--twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10"
DV="--subjDeadPollVetoAfterFix=true --subjDeadPollVetoProbeEvery=2"
SH="--shadowFloorVeto=true --shadowFinderContact=true"
CC="--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=300 --trace=true --reportAirtime=true --acquireMirrorTest=true"
V="--benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true --lostModeInflate=false --benefitZeroGainCheapest=true"
W7F="--benefitSkipKeepLift=true --benefitReachSigma=true --benefitReachSigmaEscOnly=true"
W8F="$W7F --twoPhaseFlatUntilLock=true"
W14F="$W8F $TP2"
JIT="--worldJitterM=3 --worldJitterKey=1 --seed=7"

run() { # name binary args...
    local n=$1 b=$2; shift 2
    rm -rf "${W:?}/$n" "$W/$n.log" "$W/$n.rc"; mkdir -p "$W/$n"
    # shellcheck disable=SC2086
    # A reference binary copied out of its build tree (pilot_J/bin) carries its libraries in a sibling lib/.
    if [ "$b" = "${REF:-}" ] && [ -d "$(dirname "$b")/lib" ]; then
        LD_LIBRARY_PATH="$(dirname "$b")/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$b" "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    else
        "$b" "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    fi
    echo $? > "$W/$n.rc"
}
# shellcheck disable=SC2086
{
run v0 "$BIN" $PRE &
run v1 "$BIN" $PRE $OFF &
run v2 "$BIN" $PRE $TP2 &
run v3 "$BIN" $PRE $DV &
run v4 "$BIN" $PRE $SH &
run tft "$BIN" $CC --arms=fixed_threshold $V $JIT &
run tw14 "$BIN" $CC --arms=ca_tbl_full $V $W14F $JIT &
run tw8 "$BIN" $CC --arms=ca_tbl_full $V $W8F $JIT &
if [ -n "$REF" ]; then run r0 "$REF" $PRE & fi
wait
}
"$TST" > "$W/unit.log" 2>&1; echo $? > "$W/unit.rc"

RC=0
bad() { echo "  G199 FAIL: $*"; RC=1; }
err() { echo "  G199 ERROR: $*"; exit 2; }
ok()  { echo "  G199 PASS: $*"; }

[ "$(cat "$W/unit.rc")" = 0 ] || { bad "U1 the fixture suite exited $(cat "$W/unit.rc") (see $W/unit.log)"; }
NP=$(sed -n 's/^ *\([0-9][0-9]*\) passed, 0 failed.*/\1/p' "$W/unit.log" | tail -1)
if [ "$(cat "$W/unit.rc")" = 0 ]; then
    if [ -n "$NP" ] && [ "$NP" -gt 0 ]; then ok "U1 fixture suite: $NP passed, 0 failed"
    else bad "U1 the fixture suite exited 0 but did not print 'N passed, 0 failed' with N > 0 (a suite that ran nothing is not a pass)"; fi
fi

for n in v0 v1 v2 v3 v4 tft tw14 tw8 ${REF:+r0}; do
    [ "$(cat "$W/$n.rc" 2> /dev/null)" = 0 ] || err "run $n did not exit 0 (see $W/$n.log)"
    [ -s "$W/$n/arm_summary.csv" ] || err "run $n wrote no arm_summary.csv"
done

# identical A B <label> [exclude-regex]: same file set (after the exclusion), every byte equal, run_id.txt excluded.
identical() {
    local a=$1 b=$2 label=$3 ex=${4:-^$} fa fb n=0 d=0
    fa=$(cd "$W/$a" && find . -type f ! -name run_id.txt | grep -Ev "$ex" | LC_ALL=C sort)
    fb=$(cd "$W/$b" && find . -type f ! -name run_id.txt | grep -Ev "$ex" | LC_ALL=C sort)
    [ -n "$fa" ] || err "$label: no files to compare in $a"
    if [ "$fa" != "$fb" ]; then
        bad "$label: the two runs wrote different file sets ($(echo "$fa" | wc -l) vs $(echo "$fb" | wc -l) files)"; return
    fi
    while IFS= read -r f; do
        n=$((n + 1))
        cmp -s "$W/$a/$f" "$W/$b/$f" || { d=$((d + 1)); echo "    differs: $f"; }
    done <<< "$fa"
    if [ "$d" -eq 0 ]; then ok "$label: $n files byte-identical (run_id.txt excluded)"
    else bad "$label: $d of $n files differ"; fi
}

if [ -n "$REF" ]; then
    identical r0 v0 "N0r reference vs new, no flags"
    identical r0 v1 "N1r reference vs new, every flag of this branch explicitly off"
else
    echo "  G199 NOT RUN: N0r/N1r byte-identity against a reference binary (give one as arg 3 or TWO_PHASE_REF)"
fi
identical v0 v2 "N2 TP-2 knobs without --twoPhaseFlatUntilLock"
identical v0 v3 "N3 DV-1 sub-knobs without --subjDeadPollVeto"
identical v0 v4 "N4 shadow flags on (shadow*.csv excluded)" '/shadow(veto|finder)_'
NS=$(cd "$W/v4" && find . -type f -name 'shadow*_*.csv' -size +0c | wc -l)
if [ "$NS" -ge 4 ]; then ok "N4 shadow flags wrote $NS non-empty shadow*.csv files"
else bad "N4 shadow flags wrote $NS non-empty shadow files (need >= 4: floor veto and finder contact, two arms); the identity above is vacuous"; fi

# T1/T2: A_cur, W14 against FT. Arm name in file names and the arm column are the only things allowed to differ.
strip() { awk -F, 'NR==1{for(i=1;i<=NF;i++) if($i=="arm") c=i} {o="";for(i=1;i<=NF;i++) if(i!=c) o=o (o==""?"":",") $i; print o}' "$1"; }
tie() { # dir-with-ca-arm label  -> sets TN (files compared), TD (files differing)
    local d=$1 f b g
    TN=0; TD=0
    for f in "$W"/tft/*.csv "$W"/tft/*.json; do
        [ -e "$f" ] || continue
        b=$(basename "$f"); g=$W/$d/${b//fixed_threshold/ca_tbl_full}
        TN=$((TN + 1))
        if [ ! -e "$g" ]; then TD=$((TD + 1)); [ "$d" = tw14 ] && echo "    missing: $(basename "$g")"; continue; fi
        cmp -s <(strip "$f") <(strip "$g") || { TD=$((TD + 1)); [ "$d" = tw14 ] && echo "    differs: $b"; }
    done
}
tie tw14
if [ "$TN" -lt 30 ]; then err "T1 only $TN FT files to compare (expected about 58)"; fi
if [ "$TD" -eq 0 ]; then ok "T1 A_cur W14 == FT at 300 s: $TN csv/json files identical with the arm column dropped"
else bad "T1 A_cur W14 differs from FT in $TD of $TN files"; fi
tie tw8
if [ "$TD" -gt 0 ]; then ok "T2 control: W8 (no dwell) differs from FT in $TD of $TN files, so T1 can tell the two apart"
else bad "T2 W8 equals FT at 300 s: T1 would pass for any flags, it is vacuous at this duration"; fi
echo "  G199 NOTE: value validation is not checked (the flags accept a negative or zero --twoPhaseExitDwell; docs/TECH_DEBT.md)"

[ "$RC" -eq 0 ] && echo "  G199 PASS" || echo "  G199 FAIL"
exit "$RC"
