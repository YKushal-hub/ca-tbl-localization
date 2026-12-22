#!/usr/bin/env bash
# G201: the no-868 ablation arm (ca_tbl_no868, DD 93; report/PREREG_TIER_ABLATION.md). Selected by arm name only; with it unselected
# the binary must behave exactly as before.
#
# usage: bash scripts/no868_gate.sh [<binary> [<workdir> [<reference binary>]]]
#   reference  default $T1_REF. A binary built WITHOUT the arm (the UWB-off campaign binary or origin/main are both fine). Without one
#              N0r and N1r are reported NOT RUN and do not count as a pass.
# Exit 0 PASS, 1 FAIL, 2 ERROR (a run that must succeed did not, or wrote nothing: never a vacuous pass).
#
# The runs are the endgame (B_cur) at seed 3301, 1800 s, trace on, REG-C's common flags, as G200.
#   N0r  reference vs new, --arms=ca_tbl_full,fixed_threshold, byte for byte                              [needs a reference]
#   N1r  reference vs new, --arms=ca_tbl_full,ca_tbl_two_tier (the existing ablation is untouched)        [needs a reference]
#   N2   --arms=all does not contain ca_tbl_no868 (by name only): the arm list of 'all' is unchanged
#   P    positive control: ca_tbl_full on the same run spends subject cycles on tier 1 (else C1 passes for any binary)
#   C1   ca_tbl_no868: every subject row has zero tier-1 cycles
#   C2   ca_tbl_no868: the subject still reaches UWB (cycles_uwb summed over subjects > 0), so the arm is not simply dead
#   C3   ca_tbl_no868 differs from ca_tbl_full in arm_summary.csv (the arm does something)
#   C5   ca_tbl_no868 transmits nothing on 868 MHz from any subject, on the emergency flags at seed 3305 for 25 s, where a peer radio left awake
#        in the first cycle relays one frame (the defect of commit 12eea53b6, found by the first tier-ablation campaign; cycles_868 stays 0 there)
#   C4   ca_tbl_no868 has tier-2 cycles on the subject (its base tier is 2.4 GHz)
# Negative fixtures for every check: scripts/no868_gate_selftest.sh (RULES rule 6).
set -u
cd "$(dirname "$0")/.." || exit 2
BIN=${1:-build/scratch/ns3.47-ca_tbl_causal_sim-optimized}
REF=${3:-${T1_REF:-}}
case $BIN in /*) ;; *) BIN=$(pwd)/$BIN ;; esac
if [ $# -ge 2 ]; then W=$2; mkdir -p "$W" || exit 2; else W=$(mktemp -d "${TMPDIR:-/tmp}/g201.XXXXXX") || exit 2; fi
case $W in /*) ;; *) W=$(pwd)/$W ;; esac
[ -x "$BIN" ] || { echo "  G201 ERROR: binary not executable: $BIN"; exit 2; }
if [ -n "$REF" ]; then
    case $REF in /*) ;; *) REF=$(pwd)/$REF ;; esac
    [ -x "$REF" ] || { echo "  G201 ERROR: reference binary not executable: $REF"; exit 2; }
fi

CC="--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true --acquireMirrorTest=true"
EG="--boxHalf=750 --finderMode=1 --worldJitterM=3 --worldJitterKey=1 --seed=3301"
# The tier-ablation runner's ROAD3 emergency cell, first 25 s.
EM="--specProfile=true --trace=true --gatewayEdgeServer=false --edgeUplinkRanges=false --subjectEdgeUplink=false --rangeHeightCorrect=true"
EM="$EM --finderSweepFromDispatch=true --finderDigestOnArmTier=true --finderLkpFirst=true --finderStaleSearch=true --reacquireSigmaM=500"
EM="$EM --trailDeviateAtS=1800 --trailStopAfterS=600 --searchLaunchOnLoss=0 --searchLaunchAtS=3000 --incidentRandom=true --acquireSideOfRoad=true"
EM="$EM --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --ekf5WindowThetaWalk=true --sharedDuty868Finders=true"
EM="$EM --finderDigestBothLora=true --duration=25 --seed=3305"

run() { # name binary args...
    local n=$1 b=$2; shift 2
    rm -rf "${W:?}/$n" "$W/$n.log" "$W/$n.rc"; mkdir -p "$W/$n"
    if [ "$b" = "${REF:-}" ] && [ -d "$(dirname "$b")/lib" ]; then
        LD_LIBRARY_PATH="$(dirname "$b")/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$b" "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    else
        "$b" "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    fi
    echo $? > "$W/$n.rc"
}
# shellcheck disable=SC2086
{
run a0 "$BIN" $CC $EG --arms=ca_tbl_full,fixed_threshold &
run a1 "$BIN" $CC $EG --arms=ca_tbl_full,ca_tbl_two_tier &
run a2 "$BIN" $CC $EG --arms=ca_tbl_full,ca_tbl_no868 &
run a3 "$BIN" $CC $EG --arms=all --duration=60 &
run a4 "$BIN" $EM --arms=ca_tbl_no868 &
if [ -n "$REF" ]; then
    run r0 "$REF" $CC $EG --arms=ca_tbl_full,fixed_threshold &
    run r1 "$REF" $CC $EG --arms=ca_tbl_full,ca_tbl_two_tier &
fi
wait
}

RC=0
bad() { echo "  G201 FAIL: $*"; RC=1; }
err() { echo "  G201 ERROR: $*"; exit 2; }
ok()  { echo "  G201 PASS: $*"; }

for n in a0 a1 a2 a3 a4 ${REF:+r0 r1}; do
    [ "$(cat "$W/$n.rc" 2> /dev/null)" = 0 ] || err "run $n did not exit 0 (see $W/$n.log)"
    [ -s "$W/$n/arm_summary.csv" ] || err "run $n wrote no arm_summary.csv"
done

identical() {
    local a=$1 b=$2 label=$3 fa fb n=0 d=0
    fa=$(cd "$W/$a" && find . -type f ! -name run_id.txt | LC_ALL=C sort)
    fb=$(cd "$W/$b" && find . -type f ! -name run_id.txt | LC_ALL=C sort)
    [ -n "$fa" ] || err "$label: no files to compare in $a"
    if [ "$fa" != "$fb" ]; then bad "$label: the two runs wrote different file sets"; return; fi
    while IFS= read -r f; do
        n=$((n + 1))
        cmp -s "$W/$a/$f" "$W/$b/$f" || { d=$((d + 1)); echo "    differs: $f"; }
    done <<< "$fa"
    if [ "$d" -eq 0 ]; then ok "$label: $n files byte-identical (run_id.txt excluded)"
    else bad "$label: $d of $n files differ"; fi
}
if [ -n "$REF" ]; then
    identical r0 a0 "N0r reference vs new, ca_tbl_full + fixed_threshold"
    identical r1 a1 "N1r reference vs new, ca_tbl_full + ca_tbl_two_tier"
else
    echo "  G201 NOT RUN: N0r and N1r byte-identity against a reference binary (give one as arg 3 or T1_REF)"
fi
if grep -q "ca_tbl_no868" "$W/a3/arm_summary.csv"; then bad "N2 --arms=all contains ca_tbl_no868 (it must be by name only)"
else ok "N2 --arms=all does not contain ca_tbl_no868"; fi

# sums <dir> <arm> <column> -> sum of the column over that arm's rows of subject_summary.csv
sums() {
    python3 - "$1" "$2" "$3" << 'PY'
import csv, sys
d, arm, c = sys.argv[1:4]
rows = [r for r in csv.DictReader(open(d + '/subject_summary.csv')) if r['arm'] == arm]
if not rows: sys.exit(3)
v = sum(float(r[c]) for r in rows)
print(int(v) if v == int(v) else v)
PY
}
[ -s "$W/a2/subject_summary.csv" ] || err "no subject_summary.csv (is --trace on?)"
P=$(sums "$W/a2" ca_tbl_full cycles_868) || err "no ca_tbl_full rows in the no-868 run"
N8=$(sums "$W/a2" ca_tbl_no868 cycles_868) || err "no ca_tbl_no868 rows"
NU=$(sums "$W/a2" ca_tbl_no868 cycles_uwb) || err "no ca_tbl_no868 rows"
N2=$(sums "$W/a2" ca_tbl_no868 cycles_2p4) || err "no ca_tbl_no868 rows"
if [ "$P" -gt 0 ]; then ok "P positive control: ca_tbl_full has $P subject tier-1 cycles"
else bad "P ca_tbl_full has no tier-1 cycles, so C1 would pass for any binary (vacuous)"; fi
if [ "$N8" -eq 0 ]; then ok "C1 ca_tbl_no868: zero subject tier-1 cycles"
else bad "C1 ca_tbl_no868 spent $N8 subject cycles on tier 1"; fi
if [ "$NU" -gt 0 ]; then ok "C2 ca_tbl_no868 reaches UWB ($NU subject cycles)"
else bad "C2 ca_tbl_no868 never reached UWB on this run, so the arm may be dead"; fi
if ! python3 - "$W/a2/arm_summary.csv" << 'PY'
import csv, sys
rows = {r['arm']: r for r in csv.DictReader(open(sys.argv[1]))}
a, b = rows['ca_tbl_full'], rows['ca_tbl_no868']
sys.exit(0 if any(a[k] != b[k] for k in a if k != 'arm') else 1)
PY
then bad "C3 ca_tbl_no868 equals ca_tbl_full in arm_summary.csv"; else ok "C3 ca_tbl_no868 differs from ca_tbl_full in arm_summary.csv"; fi
if [ "$N2" -gt 0 ]; then ok "C4 ca_tbl_no868 has $N2 subject tier-2 cycles (base tier 2.4 GHz)"
else bad "C4 ca_tbl_no868 has no tier-2 cycles"; fi
T8=$(sums "$W/a4" ca_tbl_no868 tx_868) || err "no ca_tbl_no868 rows in the emergency run"
if [ "$T8" = 0 ]; then ok "C5 ca_tbl_no868: no subject transmit energy on 868 MHz (emergency flags, seed 3305)"
else bad "C5 ca_tbl_no868: subjects spent $T8 J transmitting on 868 MHz"; fi

[ "$RC" -eq 0 ] && echo "  G201 PASS" || echo "  G201 FAIL"
exit "$RC"
