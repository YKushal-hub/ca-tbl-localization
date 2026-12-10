#!/usr/bin/env bash
# G193: the ns-3 TestSuite `lora-physics-engine` (src/lora-physics-engine/test/lora-physics-engine-test-suite.cc).
#
# Until 2026-12-10 no gate ran this suite, and it had failed since the baseline (fdc0e7977): 133 failing
# assertions, every one of them visible to `./test.py`, and none of them seen. See docs/TECH_DEBT.md section S.
#
# usage: bash scripts/physics_suite_gate.sh [<test-runner binary> [<suite>]]
#   With no argument it builds and runs the tree's own optimized test-runner.
#
# Exit 0 PASS, 1 FAIL (the suite ran and an assertion failed), 2 ERROR (the suite could not be run:
# tests not configured, runner missing, or the suite name matched nothing). FAIL and ERROR are distinct
# facts, as everywhere in scripts/catbl_gates.sh.
#
# What a firing looks like (rule 9): test-runner prints `FAIL <suite>` and one `test=... in="<file>:<line>"`
# line per failing assertion, and exits 1. What a vacuous pass looks like (rule 12): exit 0 with nothing run,
# which is why the gate counts the suite line and the case lines instead of trusting the exit code.
# Negative fixtures: scripts/physics_suite_gate_selftest.sh (rule 6).
set -u
set -o pipefail
# A runner given as a relative path means relative to where the caller stands. It used to be resolved after the
# cd below, against this script's checkout: run from another worktree, it silently ran THIS checkout's runner and
# reported that binary's verdict (2026-12-10: a PASS for a tree whose suite fails 133 assertions). Fixture N10.
CALLER=$(pwd)
cd "$(dirname "$0")/.." || exit 2
ROOT=$(pwd)
SUITE=${2:-lora-physics-engine}

if [ $# -ge 1 ]; then
    case $1 in
        /*) RUNNER=$1 ;;
        *)  RUNNER=$CALLER/$1 ;;
    esac
else
    # The suite exists only when ns-3 was configured with --enable-tests (RULES.md sect 3).
    if ! grep -q '^NS3_TESTS:BOOL=ON' cmake-cache/CMakeCache.txt 2> /dev/null; then
        echo "  G193 ERROR: tests are not configured (NS3_TESTS is not ON in cmake-cache/CMakeCache.txt);"
        echo "  configure with: ./ns3 configure --enable-examples --enable-tests --build-profile=optimized"
        exit 2
    fi
    ./ns3 build test-runner > /dev/null 2>&1 || { echo "  G193 ERROR: ./ns3 build test-runner failed"; exit 2; }
    RUNNER=$(ls "$ROOT"/build/utils/ns3.*-test-runner-optimized 2> /dev/null | head -1)
fi
[ -n "${RUNNER:-}" ] && [ -x "$RUNNER" ] || { echo "  G193 ERROR: no test-runner at '${RUNNER:-}'"; exit 2; }

OUT=$(mktemp "${TMPDIR:-/tmp}/g193.XXXXXX") || exit 2
trap 'rm -f "$OUT"' EXIT
"$RUNNER" --suite="$SUITE" --verbose > "$OUT" 2>&1
rc=$?

suite_pass=$(grep -c "^PASS $SUITE " "$OUT")
suite_fail=$(grep -c "^FAIL $SUITE " "$OUT")
case_pass=$(grep -c '^  PASS ' "$OUT")
case_fail=$(grep -c '^  FAIL ' "$OUT")
asserts=$(grep -c ' test="' "$OUT")
printf '  G193 runner=%s\n' "$RUNNER"
printf '  G193 suite=%s rc=%d suite_pass=%d suite_fail=%d case_pass=%d case_fail=%d failed_assertions=%d\n' \
    "$SUITE" "$rc" "$suite_pass" "$suite_fail" "$case_pass" "$case_fail" "$asserts"

if [ "$suite_pass" -eq 0 ] && [ "$suite_fail" -eq 0 ]; then
    echo "  G193 ERROR: the suite did not run (no PASS/FAIL line for '$SUITE')"
    head -5 "$OUT" | sed 's/^/    /'
    exit 2
fi
if [ "$rc" -ne 0 ] || [ "$suite_fail" -ne 0 ] || [ "$case_fail" -ne 0 ] || [ "$asserts" -ne 0 ]; then
    echo "  G193 FAIL: $asserts failing assertion(s); by line:"
    grep -o 'in="[^"]*"' "$OUT" | sed 's|.*/||; s/"$//' | sort | uniq -c | sort -rn | head -20 | sed 's/^/    /'
    exit 1
fi
if [ "$suite_pass" -ne 1 ] || [ "$case_pass" -lt 1 ]; then
    echo "  G193 FAIL: exit 0 but $suite_pass suite line(s) and $case_pass case line(s); expected 1 and >= 1"
    exit 1
fi
echo "  G193 PASS: $SUITE, $case_pass case(s), 0 failing assertions"
exit 0
