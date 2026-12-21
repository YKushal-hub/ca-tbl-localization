#!/usr/bin/env bash
# G200: --maxActiveTier (MT-1, the UWB-off ablation; report/PREREG_UWB_OFF.md). 3 (default) is the three-tier ladder and must change
# nothing; 2 caps every field node's ladder at 2.4 GHz.
#
# usage: bash scripts/max_active_tier_gate.sh [<binary> [<workdir> [<reference binary>]]]
#   binary     default build/scratch/ns3.47-ca_tbl_causal_sim-optimized
#   workdir    default a fresh temp dir (kept off results/); created if absent
#   reference  default $MT_REF. A binary built WITHOUT this flag (origin/main 29b914eaa is one). Without one the byte-identity check
#              N0r is reported NOT RUN and does not count as a pass; the internal checks still run.
# Exit 0 PASS, 1 FAIL, 2 ERROR (a run that must succeed did not, or wrote nothing: never a vacuous pass).
#
# The runs are the endgame (B_cur: --boxHalf=750 --finderMode=1) at seed 3301, jitter key 1, 1800 s, trace on, arms ca_tbl_full +
# fixed_threshold, with REG-C's common flags. The endgame is used because the lost node reaches UWB there (about 8 cycles in 30 min), so
# the positive control P is not vacuous.
#   N0r  reference (no flag) == new (no flag), byte for byte                              [needs a reference]
#   N1   new (no flag) == new with --maxActiveTier=3 set explicitly
#   N2   arms that never escalate (static_868, static_2p4): --maxActiveTier=2 == default
#   P    positive control: with the default, some subject spends cycles on UWB (otherwise C1 would pass for any binary)
#   C1   with --maxActiveTier=2 every subject has zero UWB cycles and zero UWB transmissions, and so does every arm_summary row
#   C2   with --maxActiveTier=2 the cap refused at least one step (the MT-1 line), so C1 is not a run that never wanted UWB
#   C3   --maxActiveTier=2 changes arm_summary.csv against the default (the flag does something)
#   F1   --maxActiveTier=2 with --arms=static_uwb exits non-zero and says FATAL
#   F2   --maxActiveTier=4 exits non-zero and says FATAL
# Negative fixtures for every check: scripts/max_active_tier_gate_selftest.sh (RULES rule 6).
set -u
cd "$(dirname "$0")/.." || exit 2
BIN=${1:-build/scratch/ns3.47-ca_tbl_causal_sim-optimized}
REF=${3:-${MT_REF:-}}
case $BIN in /*) ;; *) BIN=$(pwd)/$BIN ;; esac
if [ $# -ge 2 ]; then
    W=$2; mkdir -p "$W" || exit 2
else
    W=$(mktemp -d "${TMPDIR:-/tmp}/g200.XXXXXX") || exit 2
fi
case $W in /*) ;; *) W=$(pwd)/$W ;; esac
[ -x "$BIN" ] || { echo "  G200 ERROR: binary not executable: $BIN"; exit 2; }
if [ -n "$REF" ]; then
    case $REF in /*) ;; *) REF=$(pwd)/$REF ;; esac
    [ -x "$REF" ] || { echo "  G200 ERROR: reference binary not executable: $REF"; exit 2; }
fi

CC="--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true --acquireMirrorTest=true"
EG="--boxHalf=750 --finderMode=1 --worldJitterM=3 --worldJitterKey=1 --seed=3301"
ARMS="--arms=ca_tbl_full,fixed_threshold"
STAT="--arms=static_868,static_2p4"

run() { # name binary args...
    local n=$1 b=$2; shift 2
    rm -rf "${W:?}/$n" "$W/$n.log" "$W/$n.rc"; mkdir -p "$W/$n"
    # shellcheck disable=SC2086
    if [ "$b" = "${REF:-}" ] && [ -d "$(dirname "$b")/lib" ]; then
        LD_LIBRARY_PATH="$(dirname "$b")/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" "$b" "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    else
        "$b" "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    fi
    echo $? > "$W/$n.rc"
}
# shellcheck disable=SC2086
{
run m0 "$BIN" $CC $EG $ARMS &
run m1 "$BIN" $CC $EG $ARMS --maxActiveTier=3 &
run m2 "$BIN" $CC $EG $ARMS --maxActiveTier=2 &
run s0 "$BIN" $CC $EG $STAT &
run s2 "$BIN" $CC $EG $STAT --maxActiveTier=2 &
wait
run f1 "$BIN" $CC $EG --arms=static_uwb --maxActiveTier=2 --duration=60 &
run f2 "$BIN" $CC $EG $ARMS --maxActiveTier=4 --duration=60 &
if [ -n "$REF" ]; then run r0 "$REF" $CC $EG $ARMS & fi
wait
}

RC=0
bad() { echo "  G200 FAIL: $*"; RC=1; }
err() { echo "  G200 ERROR: $*"; exit 2; }
ok()  { echo "  G200 PASS: $*"; }

for n in m0 m1 m2 s0 s2 ${REF:+r0}; do
    [ "$(cat "$W/$n.rc" 2> /dev/null)" = 0 ] || err "run $n did not exit 0 (see $W/$n.log)"
    [ -s "$W/$n/arm_summary.csv" ] || err "run $n wrote no arm_summary.csv"
done

identical() {
    local a=$1 b=$2 label=$3 fa fb n=0 d=0
    fa=$(cd "$W/$a" && find . -type f ! -name run_id.txt | LC_ALL=C sort)
    fb=$(cd "$W/$b" && find . -type f ! -name run_id.txt | LC_ALL=C sort)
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
    identical r0 m0 "N0r reference vs new, no flag"
else
    echo "  G200 NOT RUN: N0r byte-identity against a reference binary (give one as arg 3 or MT_REF)"
fi
identical m0 m1 "N1 default vs --maxActiveTier=3"
identical s0 s2 "N2 static arms, --maxActiveTier=2 vs default"

# uwb_sum <dir> -> "<subject UWB cycles> <subject UWB tx> <arm_summary UWB cycles>" (sums over every row of the three files' columns)
uwb_sum() {
    python3 - "$1" << 'PY'
import csv, sys
d = sys.argv[1]
def col(f, c):
    rows = list(csv.DictReader(open(f)))
    return sum(float(r[c]) for r in rows)
print(int(col(d + '/subject_summary.csv', 'cycles_uwb')), col(d + '/subject_summary.csv', 'tx_uwb'), int(col(d + '/arm_summary.csv', 'cycles_uwb')))
PY
}
[ -s "$W/m0/subject_summary.csv" ] && [ -s "$W/m2/subject_summary.csv" ] || err "no subject_summary.csv (is --trace on?)"
read -r P_CYC P_TX P_ARM <<< "$(uwb_sum "$W/m0")" || err "could not read the default run's summaries"
read -r C_CYC C_TX C_ARM <<< "$(uwb_sum "$W/m2")" || err "could not read the capped run's summaries"
if [ "$P_CYC" -gt 0 ]; then ok "P positive control: the default run has $P_CYC subject UWB cycles"
else bad "P the default run has no UWB cycles at all, so C1 would pass for any binary (vacuous)"; fi
if [ "$C_CYC" -eq 0 ] && [ "$C_ARM" -eq 0 ] && awk -v x="$C_TX" 'BEGIN{exit !(x==0)}'; then
    ok "C1 --maxActiveTier=2: zero UWB cycles (subjects and arm rows) and zero UWB transmit energy"
else bad "C1 --maxActiveTier=2 still used UWB: subject cycles $C_CYC, arm-row cycles $C_ARM, UWB tx J $C_TX"; fi
NREF=$(sed -n 's/.*MT-1 maxActiveTier (ca_tbl_full): cap 2, steps into UWB refused \([0-9][0-9]*\).*/\1/p' "$W/m2.log" | tail -1)
if [ -n "$NREF" ] && [ "$NREF" -gt 0 ]; then ok "C2 the cap refused $NREF steps into UWB on ca_tbl_full"
else bad "C2 no refusal recorded for ca_tbl_full (MT-1 line missing or zero): the cap never bit, so C1 proves nothing"; fi
if ! cmp -s "$W/m0/arm_summary.csv" "$W/m2/arm_summary.csv"; then ok "C3 --maxActiveTier=2 changes arm_summary.csv"
else bad "C3 --maxActiveTier=2 left arm_summary.csv unchanged"; fi
for n in f1 f2; do
    [ -e "$W/$n.rc" ] || err "run $n did not run"
done
if [ "$(cat "$W/f1.rc")" != 0 ] && grep -q "FATAL" "$W/f1.log"; then ok "F1 static_uwb with the cap exits $(cat "$W/f1.rc") and says FATAL"
else bad "F1 static_uwb with --maxActiveTier=2 was not refused (rc $(cat "$W/f1.rc"))"; fi
if [ "$(cat "$W/f2.rc")" != 0 ] && grep -q "FATAL" "$W/f2.log"; then ok "F2 --maxActiveTier=4 exits $(cat "$W/f2.rc") and says FATAL"
else bad "F2 --maxActiveTier=4 was not refused (rc $(cat "$W/f2.rc"))"; fi

[ "$RC" -eq 0 ] && echo "  G200 PASS" || echo "  G200 FAIL"
exit "$RC"
