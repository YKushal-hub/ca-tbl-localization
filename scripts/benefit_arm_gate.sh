#!/usr/bin/env bash
# G198: --benefitArm (TII-1 predicted-benefit rule on the ca_tbl arms; docs/DESIGN_DECISIONS.md section 82).
#
# usage: bash scripts/benefit_arm_gate.sh [<binary> [<workdir> [<reference binary>]]]
#   binary     default build/scratch/ns3.47-ca_tbl_causal_sim-optimized
#   workdir    default a fresh temp dir (kept off results/); created if absent
#   reference  default $BENEFIT_ARM_REF. A binary built from the tree WITHOUT --benefitArm (origin/main before the
#              switch). Without one, V0r/V1r (byte-identity against it) are reported NOT RUN and do not count as
#              a pass; the internal checks still run.
# Exit 0 PASS, 1 FAIL, 2 ERROR (a run that must succeed did not, or produced nothing: never a vacuous pass).
#
# Every run is the preset at seed 7, 300 s, arms ca_tbl_full + fixed_threshold, trace off.
#   V0  no benefit flags
#   V1  --benefitLambda=1000 --benefitSkip868=true, default --benefitArm
#   V2  V1 plus --benefitArm=ca_tbl
#   V3  --benefitArm=bogus exits non-zero
# Checks (compared files = every file in the two output dirs except run_id.txt, which carries a binary hash,
# a build time and the command line; the file sets must be equal and the count is printed):
#   V0r  reference V0 == new V0, byte for byte
#   V1r  reference V1 == new V1, byte for byte
#   V1a  in V1 the ca_tbl_full row of arm_summary.csv is V0's (the default arm leaves the ca_tbl arms alone)
#   V1b  in V1 the fixed_threshold row DIFFERS from V0's (the rule is live, so V1r is not vacuous)
#   V2a  in V2 the ca_tbl_full row DIFFERS from V0's (the switch moves ca_tbl)
#   V2b  in V2 the fixed_threshold row EQUALS V0's (and so is a plain flat threshold again)
#   V2c  V2's stdout has a `TII-1 benefitSkip868 (` line with a non-zero skipped count, and V1's the same
#   V3   a bogus value exits non-zero and names the flag
# Negative fixtures for every check: scripts/benefit_arm_gate_selftest.sh (RULES rule 6).
set -u
cd "$(dirname "$0")/.." || exit 2
BIN=${1:-build/scratch/ns3.47-ca_tbl_causal_sim-optimized}
REF=${3:-${BENEFIT_ARM_REF:-}}
case $BIN in /*) ;; *) BIN=$(pwd)/$BIN ;; esac
if [ $# -ge 2 ]; then
    W=$2; mkdir -p "$W" || exit 2
else
    W=$(mktemp -d "${TMPDIR:-/tmp}/g198.XXXXXX") || exit 2
fi
case $W in /*) ;; *) W=$(pwd)/$W ;; esac
[ -x "$BIN" ] || { echo "  G198 ERROR: binary not executable: $BIN"; exit 2; }
if [ -n "$REF" ]; then
    case $REF in /*) ;; *) REF=$(pwd)/$REF ;; esac
    [ -x "$REF" ] || { echo "  G198 ERROR: reference binary not executable: $REF"; exit 2; }
fi

COMMON="--specProfile=true --seed=7 --duration=300 --trace=false --arms=ca_tbl_full,fixed_threshold"
BEN="--benefitLambda=1000 --benefitSkip868=true"
run() { # name binary args...
    local n=$1 b=$2; shift 2
    rm -rf "${W:?}/$n" "$W/$n.log" "$W/$n.rc"; mkdir -p "$W/$n"
    # shellcheck disable=SC2086
    "$b" $COMMON "$@" --outdir="$W/$n" > "$W/$n.log" 2>&1
    echo $? > "$W/$n.rc"
}
# shellcheck disable=SC2086
{
run v0 "$BIN" &
run v1 "$BIN" $BEN &
run v2 "$BIN" $BEN --benefitArm=ca_tbl &
run v3 "$BIN" --benefitArm=bogus &
if [ -n "$REF" ]; then
    run r0 "$REF" &
    run r1 "$REF" $BEN &
fi
wait
}

RC=0
bad() { echo "  G198 FAIL: $*"; RC=1; }
err() { echo "  G198 ERROR: $*"; exit 2; }
ok()  { echo "  G198 PASS: $*"; }

for n in v0 v1 v2 ${REF:+r0 r1}; do
    [ "$(cat "$W/$n.rc" 2> /dev/null)" = 0 ] || err "run $n did not exit 0 (see $W/$n.log)"
    [ -s "$W/$n/arm_summary.csv" ] || err "run $n wrote no arm_summary.csv"
done

row() { awk -F, -v a="$2" '$1==a' "$W/$1/arm_summary.csv"; }
for n in v0 v1 v2; do
    for a in ca_tbl_full fixed_threshold; do
        [ "$(row $n $a | wc -l)" = 1 ] || err "$n: arm_summary.csv has not exactly one $a row"
    done
done

# identical A B <label>: same file set, every byte equal, run_id.txt excluded; the count is the evidence.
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
    identical r0 v0 "V0r reference vs new, no benefit flags"
    identical r1 v1 "V1r reference vs new, --benefitLambda=1000 --benefitSkip868=true"
else
    echo "  G198 NOT RUN: V0r/V1r byte-identity against a reference binary (give one as arg 3 or BENEFIT_ARM_REF)"
fi

[ "$(row v1 ca_tbl_full)" = "$(row v0 ca_tbl_full)" ] \
    && ok "V1a default --benefitArm: ca_tbl_full row unchanged by the benefit flags" \
    || bad "V1a default --benefitArm: the benefit flags moved the ca_tbl_full row"
[ "$(row v1 fixed_threshold)" != "$(row v0 fixed_threshold)" ] \
    && ok "V1b default --benefitArm: fixed_threshold row moves (the rule is live)" \
    || bad "V1b default --benefitArm: fixed_threshold row did not move; V1r proves nothing"
[ "$(row v2 ca_tbl_full)" != "$(row v0 ca_tbl_full)" ] \
    && ok "V2a --benefitArm=ca_tbl: ca_tbl_full row differs from V0" \
    || bad "V2a --benefitArm=ca_tbl: ca_tbl_full row equals V0 (the switch moves nothing)"
[ "$(row v2 fixed_threshold)" = "$(row v0 fixed_threshold)" ] \
    && ok "V2b --benefitArm=ca_tbl: fixed_threshold row equals V0 (flat threshold again)" \
    || bad "V2b --benefitArm=ca_tbl: fixed_threshold row differs from V0"

skipped() { grep 'TII-1 benefitSkip868 (' "$W/$1.log" | sed -n 's/.*skipped \([0-9][0-9]*\).*/\1/p' | sort -n | tail -1; }
S2=$(skipped v2); S1=$(skipped v1)
if grep -q 'TII-1 benefitSkip868 (ca_tbl' "$W/v2.log" && [ "${S2:-0}" -gt 0 ] && [ "${S1:-0}" -gt 0 ]; then
    ok "V2c TII-1 line names a ca_tbl arm with $S2 slots skipped (V1, fixed_threshold: $S1)"
else
    bad "V2c no TII-1 benefitSkip868 line with a non-zero skip count for a ca_tbl arm in V2 (skipped: V2=${S2:-none} V1=${S1:-none})"
fi

if [ "$(cat "$W/v3.rc")" != 0 ] && grep -q 'benefitArm' "$W/v3.log"; then
    ok "V3 --benefitArm=bogus exits $(cat "$W/v3.rc") and names the flag"
else
    bad "V3 --benefitArm=bogus exit $(cat "$W/v3.rc") (must be non-zero) / flag not named"
fi

[ "$RC" -eq 0 ] && echo "  G198 PASS" || echo "  G198 FAIL"
exit "$RC"
