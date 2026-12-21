#!/usr/bin/env bash
# Negative fixtures for scripts/max_active_tier_gate.sh (G200; RULES rule 6). The gate is run against STUB binaries that write a small
# deterministic output set and misbehave in one named way; each misbehaviour must turn the verdict the gate is meant to turn. N0 is the
# positive control: with no fault the same stubs must PASS, so a gate that fails everything cannot pass this file.
#   N1  the explicit --maxActiveTier=3 run differs from the default in one byte          -> FAIL (N1)
#   N2  the static arms change under --maxActiveTier=2                                   -> FAIL (N2)
#   N3  the reference differs from the new default in one byte                           -> FAIL (N0r)
#   N4  the default run has no UWB cycles (the positive control is vacuous)              -> FAIL (P)
#   N5  --maxActiveTier=2 still leaves one UWB cycle on one subject                      -> FAIL (C1)
#   N6  --maxActiveTier=2 records no refusal (the cap never bit)                         -> FAIL (C2)
#   N7  --maxActiveTier=2 writes the same arm_summary.csv as the default                 -> FAIL (C3)
#   N8  --maxActiveTier=2 with static_uwb is accepted                                    -> FAIL (F1)
#   N9  --maxActiveTier=4 is accepted                                                    -> FAIL (F2)
#   N10 a simulator run exits non-zero                                                   -> ERROR (exit 2)
#   N11 a simulator run exits 0 and writes nothing                                       -> ERROR (exit 2), not a vacuous pass
#   N12 an altered byte in run_id.txt only                                               -> PASS (that file is excluded by design)
# usage: bash scripts/max_active_tier_gate_selftest.sh [<workdir>]    exit 0 when every fixture behaves.
set -u
cd "$(dirname "$0")/.." || exit 2
GATE=$(pwd)/scripts/max_active_tier_gate.sh
if [ $# -ge 1 ]; then T=$1; mkdir -p "$T" || exit 2; else T=$(mktemp -d "${TMPDIR:-/tmp}/g200st.XXXXXX") || exit 2; trap 'rm -rf "$T"' EXIT; fi
case $T in /*) ;; *) T=$(pwd)/$T ;; esac
mkdir -p "$T/bin" || exit 2

cat > "$T/bin/new" << 'STUB'
#!/usr/bin/env bash
out=; arms=; cap=3; dur=0
for a in "$@"; do
    case $a in
        --outdir=*) out=${a#*=} ;;
        --arms=*) arms=${a#*=} ;;
        --maxActiveTier=*) cap=${a#*=} ;;
        --duration=*) dur=${a#*=} ;;
    esac
done
F=; [ "$(basename "$0")" = new ] && F=${STUB_FAULT:-}
[ "${STUB_FAULT:-}" = vacuous ] && F=vacuous
[ "$F" = crash ] && exit 3
[ "$F" = empty ] && exit 0
if [ "$cap" != 2 ] && [ "$cap" != 3 ]; then
    [ "$F" = nofatal2 ] || { echo "FATAL: --maxActiveTier must be 2 or 3, got $cap"; exit 1; }
fi
case ",$arms," in *,static_uwb,*)
    if [ "$cap" = 2 ] && [ "$F" != nofatal1 ]; then echo "FATAL: --maxActiveTier=2 cannot run the arm static_uwb"; exit 1; fi ;;
esac
mkdir -p "$out"
{ echo "arm,seed,cycles_uwb"; } > "$out/arm_summary.csv"
{ echo "arm,subjectId,cycles_uwb,tx_uwb"; } > "$out/subject_summary.csv"
for a in ${arms//,/ }; do
    u=8; tx=0.0100
    case $a in static_*) u=0; tx=0 ;; esac
    if [ "$cap" = 2 ]; then
        u=0; tx=0
        [ "$F" = uwbleak ] && [ "$a" = ca_tbl_full ] && u=1
        [ "$F" = capsame ] && case $a in static_*) ;; *) u=8; tx=0.0100 ;; esac
    fi
    [ "$F" = vacuous ] && [ "$cap" != 2 ] && { u=0; tx=0; }
    [ "$F" = vacuous ] && [ "$cap" = 2 ] && { u=0; tx=0; }
    [ "$F" = staticdrift ] && [ "$cap" = 2 ] && case $a in static_*) u=1 ;; esac
    [ "$F" = drift ] && [ "$cap" = 3 ] && [ "$(basename "$out")" = m1 ] && u=9
    [ "$F" = refdiff ] && [ "$(basename "$0")" = new ] && [ "$(basename "$out")" = m0 ] && u=9
    echo "$a,1,$u" >> "$out/arm_summary.csv"
    for s in 1 2 3; do
        su=0; [ "$s" = 1 ] && su=$u
        echo "$a,$s,$su,$tx" >> "$out/subject_summary.csv"
    done
    if [ "$cap" = 2 ]; then
        n=5; [ "$F" = norefusal ] && n=0
        [ "$F" != norefusal ] || continue
        echo "    MT-1 maxActiveTier ($a): cap 2, steps into UWB refused $n (tag 0: 1)"
    fi
done
echo "commit abc" > "$out/run_id.txt"
[ "$F" = runid ] && echo "commit abd" > "$out/run_id.txt"
exit 0
STUB
chmod +x "$T/bin/new"
cp "$T/bin/new" "$T/bin/ref"

expect() { # name expected-exit check-id [env...] -- runs the gate with the stubs; the exit code AND the named check must match
    local n=$1 want=$2 chk=$3; shift 3
    local got
    got=$(env "$@" bash "$GATE" "$T/bin/new" "$T/w_$n" "$T/bin/ref" > "$T/$n.out" 2>&1; echo $?)
    if [ "$got" != "$want" ]; then echo "  selftest FAIL: $n expected exit $want, got $got (see $T/$n.out)"; BAD=1
    elif [ "$chk" != - ] && ! grep -Eq "G200 (FAIL|ERROR): $chk" "$T/$n.out"; then
        echo "  selftest FAIL: $n exited $got but not on check $chk (see $T/$n.out)"; BAD=1
    else echo "  selftest PASS: $n (exit $got${chk:+, $chk})"; fi
}
BAD=0
expect N0 0 - STUB_FAULT=
expect N1 1 N1 STUB_FAULT=drift
expect N2 1 N2 STUB_FAULT=staticdrift
expect N3 1 N0r STUB_FAULT=refdiff
expect N4 1 P STUB_FAULT=vacuous
expect N5 1 C1 STUB_FAULT=uwbleak
expect N6 1 C2 STUB_FAULT=norefusal
expect N7 1 C3 STUB_FAULT=capsame
expect N8 1 F1 STUB_FAULT=nofatal1
expect N9 1 F2 STUB_FAULT=nofatal2
expect N10 2 run STUB_FAULT=crash
expect N11 2 run STUB_FAULT=empty
expect N12 0 - STUB_FAULT=runid
exit "$BAD"
