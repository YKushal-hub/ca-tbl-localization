#!/usr/bin/env bash
# Negative fixtures for scripts/no868_gate.sh (G201; RULES rule 6). The gate is run against STUB binaries that write a small deterministic
# output set and misbehave in one named way; each misbehaviour must turn the verdict, on the check named. N0 is the positive control: with
# no fault the same stubs must PASS, so a gate that fails everything cannot pass this file.
#   N1  the reference differs from the new default run in one byte                       -> FAIL (N0r)
#   N2  the two-tier arm differs from the reference                                      -> FAIL (N1r)
#   N3  --arms=all lists ca_tbl_no868                                                    -> FAIL (N2)
#   N4  ca_tbl_full has no tier-1 cycles (the positive control is vacuous)               -> FAIL (P)
#   N5  ca_tbl_no868 spends one subject cycle on tier 1                                  -> FAIL (C1)
#   N6  ca_tbl_no868 never reaches UWB                                                   -> FAIL (C2)
#   N7  ca_tbl_no868 writes the same arm_summary row as ca_tbl_full                      -> FAIL (C3)
#   N8  ca_tbl_no868 has no tier-2 cycles                                                -> FAIL (C4)
#   N9  a simulator run exits non-zero                                                   -> ERROR (exit 2)
#   N10 a simulator run exits 0 and writes nothing                                       -> ERROR (exit 2), not a vacuous pass
#   N12 ca_tbl_no868 relays one 868 MHz frame with no tier-1 cycle                       -> FAIL (C5)
#   N11 an altered byte in run_id.txt only                                               -> PASS (that file is excluded by design)
# usage: bash scripts/no868_gate_selftest.sh [<workdir>]    exit 0 when every fixture behaves.
set -u
cd "$(dirname "$0")/.." || exit 2
GATE=$(pwd)/scripts/no868_gate.sh
if [ $# -ge 1 ]; then T=$1; mkdir -p "$T" || exit 2; else T=$(mktemp -d "${TMPDIR:-/tmp}/g201st.XXXXXX") || exit 2; trap 'rm -rf "$T"' EXIT; fi
case $T in /*) ;; *) T=$(pwd)/$T ;; esac
mkdir -p "$T/bin" || exit 2

cat > "$T/bin/new" << 'STUB'
#!/usr/bin/env bash
out=; arms=
for a in "$@"; do
    case $a in --outdir=*) out=${a#*=} ;; --arms=*) arms=${a#*=} ;; esac
done
F=; [ "$(basename "$0")" = new ] && F=${STUB_FAULT:-}
[ "$F" = crash ] && exit 3
[ "$F" = empty ] && exit 0
mkdir -p "$out"; run=$(basename "$out")
[ "$arms" = all ] && arms=ca_tbl_full,fixed_threshold,static_868,static_2p4
[ "$arms" = all ] || true
{ echo "arm,metric"; } > "$out/arm_summary.csv"
{ echo "arm,subjectId,cycles_868,cycles_2p4,cycles_uwb,tx_868"; } > "$out/subject_summary.csv"
[ "$F" = allhas ] && [ "$run" = a3 ] && arms=$arms,ca_tbl_no868
for a in ${arms//,/ }; do
    c8=50; c2=40; cu=8; x8=0.5; m=$a
    case $a in
        ca_tbl_no868) c8=0; c2=90; x8=0.0; m=b
            [ "$F" = relay868 ] && x8=0.00764
            [ "$F" = leak868 ] && c8=1
            [ "$F" = dead ] && cu=0
            [ "$F" = same ] && m=ca_tbl_full
            [ "$F" = no2p4 ] && c2=0 ;;
        ca_tbl_full) [ "$F" = vacuous ] && c8=0 ;;
    esac
    [ "$F" = same ] && [ "$a" = ca_tbl_no868 ] && m=ca_tbl_full
    [ "$F" = refdiff ] && [ "$run" = a0 ] && [ "$a" = fixed_threshold ] && m=zz
    [ "$F" = twodiff ] && [ "$run" = a1 ] && [ "$a" = ca_tbl_two_tier ] && m=zz
    echo "$a,$m" >> "$out/arm_summary.csv"
    for s in 1 2 3; do echo "$a,$s,$c8,$c2,$cu,$x8" >> "$out/subject_summary.csv"; done
done
echo "commit abc" > "$out/run_id.txt"
[ "$F" = runid ] && echo "commit abd" > "$out/run_id.txt"
exit 0
STUB
chmod +x "$T/bin/new"
cp "$T/bin/new" "$T/bin/ref"

expect() { # name expected-exit check-id [env...]
    local n=$1 want=$2 chk=$3; shift 3
    local got
    got=$(env "$@" bash "$GATE" "$T/bin/new" "$T/w_$n" "$T/bin/ref" > "$T/$n.out" 2>&1; echo $?)
    if [ "$got" != "$want" ]; then echo "  selftest FAIL: $n expected exit $want, got $got (see $T/$n.out)"; BAD=1
    elif [ "$chk" != - ] && ! grep -Eq "G201 (FAIL|ERROR): $chk" "$T/$n.out"; then
        echo "  selftest FAIL: $n exited $got but not on check $chk (see $T/$n.out)"; BAD=1
    else echo "  selftest PASS: $n (exit $got${chk:+, $chk})"; fi
}
BAD=0
expect N0 0 - STUB_FAULT=
expect N1 1 N0r STUB_FAULT=refdiff
expect N2 1 N1r STUB_FAULT=twodiff
expect N3 1 N2 STUB_FAULT=allhas
expect N4 1 P STUB_FAULT=vacuous
expect N5 1 C1 STUB_FAULT=leak868
expect N6 1 C2 STUB_FAULT=dead
expect N7 1 C3 STUB_FAULT=same
expect N8 1 C4 STUB_FAULT=no2p4
expect N9 2 run STUB_FAULT=crash
expect N10 2 run STUB_FAULT=empty
expect N11 0 - STUB_FAULT=runid
expect N12 1 C5 STUB_FAULT=relay868
exit "$BAD"
