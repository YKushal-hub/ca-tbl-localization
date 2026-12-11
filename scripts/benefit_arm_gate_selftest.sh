#!/usr/bin/env bash
# Negative fixtures for scripts/benefit_arm_gate.sh (G198; RULES rule 6). The gate is run against STUB binaries that
# write a small, deterministic output set and misbehave in one named way; each misbehaviour must turn the verdict
# the gate is meant to turn. N0 is the positive control: with no fault the same stubs must PASS, so a gate that fails
# everything cannot pass this file.
#   N1 a byte of one V0 file altered in the new binary           -> FAIL (V0r)
#   N2 a byte of one V1 file altered in the new binary           -> FAIL (V1r)
#   N3 the new binary writes one file more than the reference    -> FAIL (file sets)
#   N4 --benefitArm=ca_tbl moves nothing (ca_tbl_full == V0)     -> FAIL (V2a)
#   N5 --benefitArm=ca_tbl also moves fixed_threshold            -> FAIL (V2b)
#   N6 the benefit flags move ca_tbl_full under the default arm  -> FAIL (V1a)
#   N7 the benefit rule moves nothing under the default arm      -> FAIL (V1b)
#   N8 no skipped slots reported under --benefitArm=ca_tbl       -> FAIL (V2c)
#   N9 --benefitArm=bogus accepted                               -> FAIL (V3)
#   N10 a run exits non-zero                                     -> ERROR (exit 2)
#   N11 a run exits 0 and writes nothing                         -> ERROR (exit 2), not a vacuous pass
#   N12 an altered byte in run_id.txt only                       -> PASS (that file is excluded by design)
# usage: bash scripts/benefit_arm_gate_selftest.sh [<workdir>]    exit 0 when every fixture behaves.
set -u
cd "$(dirname "$0")/.." || exit 2
GATE=$(pwd)/scripts/benefit_arm_gate.sh
if [ $# -ge 1 ]; then T=$1; mkdir -p "$T" || exit 2; else T=$(mktemp -d "${TMPDIR:-/tmp}/g198st.XXXXXX") || exit 2; trap 'rm -rf "$T"' EXIT; fi
case $T in /*) ;; *) T=$(pwd)/$T ;; esac
mkdir -p "$T/bin" || exit 2

# The stub: row values depend only on (lambda>0, arm); STUB_FAULT names the one thing it gets wrong. It is invoked as
# `new` or `ref`; only `new` misbehaves.
cat > "$T/bin/new" << 'STUB'
#!/usr/bin/env bash
lam=0; skip=false; arm=fixed_threshold; out=
for a in "$@"; do
    case $a in
        --benefitLambda=*) lam=${a#*=} ;;
        --benefitSkip868=*) skip=${a#*=} ;;
        --benefitArm=*) arm=${a#*=} ;;
        --outdir=*) out=${a#*=} ;;
    esac
done
F=; [ "$(basename "$0")" = new ] && F=${STUB_FAULT:-}
case $arm in fixed_threshold|ca_tbl|both) ;; *) [ "$F" = acceptbogus ] || { echo "FATAL: --benefitArm=$arm must be one of: fixed_threshold, ca_tbl, both"; exit 1; } ;; esac
[ "$F" = crash ] && exit 3
[ "$F" = empty ] && exit 0
on() { [ "$(echo "$lam > 0" | bc)" = 1 ] && { [ "$arm" = "$1" ] || [ "$arm" = both ]; }; }
A=A0; Fx=F0
on ca_tbl && A=A1
on fixed_threshold && Fx=F1
[ "$F" = nomove ] && A=A0
[ "$F" = leak ] && on ca_tbl && Fx=F1
[ "$F" = default_moves_ca ] && [ "$(echo "$lam > 0" | bc)" = 1 ] && A=A1
[ "$F" = default_inert ] && Fx=F0
{ echo "arm,seed,rmseM"; echo "ca_tbl_full,7,$A"; echo "fixed_threshold,7,$Fx"; } > "$out/arm_summary.csv"
for i in 1 2 3; do echo "file $i of the run, lambda $lam $A $Fx" > "$out/entries_$i.csv"; done
echo "$0 $* $(date +%s%N)" > "$out/run_id.txt"
[ "$F" = runid_only ] && echo "different" >> "$out/run_id.txt"
[ "$F" = extrafile ] && echo x > "$out/extra.csv"
[ "$F" = bytev0 ] && [ "$lam" = 0 ] && echo "file 1 of the run, lambda 0 A0 F0 altered" > "$out/entries_1.csv"
[ "$F" = bytev1 ] && [ "$lam" != 0 ] && [ "$arm" = fixed_threshold ] && echo "altered" >> "$out/entries_2.csv"
if [ "$skip" = true ] && [ "$(echo "$lam > 0" | bc)" = 1 ]; then
    if on fixed_threshold; then echo "    TII-1 benefitSkip868 (fixed_threshold, lambda $lam m^2/J): 868 MHz slots considered 100, skipped 40 (all measured nodes)"; fi
    if on ca_tbl; then
        n=25; [ "$F" = noskip ] && n=0
        echo "    TII-1 benefitSkip868 (ca_tbl_no_integrity, lambda $lam m^2/J): 868 MHz slots considered 100, skipped $n (all measured nodes)"
    fi
fi
exit 0
STUB
cp "$T/bin/new" "$T/bin/ref"; chmod +x "$T/bin/new" "$T/bin/ref"

FAIL=0
expect() { # name expected-rc fault
    local n=$1 want=$2 fault=$3 got
    STUB_FAULT=$fault bash "$GATE" "$T/bin/new" "$T/w_$n" "$T/bin/ref" > "$T/$n.out" 2>&1
    got=$?
    if [ "$got" = "$want" ]; then printf '  PASS  %-4s expected exit %s (%s)\n' "$n" "$want" "${fault:-no fault}"
    else printf '  FAIL  %-4s expected exit %s, got %s (%s)\n' "$n" "$want" "$got" "${fault:-no fault}"; sed 's/^/        /' "$T/$n.out"; FAIL=1; fi
}
command -v bc > /dev/null || { echo "  benefit_arm_gate_selftest ERROR: bc is needed"; exit 2; }
expect N0 0 ""
expect N1 1 bytev0
expect N2 1 bytev1
expect N3 1 extrafile
expect N4 1 nomove
expect N5 1 leak
expect N6 1 default_moves_ca
expect N7 1 default_inert
expect N8 1 noskip
expect N9 1 acceptbogus
expect N10 2 crash
expect N11 2 empty
expect N12 0 runid_only
if [ "$FAIL" -eq 0 ]; then echo "benefit_arm_gate_selftest: all 13 fixtures behave"; exit 0; fi
echo "benefit_arm_gate_selftest: FAILED"; exit 1
