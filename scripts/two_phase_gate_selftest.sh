#!/usr/bin/env bash
# Negative fixtures for scripts/two_phase_gate.sh (G199; RULES rule 6). The gate is run against STUB binaries that write a
# small deterministic output set and misbehave in one named way; each misbehaviour must turn the verdict the gate is meant to
# turn. N0 is the positive control: with no fault the same stubs must PASS, so a gate that fails everything cannot pass this file.
#   N1  default output differs from the reference (one byte)                   -> FAIL (N0r)
#   N2  an explicit-off flag changes one file                                  -> FAIL (N1r)
#   N3  TP-2 knobs change a file when the master flag is off                   -> FAIL (N2)
#   N4  DV-1 sub-knobs change a file when the veto is off                      -> FAIL (N3)
#   N5  shadow flags change a non-shadow file                                  -> FAIL (N4)
#   N6  shadow flags write no shadow file (the identity would be vacuous)      -> FAIL (N4)
#   N7  W14 differs from FT in one file                                        -> FAIL (T1)
#   N8  W8 equals FT too (T1 cannot tell anything apart)                       -> FAIL (T2)
#   N9  the fixture suite exits 1                                              -> FAIL (U1)
#   N10 the fixture suite exits 0 but ran no case ("0 passed, 0 failed")       -> FAIL (U1)
#   N11 the fixture suite binary is missing                                    -> ERROR (exit 2)
#   N12 a simulator run exits non-zero                                         -> ERROR (exit 2)
#   N13 a simulator run exits 0 and writes nothing                             -> ERROR (exit 2), not a vacuous pass
#   N14 an altered byte in run_id.txt only                                     -> PASS (that file is excluded by design)
# usage: bash scripts/two_phase_gate_selftest.sh [<workdir>]    exit 0 when every fixture behaves.
set -u
cd "$(dirname "$0")/.." || exit 2
GATE=$(pwd)/scripts/two_phase_gate.sh
if [ $# -ge 1 ]; then T=$1; mkdir -p "$T" || exit 2; else T=$(mktemp -d "${TMPDIR:-/tmp}/g199st.XXXXXX") || exit 2; trap 'rm -rf "$T"' EXIT; fi
case $T in /*) ;; *) T=$(pwd)/$T ;; esac
mkdir -p "$T/bin" || exit 2

cat > "$T/bin/new" << 'STUB'
#!/usr/bin/env bash
out=; arms=; flags=" "
for a in "$@"; do
    case $a in
        --outdir=*) out=${a#*=} ;;
        --arms=*) arms=${a#*=} ;;
        --specProfile=*|--seed=*|--duration=*|--trace=*) ;;
        *) flags="$flags$a " ;;
    esac
done
F=; [ "$(basename "$0")" = new ] && F=${STUB_FAULT:-}
[ "$F" = crash ] && exit 3
[ "$F" = empty ] && exit 0
has() { case "$flags" in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
anyflag() { case "$flags" in *"--twoPhase"*|*"--caFilter"*|*"--subjDead"*|*"--shadow"*) return 0 ;; *) return 1 ;; esac; }
master=false; has --twoPhaseFlatUntilLock=true && master=true
dwell=false; has --twoPhaseExitDwell=10 && dwell=true
shadow=false; has --shadowFloorVeto=true && shadow=true
for a in ${arms//,/ }; do
    val=S
    # W8 (master on, no dwell) on the ca_tbl arm behaves differently from FT; with the dwell rule it IS FT.
    if [ "$a" = ca_tbl_full ] && [ $master = true ] && [ $dwell = false ]; then val=W8; fi
    [ "$F" = w8equal ] && val=S
    [ "$F" = tiebreak ] && [ "$a" = ca_tbl_full ] && [ $dwell = true ] && [ $master = true ] && val=D
    for i in $(seq 1 32); do printf 'arm,v\n%s,%s\n' "$a" "$val" > "$out/f${i}_${a}_seed7.csv"; done
    if [ "$F" = defbyte ] && ! anyflag; then echo x >> "$out/f1_${a}_seed7.csv"; fi
    if [ "$F" = offbyte ] && has --twoPhaseFlatUntilLock=false; then echo x >> "$out/f1_${a}_seed7.csv"; fi
    if [ "$F" = tp2leak ] && [ $dwell = true ] && [ $master = false ]; then echo x >> "$out/f1_${a}_seed7.csv"; fi
    if [ "$F" = dvleak ] && has --subjDeadPollVetoProbeEvery=2; then echo x >> "$out/f1_${a}_seed7.csv"; fi
    if [ "$F" = shadowleak ] && [ $shadow = true ]; then echo x >> "$out/f1_${a}_seed7.csv"; fi
    if [ $shadow = true ] && [ "$F" != noshadow ]; then
        echo "t,v" > "$out/shadowveto_${a}_seed7.csv"; echo "1,2" >> "$out/shadowveto_${a}_seed7.csv"
        echo "t,v" > "$out/shadowfinder_${a}_seed7.csv"; echo "1,2" >> "$out/shadowfinder_${a}_seed7.csv"
    fi
done
{ echo "arm,x"; for a in ${arms//,/ }; do echo "$a,1"; done; } > "$out/arm_summary.csv"
echo "$0 $* $(date +%s%N)" > "$out/run_id.txt"
[ "$F" = runid_only ] && echo "different" >> "$out/run_id.txt"
exit 0
STUB
cp "$T/bin/new" "$T/bin/ref"; chmod +x "$T/bin/new" "$T/bin/ref"
cat > "$T/bin/test" << 'STUB'
#!/usr/bin/env bash
case ${STUB_ZG:-} in
    fail) echo "  FAIL  something"; echo "  62 passed, 1 failed"; exit 1 ;;
    none) echo "  0 passed, 0 failed"; exit 0 ;;
    *) echo "  63 passed, 0 failed"; exit 0 ;;
esac
STUB
chmod +x "$T/bin/test"

FAIL=0
expect() { # name expected-rc fault zg [testpath]
    local n=$1 want=$2 fault=$3 zg=$4 tp=${5:-$T/bin/test} got
    STUB_FAULT=$fault STUB_ZG=$zg bash "$GATE" "$T/bin/new" "$T/w_$n" "$T/bin/ref" "$tp" > "$T/$n.out" 2>&1
    got=$?
    if [ "$got" = "$want" ]; then printf '  PASS  %-4s expected exit %s (%s)\n' "$n" "$want" "${fault:-${zg:-no fault}}"
    else printf '  FAIL  %-4s expected exit %s, got %s (%s)\n' "$n" "$want" "$got" "${fault:-${zg:-no fault}}"; sed 's/^/        /' "$T/$n.out"; FAIL=1; fi
}
expect N0 0 "" ""
expect N1 1 defbyte ""
expect N2 1 offbyte ""
expect N3 1 tp2leak ""
expect N4 1 dvleak ""
expect N5 1 shadowleak ""
expect N6 1 noshadow ""
expect N7 1 tiebreak ""
expect N8 1 w8equal ""
expect N9 1 "" fail
expect N10 1 "" none
expect N11 2 "" "" "$T/bin/does_not_exist"
expect N12 2 crash ""
expect N13 2 empty ""
expect N14 0 runid_only ""
if [ "$FAIL" -eq 0 ]; then echo "two_phase_gate_selftest: all 15 fixtures behave"; exit 0; fi
echo "two_phase_gate_selftest: FAILED"; exit 1
