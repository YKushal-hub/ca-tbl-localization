#!/usr/bin/env bash
# G193 negative fixtures (rule 6). Each fixture is a stand-in test-runner that prints one canned output,
# built in a temp directory; P0 and N3 use the real runner.
# usage: bash scripts/physics_suite_gate_selftest.sh [<real test-runner binary>]
set -u
cd "$(dirname "$0")/.." || exit 2
ROOT=$(pwd)
GATE="$ROOT/scripts/physics_suite_gate.sh"
REAL=${1:-$(ls "$ROOT"/build/utils/ns3.*-test-runner-optimized 2> /dev/null | head -1)}
[ -n "$REAL" ] && [ -x "$REAL" ] || { echo "  G193 selftest: no real test-runner (configure with --enable-tests)"; exit 2; }
T=$(mktemp -d "${TMPDIR:-/tmp}/g193self.XXXXXX") || exit 2
trap 'rm -rf "$T"' EXIT
pass=0; fail=0
# stub <name> <exit code> <output...>: a runner that ignores its arguments
stub() {
    local f="$T/$1"; local code=$2; shift 2
    { echo '#!/usr/bin/env bash'; echo "cat <<'EOF'"; printf '%s\n' "$@"; echo 'EOF'; echo "exit $code"; } > "$f"
    chmod +x "$f"; echo "$f"
}
check() {  # check <label> <expected exit> <runner> [suite]
    bash "$GATE" "$3" ${4:+"$4"} > "$T/out.txt" 2>&1; local rc=$?
    if [ "$rc" -eq "$2" ]; then
        printf '  G193 ok    %-58s exit=%d\n' "$1" "$rc"; pass=$((pass + 1))
    else
        printf '  G193 FAIL  %-58s exit=%d expected %d\n' "$1" "$rc" "$2"; sed 's/^/      /' "$T/out.txt" | head -5
        fail=$((fail + 1))
    fi
}
C='Verify correct functionality of the LoRa Physics and Hardware Impairment Engine'
A='      test="penalty (actual) > 19.9 (limit)" actual="15" limit="19.9" in="/x/lora-physics-engine-test-suite.cc:327" msg'
check "P0 the real suite" 0 "$REAL"
check "N1 a failing assertion, exit 1" 1 "$(stub n1 1 'FAIL lora-physics-engine 3.5 s' "  FAIL $C 3.5 s" "$A")"
check "N2 exit 0, nothing printed (nothing ran)" 2 "$(stub n2 0)"
check "N3 the real runner, a suite name that matches nothing" 2 "$REAL" no-such-suite-g193
check "N4 exit 0 but a case line says FAIL" 1 "$(stub n4 0 'PASS lora-physics-engine 3.5 s' "  FAIL $C 3.5 s")"
check "N5 PASS lines but exit 1" 1 "$(stub n5 1 'PASS lora-physics-engine 3.5 s' "  PASS $C 3.5 s")"
check "N6 a suite PASS line with no case line" 1 "$(stub n6 0 'PASS lora-physics-engine 3.5 s')"
check "N7 exit 0, PASS lines and a failed-assertion line" 1 "$(stub n7 0 'PASS lora-physics-engine 3.5 s' "  PASS $C 3.5 s" "$A")"
check "N8 no runner at the given path" 2 "$T/does-not-exist"
# N9: the gate copied into a root whose cmake cache has tests off, run with no runner argument
mkdir -p "$T/root/scripts" "$T/root/cmake-cache"
cp "$GATE" "$T/root/scripts/"
echo 'NS3_TESTS:BOOL=OFF' > "$T/root/cmake-cache/CMakeCache.txt"
bash "$T/root/scripts/physics_suite_gate.sh" > "$T/out.txt" 2>&1; rc=$?
if [ "$rc" -eq 2 ] && grep -q 'tests are not configured' "$T/out.txt"; then
    printf '  G193 ok    %-58s exit=%d\n' "N9 tests not configured (NS3_TESTS OFF)" "$rc"; pass=$((pass + 1))
else
    printf '  G193 FAIL  %-58s exit=%d expected 2\n' "N9 tests not configured (NS3_TESTS OFF)" "$rc"; fail=$((fail + 1))
fi
# N10: a relative runner path must resolve against the CALLER's directory. The gate is copied into a repo holding a
# PASSING stub at fx/runner; the caller's directory holds a FAILING stub at the same relative path. Resolving against
# the gate's own checkout (the pre-fix behaviour) reads the repo's stub and passes.
mkdir -p "$T/repo/scripts" "$T/repo/fx" "$T/caller/fx"
cp "$GATE" "$T/repo/scripts/"
cp "$(stub n10pass 0 'PASS lora-physics-engine 3.5 s' "  PASS $C 3.5 s")" "$T/repo/fx/runner"
cp "$(stub n10fail 1 'FAIL lora-physics-engine 3.5 s' "  FAIL $C 3.5 s" "$A")" "$T/caller/fx/runner"
( cd "$T/caller" && bash "$T/repo/scripts/physics_suite_gate.sh" fx/runner ) > "$T/out.txt" 2>&1; rc=$?
if [ "$rc" -eq 1 ] && grep -q "runner=$T/caller/fx/runner" "$T/out.txt"; then
    printf '  G193 ok    %-58s exit=%d\n' "N10 relative runner path, run from another directory" "$rc"; pass=$((pass + 1))
else
    printf '  G193 FAIL  %-58s exit=%d expected 1\n' "N10 relative runner path, run from another directory" "$rc"
    sed 's/^/      /' "$T/out.txt" | head -3; fail=$((fail + 1))
fi
printf '  G193 selftest: %d ok, %d wrong\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
