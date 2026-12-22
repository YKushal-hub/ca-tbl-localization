#!/usr/bin/env bash
# G200 negative fixtures (rule 6). Each is a copy of a REAL run set with ONE thing changed.
set -u
cd "$(dirname "$0")/.." || exit 2
GATE="$(pwd)/scripts/shadow_arm_order_gate.py"
T=$(mktemp -d "${TMPDIR:-/tmp}/g200self.XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT
if [ $# -ge 1 ]; then REAL=$1; else REAL="$T/real"; bash scripts/shadow_arm_order_gate.sh "$REAL" > "$T/real.out" 2>&1; fi
[ -d "$REAL/after" ] || { echo "  G200 selftest: no real run set in $REAL"; exit 2; }
pass=0; fail=0
fresh() { rm -rf "$T/f"; mkdir "$T/f"; cp "$REAL"/*.rc "$REAL"/*.log "$T/f/"; for n in solo after; do mkdir "$T/f/$n"; cp "$REAL/$n"/*.csv "$T/f/$n/"; done; }
check() {
    python3 "$GATE" "$T/f" > "$T/out.txt" 2>&1
    local rc=$? reason=1
    if [ "$3" != - ]; then grep -Eq "G200 FAIL +$3 " "$T/out.txt" || reason=0; fi
    if [ "$rc" -eq "$2" ] && [ "$reason" -eq 1 ]; then printf '  G200 ok    %-58s exit=%d\n' "$1" "$rc"; pass=$((pass + 1));
    else printf '  G200 FAIL  %-58s exit=%d expected %d, failing check %s\n' "$1" "$rc" "$2" "$3"; fail=$((fail + 1)); fi
}
# the traceSigma column (found by its header) of the first data row times 1e6: what a leaked shadow state looks like
leak() { awk -F, 'BEGIN{OFS=","} NR==2{for(i=1;i<=NF;i++) if(h[i]=="traceSigma") $i=$i*1e6} NR==1{for(i=1;i<=NF;i++) h[i]=$i} {print}' "$1" > "$1.t" && mv "$1.t" "$1"; }
fresh; check "P0 the real run set passes" 0 -
fresh; echo 134 > "$T/f/after.rc"; check "N1 a run crashed" 1 RUNS
fresh; sed -i '/DD75 sigmaShadow/d' "$T/f/solo.log"; check "N2 the shadow did not run (vacuous)" 1 SHADOW
fresh; sed -i 's/\(DD75 sigmaShadow cycles=[0-9]*\) raised=[0-9]*/\1 raised=0/' "$T/f/after.log"; check "N3 the shadow never raised traceSigma" 1 SHADOW
fresh; leak "$(ls "$T"/f/after/trace_ca_tbl_full_*.csv | head -1)"; check "N4 tag 0's traceSigma leaked from an earlier arm" 1 TRACESIG
fresh; leak "$(ls "$T"/f/after/subjtrace_ca_tbl_full_*.csv | head -1)"; check "N5 a subject's traceSigma leaked" 1 ARMORDER
fresh; rm "$(ls "$T"/f/after/cased_ca_tbl_full_*.csv | head -1)"; check "N6 an output missing after other arms" 1 ARMORDER
fresh; rm "$T"/f/solo/*_ca_tbl_full_*.csv; check "N7 no outputs (vacuous)" 1 ARMORDER
echo "  G200 selftest: $pass as expected, $fail not"
[ "$fail" -eq 0 ]
