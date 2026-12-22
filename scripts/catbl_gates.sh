#!/usr/bin/env bash
# CA-TBL regression gates (count: grep -c '^finish ' scripts/catbl_gates.sh; numbers are not contiguous);
# G91-G94 ported from the local line on 2026-10-16 (docs/LOCAL_LINE_INTEGRATION.md).
# Run after every code change.
#
# Every gate RUNS; failures are recorded and reported in the summary block at the end,
# and the script exits 1 if any gate failed. It no longer stops at the first failure --
# fail-fast was masking G7-G9 entirely.
#
# HOW TO INVOKE IT. Run it UNPIPED:
#
#     bash scripts/catbl_gates.sh
#
# If you pipe it -- `| tail`, `| tee`, anything -- `$?` is the LAST command's status,
# not this script's, and a red suite reads green. Either check PIPESTATUS:
#
#     bash scripts/catbl_gates.sh | tee gates.log; [ "${PIPESTATUS[0]}" -eq 0 ]
#
# or redirect instead of piping. This project has now hit pipeline-status masking three
# times -- twice inside this script (see the pipefail note below) and once on the script
# itself, where `SUITE FAILED` was printed alongside a shell exit code of 0 from `tail`.
#
# G1 build / G2 determinism / G3 null ablation / G4 verifier / G5 verifier self-test.
#
# G3 separates RNG contamination from the integrity check's treatment effect on causal
# order (scripts/catbl_g3_ablation.py), so a firing `suspect` no longer turns it red; a
# divergence that predates the first rejection still does.

set -u
# WITHOUT pipefail, `./ns3 run ... | tail -3 || fail` tests tail's exit status, not
# the run's -- and tail essentially always succeeds. Every run below would then be
# treated as passing however it exited. Found by auditing this script against V3.1
# after it had become the primary gate harness. G1 already used ${PIPESTATUS[0]}
# explicitly; the run sites did not.
set -o pipefail
cd "$(dirname "$0")/.." || exit 2
ROOT=$(pwd)

# ---------------------------------------------------------------------------
# The suite USED to regenerate results/{causal,det_a,det_b} in place. Those three
# directories are tracked evidence, and the suite is the thing that verifies them:
# overwriting them with output from whatever binary is current makes it impossible
# to ask whether they were correct BEFORE the suite ran, and silently re-dates
# their sidecars to the last gate run rather than the producing run. Found by the
# 2026-08-29 diagnostic, whose own start/end tree check caught six modified files.
#
# All regeneration now goes to a temporary directory. The tracked copies are read,
# never written. G6 compares the two and says which way it disagrees.
WORK=$(mktemp -d "${TMPDIR:-/tmp}/catbl_gates.XXXXXX") || exit 2
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

SEED=${CATBL_SEED:-7}
DUR=${CATBL_DURATION:-3600}

# ---------------------------------------------------------------------------
# The suite USED to exit on the first failing gate. That made every gate after the
# first failure unobservable -- and once G6 went deliberately red (pre-D1 evidence
# drift, cleared only by baseline_v7), G7, G8 and G9 could not be seen to run at
# all. "A check that cannot be observed is not a check" applies to the harness as
# much as to the checks.
#
# Every gate now runs. Failures are recorded and reported in a summary; the overall
# exit code is still non-zero if anything failed. This changes OBSERVABILITY, not
# strictness.
#
# FAIL and ERROR are kept distinct throughout: a gate that ran and found a problem
# is a different fact from a gate that could not run because its input was missing.
GATE_ORDER=""
declare -A GATE_ST
declare -A GATE_MSG

mark() {  # mark <gate> <FAIL|ERROR> <message>
    case "${GATE_ST[$1]:-}" in
        ERROR) ;;                        # ERROR is stickiest
        FAIL)  [ "$2" = ERROR ] && { GATE_ST[$1]=$2; GATE_MSG[$1]=$3; } ;;
        *)     GATE_ST[$1]=$2; GATE_MSG[$1]=$3 ;;
    esac
}
fail()  { mark "$1" FAIL  "${2:-}"; printf '\n--- %s recorded FAIL ---\n' "$1"; return 1; }
gerror(){ mark "$1" ERROR "${2:-}"; printf '\n--- %s recorded ERROR: %s ---\n' "$1" "${2:-}"; return 1; }

finish() {  # finish <gate>  -- close a gate, printing whatever it accumulated
    local g
    local st
    g=$1
    st=${GATE_ST[$g]:-PASS}
    GATE_ST[$g]=$st
    GATE_ORDER="$GATE_ORDER $g"
    printf '\n=== %s %s ===\n' "$g" "$st"
}
pass() { finish "$1"; }

# ---------------------------------------------------------------- G1: build
printf '\n--- G1 build ---\n'
./ns3 build 2>&1 | tail -40
[ "${PIPESTATUS[0]}" -eq 0 ] || fail G1
# T9: the optimized profile is required (RULES.md sect 3); the check is shown able to fail on a debug cache.
bash scripts/build_profile_check.sh || fail G1
sed 's/^build_profile:INTERNAL=.*/build_profile:INTERNAL=debug/' cmake-cache/CMakeCache.txt > "$WORK/fixture_cache.txt"
if bash scripts/build_profile_check.sh "$WORK/fixture_cache.txt" > /dev/null; then
    echo "  build profile fixture: a debug cache passed"; fail G1
else
    echo "  build profile fixture: a debug cache is refused"
fi
finish G1

# --------------------------------------------------- G2: determinism
# Identical flags on both runs. --trace=false, so this pass leaves the traced
# CSVs in results/causal untouched -- G3 rewrites them below (see v3 section 3.10).
printf '\n--- G2 determinism ---\n'
mkdir -p "$WORK/det_a" "$WORK/det_b"
./ns3 run "ca_tbl_causal_sim --seed=$SEED --duration=$DUR --outdir=$WORK/det_a --trace=false" 2>&1 | tail -3 || fail G2
./ns3 run "ca_tbl_causal_sim --seed=$SEED --duration=$DUR --outdir=$WORK/det_b --trace=false" 2>&1 | tail -3 || fail G2
for f in "$WORK/det_a/arm_summary.csv" "$WORK/det_b/arm_summary.csv"; do
    [ -s "$f" ] || { printf 'missing or empty: %s\n' "$f"; fail G2; }
done
diff "$WORK/det_a/arm_summary.csv" "$WORK/det_b/arm_summary.csv" || fail G2
finish G2

# ------------------------------------- G3: traced run + null ablation
# This run is ALSO the traced pass that G4 reads. Running it here, immediately
# before the verifier, is what stops the verifier reading a stale trace.
printf '\n--- G3 traced run + null ablation ---\n'
mkdir -p "$WORK/causal"
# A fresh mktemp directory cannot contain stale output, which is what the old
# `rm -f` guarded against when this ran in place.
./ns3 run "ca_tbl_causal_sim --seed=$SEED --duration=$DUR --outdir=$WORK/causal" 2>&1 | tail -5 || fail G3

FULL=$WORK/causal/trace_ca_tbl_full_seed$SEED.csv
NOINT=$WORK/causal/trace_ca_tbl_no_integrity_seed$SEED.csv
for f in "$FULL" "$NOINT"; do
    [ -s "$f" ] || { printf 'missing or empty: %s\n' "$f"; fail G3; }
done

# A bare diff cannot say WHY the arms differ, and the two reasons need opposite
# verdicts: RNG contamination voids every arm-vs-arm claim, while an integrity
# rejection propagating through the estimator is the mechanism working. The old
# gate failed on both and asserted the first in its message. It went red the
# moment the check started firing, and CATBL_SKIP_G3=1 was the only way out --
# a waiver that switches off the contamination detector as well.
#
# catbl_g3_ablation.py separates them on causal order: a rejection cannot explain
# a divergence that predates it. See the header there.
python3 scripts/catbl_g3_ablation.py "$FULL" "$NOINT" || fail G3
finish G3

# ------------------------------------------------------------- G4: verifier
printf '\n--- G4 verifier ---\n'
if [ ! -s "$WORK/causal/arm_summary.csv" ]; then
    gerror G4 "G3 produced no arm_summary -- the verifier had nothing to read"
else
    python3 scratch/python_handoff/verify_causal_sim.py --scratch "$WORK/causal" || fail G4
fi
finish G4

# --------------------------------------------------- G5: verifier self-test
# G4 asks whether the verifier passes. G5 asks whether it FAILS when it should --
# which nothing did until the audit, and which is why two holes (a missing arm
# trace, a stale summary) survived in it undetected. Runs in seconds against the
# directory G3 just produced; no simulation.
printf '\n--- G5 verifier self-test ---\n'
if [ ! -s "$WORK/causal/arm_summary.csv" ]; then
    gerror G5 "G3 produced no arm_summary -- the self-test had nothing to run against"
else
    bash scripts/catbl_verifier_selftest.sh "$WORK/causal" || fail G5
fi
finish G5

# ------------------------------- G6: tracked evidence vs a fresh run (read-only)
# The tracked copies are EVIDENCE. This gate reads them and never writes them.
# The two ways it can go red need opposite responses, so it says which:
#   * the fresh run errored           -> the binary or the scenario is broken
#   * the tracked evidence disagrees  -> the committed numbers were produced by a
#                                        different engine; regenerate deliberately
#                                        to a NEW path and repoint citations.
printf '\n--- G6 tracked evidence vs fresh run (read-only) ---\n'
G6_MISMATCH=0
# Repointed to the post-D1 regeneration (baseline_v7, 2026-08-29). The pre-D1
# directories results/{causal,det_a,det_b} are KEPT, with superseded notes; they are
# not compared against a current-engine run because they were produced by a different
# engine and would fail forever. Nothing was overwritten to make this gate green.
# tracked path and fresh path are mapped EXPLICITLY. They are not the same name:
# the tracked evidence lives at results/<x>_v7 while the fresh run writes to
# $WORK/<x>. Deriving one from the other made the gate compare a real file against a
# path that never existed, and report a disagreement where there was none.
# REPOINTED 2026-09-08 to the post-topology generation, which is this gate's own
# documented remedy applied a second time. The 2026-09-07 correction changed the
# DEPLOYMENT -- one population of tri-band nodes instead of three disjoint anchor
# populations -- so results/{causal,det_a}_v7 were produced by a geometry the scenario
# no longer builds and disagreed with every fresh run, permanently and correctly.
#
# Nothing was overwritten to make this gate green: causal_v7 and det_a_v7 are still
# tracked, still cited, and still describe what those runs produced. causal_v8 and
# det_a_v8 are NEW paths, generated at exactly the flags G3 and G2 use so the
# comparison is like for like, on a clean tree at 233f98a with dirty 0.
#
# They are the v8 generation, same as baseline_v8, at DIFFERENT flags: baseline_v8
# carries --nlosSource=propagation --arbitrateDutyBudget=true --pcsForm=legacy and is
# the null-control reference, while these two are pure defaults and are the evidence
# this gate compares against. Do not substitute one for the other.
#
# ITS OWN RUN SINCE 2026-09-29, and the reason is the flag, not the gate. The v11 pair
# was produced when --gatewayEdgeServer defaulted false; it now defaults true, so G2's
# and G3's default runs no longer share the tracked evidence's configuration and a
# comparison with them would disagree on energy for a reason this gate is not about.
# One run at the evidence's recorded arguments with the flag at its ORIGINAL default,
# --trace=false because arm_summary.csv does not depend on tracing (causal_v11 and
# det_a_v11 carry the same digest, 26e85540...). G2-G5 keep testing the shipped default.
mkdir -p "$WORK/g6_nodeside"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --seed="$SEED" --duration="$DUR" \
    --trace=false --gatewayEdgeServer=false --outdir="$WORK/g6_nodeside" \
    > "$WORK/g6_nodeside.log" 2>&1 || gerror G6 "node-side run exited non-zero"
# REPOINTED 2026-10-18 (T16), the remedy applied a third time: DESIGN_DECISIONS 16 moved the code-default box
# (1000 -> 340 m), so causal_v11/det_a_v11 describe a deployment the default no longer builds. causal_v12 and
# det_a_v12 are NEW paths, one run at exactly this gate's arguments on a clean tree (source e93f35c0 dirty 0). v11 stays
# tracked and cited as what those runs produced.
for spec in "causal_v12/arm_summary.csv:g6_nodeside/arm_summary.csv" \
            "det_a_v12/arm_summary.csv:g6_nodeside/arm_summary.csv"; do
    tracked="results/${spec%%:*}"
    fresh="$WORK/${spec##*:}"
    if [ ! -s "$fresh" ]; then
        printf 'THE FRESH RUN ERRORED: %s is absent or empty.\n' "$fresh"
        printf 'This is a broken binary or scenario, NOT a disagreement about evidence.\n'
        gerror G6 "fresh run produced no $fresh"
        # `continue` is load-bearing. fail/gerror no longer exit, so without it control
        # falls through to the cmp below and prints "the tracked evidence disagrees"
        # about a file that was never written -- reporting an ERROR as a FAILURE, which
        # is the one distinction this gate exists to preserve.
        continue
    fi
    if [ ! -s "$tracked" ]; then
        printf 'no tracked copy at %s -- nothing to compare against, skipping\n' "$tracked"
        continue
    fi
    if cmp -s "$tracked" "$fresh"; then
        printf 'match: %s\n' "$tracked"
    else
        G6_MISMATCH=1
        printf '\nTHE TRACKED EVIDENCE DISAGREES WITH A FRESH RUN: %s\n' "$tracked"
        printf 'The fresh run completed normally. The committed file was produced by a\n'
        printf 'different engine or configuration than the one built now.\n'
        printf 'Remedy: regenerate deliberately to a NEW path (baseline_v7) and repoint\n'
        printf 'the citations. Do NOT overwrite the tracked copy -- documents cite the\n'
        printf 'numbers the original run produced.\n'
        diff <(head -3 "$tracked") <(head -3 "$fresh") | head -8
    fi
done
[ "$G6_MISMATCH" -eq 0 ] || fail G6
finish G6

# ------------------------- G7: the suite must not have mutated the tree
# A gate suite that rewrites its own subject fails its own run. This is the check
# that would have caught the defect G6's comment describes, the first time it
# happened rather than after two campaigns.
printf '\n--- G7 suite did not modify tracked files under results/ ---\n'
# --untracked-files=no is load-bearing: results/ holds untracked campaign output
# at all times, so the unqualified form reports dozens of `??` entries and the
# gate would fail on every run for a reason that has nothing to do with mutation.
# The question is whether the suite modified TRACKED evidence.
DIRTY=$(git status --porcelain --untracked-files=no -- results/ 2>/dev/null)
if [ -n "$DIRTY" ]; then
    printf 'THE SUITE MUTATED TRACKED RESULTS:\n%s\n' "$DIRTY"
    fail G7
fi
printf 'git status --porcelain -- results/ is empty\n'
finish G7

# ------------------ G8: files the rules require to stay untracked, are untracked
# Enforced by memory until 2026-08-29, when it failed: 35466c0 tracked
# CA_TBL_HANDOFF_v4.md for the first time and aa8328b had to untrack it. A rule
# enforced by recall is not enforced. The list is duplicated in .gitignore, which
# stops the mistake; this gate catches it if .gitignore is bypassed with `git add -f`
# or if a path is already in the index when the ignore rule is added.
printf '\n--- G8 must-stay-untracked files are untracked ---\n'
G8_BAD=0
for f in CA_TBL_HANDOFF_v4.md CA_TBL_HANDOFF_v5.md CA_TBL_HANDOFF_v6.md SESSION_CHANGELOG.md CA_TBL_SIMULATION_REPORT.md; do
    if git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
        printf 'TRACKED BUT MUST NOT BE: %s\n' "$f"
        printf '  remedy: git rm --cached %s   (keeps the file on disk)\n' "$f"
        G8_BAD=1
    else
        printf 'untracked, correct: %s\n' "$f"
    fi
done
[ "$G8_BAD" -eq 0 ] || fail G8
finish G8

# ---------------------- G9: every named deliverable IS tracked, and is committed
# G8 asserts certain files are NOT tracked. G9 is the opposite direction, and nothing
# in the suite could see it: Simulation.md -- one of the two named deliverables --
# had ZERO commits across the entire project and was invisible for its whole life.
# A deliverable that exists only on one machine is not a deliverable.
#
# The second assertion matters as much as the first. A tracked-but-modified
# deliverable means a cited number is sitting uncommitted in the working tree, which
# is how a citation comes to point at something the repository does not contain.
printf '\n--- G9 named deliverables are tracked and committed ---\n'
G9_BAD=0
for f in Architecture.md Simulation.md; do
    if ! git ls-files --error-unmatch "$f" >/dev/null 2>&1; then
        printf 'DELIVERABLE NOT TRACKED: %s\n' "$f"
        printf '  a deliverable that exists only on one machine is not a deliverable\n'
        printf '  remedy: git add %s\n' "$f"
        G9_BAD=1
        continue
    fi
    if [ -n "$(git status --porcelain --untracked-files=no -- "$f")" ]; then
        printf 'DELIVERABLE TRACKED BUT UNCOMMITTED: %s\n' "$f"
        printf '  a cited number is uncommitted in the working tree\n'
        G9_BAD=1
        continue
    fi
    printf 'tracked and clean: %s\n' "$f"
done
[ "$G9_BAD" -eq 0 ] || fail G9
finish G9

# ------------------- G10: every cited path resolves in the repository
# Simulation.md -- a named deliverable -- had zero commits for the whole project
# because nothing ever asked whether the repository contained the things its own
# documents cite. G9 fixed that for the two deliverables; G10 asks it of every
# backtick-cited path in every tracked document.
#
# The allowance list in scripts/citation_audit.py is ENUMERATED, with a reason per
# entry -- deliberately-untracked docs and files inside EXCLUDED.md directories. It
# is not a blanket exemption for anything that happens to be untracked.
#
# Fixture first (added 2026-10-16 -- G10 had none, against working rule 6): six throwaway
# repos; the clean one and one citing an allow-listed untracked file pass, every unresolved
# form fails, including an UNLISTED untracked file -- so the allowance stays an enumeration.
printf '\n--- G10 cited paths resolve in the repository (fixture, then the tree) ---\n'
if ! bash scripts/catbl_citation_fixture.sh; then
    gerror G10 "the citation fixture did not behave -- the gate's verdict would mean nothing"
else
    python3 scripts/citation_audit.py || fail G10
fi
finish G10

# --------------------- G12: no attribution in identity or message, any commit
# The rule was violated because nothing enforced it: 27 commit messages carried a
# trailer before the 2026-09-01 rewrite (SHA_MAP.md). Author and committer were
# always correct; the message body was not checked by anything.
printf '\n--- G12 no attribution in commit metadata or messages ---\n'
G12_BAD=0
# Two DIFFERENT patterns, because attribution in an identity field and attribution in
# a message body do not look the same.
#
# The first version used one broad topic-word pattern for both, and it failed on the
# very commit that DOCUMENTS this rule -- the message contained the word "assistant"
# while describing what was removed. A check that cannot survive its own policy being
# written down is too broad. Attribution is a FORM, not a subject: a trailer line, or
# a vendor identity. Prose describing the policy is not attribution.
G12_ID_PAT='cl[a]ude|anthr[o]pic|assistant|copilot|\bbot\b'
# NARROWED 2026-09-05 by owner decision: co-authored-by is no longer matched in
# message bodies. The identity-field check above is UNCHANGED and still blocks an
# assistant appearing as author or committer, which is the property that actually
# matters -- who the record says wrote the work. A trailer is a note in prose; an
# identity field is a claim of authorship.
#
# This is a deliberate NARROWING OF SCOPE, not a gate edited to make it pass: G12
# was already GREEN when this change was made, because the trailers had been
# removed by the 2026-09-05 rewrite. The standing project rule in RULES.md 2 is
# unchanged -- do not write attribution -- this only stops the gate enforcing the
# message-body half of it, which the owner deferred.
# REVERTED 2026-09-05, same day, and the reason is worth keeping. This briefly read
# (generated[- ]with|assisted-by:) so that "Generated with <tool>", which carries no
# colon, would be caught. That immediately turned G12 red on the very commit that
# DOCUMENTED the change, because its message contains that phrase at the start of a
# line -- the exact failure the note above already records, reintroduced.
#
# The note above is right and the widening was wrong. Attribution in a COMMIT MESSAGE
# is a git trailer, which is Key: Value. "Generated with X" is not a trailer, it is a
# pull-request body convention, and pull request bodies are not commit messages. The
# colon is what distinguishes the form from prose about the form, and requiring it is
# what lets this gate survive its own policy being written down.
# ANCHORED 2026-09-08, and it is the same lesson a third time. The vendor-handle
# alternatives were the only unanchored ones in this pattern, so they matched a handle
# ANYWHERE IN PROSE -- including in the commits that document this gate. e431eff says
# in its own body "those two alternatives are unanchored, unlike the trailer
# alternatives", diagnosing precisely this and never fixing it; 1164e5d trips on a line
# listing the pattern's own alternatives. Identity fields are clean across every commit.
#
# The note above already states the principle and the trailer alternatives already obey
# it: attribution is a FORM, not a subject, and the colon is what distinguishes the form
# from prose about the form. A vendor handle is attribution when it appears as a
# TRAILER VALUE -- Key: something@vendor -- and is prose when it appears in a
# sentence. Anchored to that form, both documenting commits pass and a real trailer
# still does not.
#
# co-authored-by lines are stripped BEFORE matching, which preserves the 2026-09-05
# owner narrowing exactly: that trailer is deliberately not enforced in message bodies,
# and anchoring the handles to trailer form would otherwise have re-widened it by the
# back door.
# TIGHTENED 2026-09-08, hours later, because the anchoring commit tripped its own gate
# -- the FOURTH time this check has fired on a commit that documents it. 233f98a's body
# lists its negative fixtures as literal trailer lines, and "Signed-off-by: bot
# <x@vendor.example>" is indistinguishable from the real thing unless indentation counts.
#
# It counts, and it is the right discriminator rather than a convenient one. A GIT
# TRAILER SITS AT COLUMN 0 in the trailer block; git's own parser will not read an
# indented line as a trailer. So an indented Key: Value is documentation quoting the
# form, and an unindented one is the form. Requiring column 0 is therefore STRICTER
# about what counts as a trailer, not laxer: nothing git would treat as attribution can
# hide behind indentation, and prose quoting a fixture no longer convicts.
#
# The leading [[:space:]]* was inherited from the original pattern and was never
# examined. It is what made every documenting commit an offender.
G12_MSG_PAT='^(generated[- ]with|assisted-by):|^[A-Za-z][A-Za-z0-9-]*:[[:space:]]*[^:]*@(anthr[o]pic|openai)'
n_id=$(git log --format='%an|%ae|%cn|%ce' | grep -icE "$G12_ID_PAT" || true)
if [ "${n_id:-0}" -ne 0 ]; then
    printf 'ATTRIBUTION IN IDENTITY FIELDS: %s commit(s)\n' "$n_id"
    G12_BAD=1
else
    printf 'identity fields clean across %s commits\n' "$(git rev-list --count HEAD)"
fi
n_msg=0
while read -r h; do
    if git log -1 --format='%B' "$h" | grep -viE '^[[:space:]]*co-authored-by:' | grep -qiE "$G12_MSG_PAT"; then
        n_msg=$((n_msg + 1))
        [ "$n_msg" -le 3 ] && printf '  offending commit: %s %s\n' "$(git rev-parse --short "$h")" "$(git log -1 --format='%s' "$h" | cut -c1-50)"
    fi
done < <(git log --format='%H')
if [ "$n_msg" -ne 0 ]; then
    printf 'ATTRIBUTION IN MESSAGE BODIES: %d commit(s)\n' "$n_msg"
    printf '  remedy: this requires a history rewrite and is authorised only by the owner\n'
    G12_BAD=1
else
    printf 'message bodies clean\n'
fi
[ "$G12_BAD" -eq 0 ] || fail G12
finish G12

# ------------------------ G11: the propagation study, under the gates
# Wired in 2026-09-02, after validate.py was rebuilt to COMPUTE the link budget rather
# than read it from the probe. It is RED, for an accuracy reason and not a
# construction one: the model leaves out terms the engine applies (foliage density
# x0.8, terrain, IQ degradation; TECH_DEBT J.1, R.7). It has carried foliage itself
# since e984476a2, so "the model omits foliage" is no longer the reason. The
# precedent is G6, which sat red by design with its remedy recorded beside it.
# The propagation sweeps stay blocked while it is red -- that is the point.
printf '\n--- G11 propagation study: corpus, reconciliation, tracking ---\n'
# T18: the corpus is deterministic (seed 20260819), git-ignored and digest-checked by assertion 1; regenerate it when
# absent, so a fresh tree reaches the comparison instead of stopping at a missing file.
[ -f src/catbl-propagation-study/results/corpus.json ] || ( cd src/catbl-propagation-study && python3 corpus.py > /dev/null )
python3 scripts/propagation_study_gate.py || fail G11
finish G11

# ---------------- G13: every sidecar SHA resolves, in history or via SHA_MAP.md
# A run_id.txt's `source <sha>` is the only link between a results directory and the
# code that produced it. The 2026-09-01 attribution rewrite moved 30 commits and left
# 1283 sidecars citing SHAs no longer in history; they resolve through SHA_MAP.md.
# This asserts there is no THIRD case -- a SHA that exists in neither place.
printf '\n--- G13 sidecar source SHAs resolve ---\n'
python3 scripts/sidecar_sha_audit.py || fail G13
bash scripts/sidecar_sha_audit_selftest.sh "$WORK/g13" || fail G13   # negative fixtures (rule 6), added 2026-12-10
finish G13

# ---------------- G14: the sensitivity tables and their SF index agree
# A7. The six-decibel SF-index defect -- `sf - 7` against tables whose index 0 is SF5 --
# sat on the tier carrying ~95% of active cycles and PASSED EVERY GATE, VERIFIER CHECK
# AND VALIDATION IN THIS PROJECT. What found it was an independent closed-form model
# refusing to reconcile, not a check.
#
# The existing fidelity checks verify ranging precision and energy accounting, both of
# which are downstream of whether a packet was received at all. None of them reads the
# sensitivity table. This one does, and it asserts the table's declared base against the
# index expression the engine actually uses.
#
# Its negative fixtures are in scripts/sensitivity_gate_selftest.sh and include D1
# itself. Run BOTH -- a gate that has only ever passed proves nothing (rule 6).
printf '\n--- G14 sensitivity table SF-index fidelity ---\n'
python3 scripts/sensitivity_gate.py || fail G14
bash scripts/sensitivity_gate_selftest.sh || fail G14
finish G14

# ---------------- G15: relayed-range admission (C5), A1-A5 with negative fixtures
# A relayed range is NOT a range. r_AB + r_BG is an upper bound on |A-G| by the triangle
# inequality, tight only when the three are collinear, and handing it to the filter as a
# range is the same category error as applying a ToA Cramer-Rao bound to RSSI inversion
# -- which this project has already made once. What a relay supplies is a pseudo-anchor
# with a covariance: sigma_eff^2 = sigma_range^2 + u^T P_B u.
#
# The five admission conditions each mark a place where the error model STOPS HOLDING,
# not a place where the measurement is merely poor. A poor measurement can be
# down-weighted; one whose error model is wrong cannot, because the weight would be
# computed from the same wrong model.
#
# The suite is its own negative fixture set (rule 6): each condition is violated in turn
# and must produce ITS OWN rejection code, so one over-broad condition cannot mask the
# absence of the other four. The positive control is the same measurement with the
# single violation removed.
printf '\n--- G15 relayed-range admission (C5) ---\n'
./build/scratch/ns3.47-ca_tbl_relay_admission_test-optimized || fail G15
finish G15

# ---------------- G16: the anchor grant tie-break is REACHED (L.1.4, Network sect 6)
# CaTblGrantCoordinator had a passing unit suite and zero scenario call sites: the rule
# was right and nothing ran it. A unit suite cannot see that; only a run can. This runs
# the arc deployment (NC2's flags, the regime in which one tier-1 ESC_REQUEST reaches
# several gateways at once) with --anchorGrantGossipS=5 and requires, in the verdict file
# the run writes, two gateways reaching OPPOSITE verdicts on one field node -- the higher
# id WIN, the lower id DEFER -- with every row obeying the lower-id-defers rule.
#
# Negative fixtures in scripts/grant_tiebreak_gate_selftest.sh, including the same run
# with the flag off, which must FAIL (rule 6). Both run; neither alone is the gate.
printf '\n--- G16 anchor grant tie-break reached (L.1.4) ---\n'
mkdir -p "$WORK/g16"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=ca_tbl_full --seed=7 \
    --duration=1800 --trace=false --nFinders=4 --finderPseudoAnchor=true --finderMode=2 \
    --finderDispersal=1.0 --sendHandshakeFrames=true --finderDigestPeriodS=20 \
    --boxHalf=2000 --nGateways=5 --gwArcDeg=140 --gwArcCentreDeg=180 \
    --anchorGrantGossipS=5 --outdir="$WORK/g16" > "$WORK/g16.log" 2>&1 \
    || gerror G16 "flag-on run exited non-zero"
python3 scripts/grant_tiebreak_gate.py "$WORK/g16/grant_verdicts_ca_tbl_full_seed7.csv" \
    || fail G16
bash scripts/grant_tiebreak_gate_selftest.sh || fail G16
finish G16

# ---------------- G17 / G17b: relay depth 2 (L.1.2, Network sect 5)
# CaTblComposeRelayChain, --maxRelayDepth and --relayVarBudget existed and the scenario
# hard-set hopDepth = 1. --relayChain lets a relay short of three anchors range a relay
# that holds a fix this cycle, and take that relay's depth + 1 when its step FUSES the
# range. This runs it (static_2p4, 600 s, four tags, budget 156^2 -- one tier-2 r80) and
# reads the decision log the run writes.
#
# G17 requires the chain wired and honest: every A2 label agreeing with its row's numbers,
# every admitted sigma_eff within [sigma_raw, sqrt(sigma_raw^2 + tr P)], every depth >= 2
# preceded by the fuse that earned it, and the budget half of A2 seen both admitting and
# refusing. GREEN.
#
# G17b is the L.1.2 done-when: depth 2 reached, and A2 admitting and refusing on the
# budget AT depth 2. It needs the relays' round (--relaySlots, C5_INSTANT). Without it every
# relay exchange in a cycle is stamped with the cycle's one instant and the engines'
# interference registry treats them as simultaneous, so no two relays hold a fix in one
# cycle and no relay-to-relay exchange delivers: that was G17's own run until 2026-09-30,
# and G17b was red from b390ed6 until the round got instants of its own. With it, 4 fuses
# and 40 depth-2 decisions (A2 at depth 2: pass 19, budget 21). --stdout recounts the run's
# own counters, so the green is traced to the round: every relay-to-relay exchange moved,
# the round inside the cycle, the CSV's fuse rows equal to the run's.
#
# SINCE 2026-09-30 THE ROUND IS THE DEFAULT in every relayed run (--relaySlots=auto), so
# neither gate names the flag: G17's run is at the default, and G17b reads that same run.
# Until then G17b ran its own copy with --relaySlots=true. The two runs are byte-identical
# (every output file; only the stderr NOTE that the default engaged differs), so reading
# G17's is the same evidence without the second run, and a default that reverted would
# turn G17b red through --stdout (no round line) and the fuse count -- which is N14.
#
# Negative fixtures in scripts/relay_chain_gate_selftest.sh, including the same run with
# the chain off, G17b's run with --relaySlots=false (N14), and the first draft's own
# depth-from-nowhere rows (rule 6).
printf '\n--- G17 relay chain wired, A2 and provenance honest (L.1.2) ---\n'
mkdir -p "$WORK/g17"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=static_2p4 --seed=7 \
    --duration=600 --trace=false --boxHalf=200 --nTags=4 --relayedRanging=true \
    --relayChain=true --maxRelayDepth=2 --relayVarBudget=24336 --interferenceFrameKey=false --outdir="$WORK/g17" \
    > "$WORK/g17.log" 2>&1 || gerror G17 "flag-on run exited non-zero"
python3 scripts/relay_chain_gate.py "$WORK/g17/relay_chain_static_2p4_seed7.csv" || fail G17
bash scripts/relay_chain_gate_selftest.sh || fail G17
finish G17

printf '\n--- G17b relay depth 2 reached, A2 on the budget at depth 2 (L.1.2 done-when) ---\n'
if [ ! -s "$WORK/g17/relay_chain_static_2p4_seed7.csv" ] || [ ! -s "$WORK/g17.log" ]; then
    gerror G17b "G17's run wrote no chain log or no stdout -- nothing to read"
else
    python3 scripts/relay_chain_gate.py --require-depth2 --stdout "$WORK/g17.log" \
        "$WORK/g17/relay_chain_static_2p4_seed7.csv" || fail G17b
fi
finish G17b

# ---------------- G18 / G18b: position fixes routed (L.1.1, Network sect 2-3)
# CaTblRoutingTable, the ETX baseline, the confidence metric and Divergences() had a
# passing unit suite and zero scenario call sites. --fixRouting builds a table on every
# relay from the links it has heard and routes each relay's ENTRY_PUSH to the gateway
# backbone hop by hop, choosing on ETX while scoring the confidence metric in the same
# call; --fixRoutingConfidence makes the confidence metric the selector. This runs both
# (static_2p4, 600 s, five relays, default box: the relays dwell out of 2.4 GHz reach of
# every gateway, so most fixes must cross a relay) and reads the hop log each writes.
#
# G18 is the L.1.1 done-when under ETX: a fix handed to a next hop that is not a gateway,
# a relayed fix delivered, Divergences() non-zero -- with every row consistent with the
# metric that routed it, every relayed hop continuous with the forward behind it, and the
# CSV recounted against the run's own counters (router = tables = CSV).
# G18b is the same file contract under the confidence selector, and requires a diverged
# hop that the fix actually crossed: traffic sent where ETX would not have sent it.
#
# SINCE 2026-09-30 both runs are at the --relaySlots default, which gives the relays'
# ranging round instants of its own in every relayed run (C5_INSTANT; TECH_DEBT M.1), and
# --require-round makes both gates TEST that default rather than merely run under it: the
# log must show the round. Until then both ran with every relay exchange at the cycle's one
# instant, which that run still reproduces byte-for-byte with --relaySlots=false.
#
# Negative fixtures in scripts/fix_routing_gate_selftest.sh, including the same run with
# the flag off, a real ETX-routed log offered to G18b, and G18's own run with
# --relaySlots=false offered with and without --require-round (P4/N14) (rule 6).
printf '\n--- G18 position fixes routed, ETX and confidence diverge (L.1.1) ---\n'
mkdir -p "$WORK/g18" "$WORK/g18b"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=static_2p4 --seed=7 \
    --duration=600 --trace=false --relayedRanging=true --nTags=6 --fixRouting=true \
    --outdir="$WORK/g18" > "$WORK/g18.log" 2>&1 || gerror G18 "flag-on run exited non-zero"
python3 scripts/fix_routing_gate.py --require-round --stdout "$WORK/g18.log" \
    "$WORK/g18/fix_routing_static_2p4_seed7.csv" || fail G18
bash scripts/fix_routing_gate_selftest.sh || fail G18
finish G18

printf '\n--- G18b position fixes routed BY the confidence metric (L.1.1 done-when) ---\n'
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=static_2p4 --seed=7 \
    --duration=600 --trace=false --relayedRanging=true --nTags=6 --fixRouting=true \
    --fixRoutingConfidence=true --outdir="$WORK/g18b" > "$WORK/g18b.log" 2>&1 \
    || gerror G18b "flag-on run exited non-zero"
python3 scripts/fix_routing_gate.py --require-confidence --require-round \
    --stdout "$WORK/g18b.log" "$WORK/g18b/fix_routing_static_2p4_seed7.csv" || fail G18b
finish G18b

# ---------------- G19: tier-1 TDoA produced, fused and billed (L.2.1, Physical sect 1.1)
# The energy model has billed tier 1 as a TDoA exchange -- one broadcast the gateways
# timestamp, a reply per gateway -- while the estimator used RSSI inversion alone.
# --tier1Tdoa builds the observable that bill describes: surveyed gateways stamp the
# broadcast on GPS-PPS time, the differences are solved as hyperbolae (Chan, Foy, the
# three-anchor closed form), and the fix is fused with its covariance beside the same
# cycle's RSSI ranges. It adds no frame and no charge.
#
# G19 runs the solver's unit suite (33 checks, its refusals among them), then the
# mechanism in a run, in both billing modes -- replies billed (--gatewayEdgeServer=false,
# pinned since that flag's default became true on 2026-09-29, or this run would silently
# become a second edge-server run and the reply half of the billing check would go
# unexercised) and the edge server's single downlink -- and reads the per-cycle log: OK
# solves on at least half the
# tier-1 fix cycles, every OK fix on an accepted cycle fused, every stamp on a billed
# frame, and the CSV recounted against the scenario's and the policy's own counters.
#
# Negative fixtures in scripts/tdoa_gate_selftest.sh, including the same run with the flag
# off, the flag on in an arm that never uses tier 1, and the first draft's own runaway
# fix (rule 6). All run; none alone is the gate.
printf '\n--- G19 tier-1 TDoA produced, fused and billed (L.2.1) ---\n'
mkdir -p "$WORK/g19" "$WORK/g19e"
./build/scratch/ns3.47-ca_tbl_tdoa_test-optimized || fail G19
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=static_868 --seed=7 \
    --duration=900 --trace=false --tier1Tdoa=true --gatewayEdgeServer=false \
    --outdir="$WORK/g19" > "$WORK/g19.log" 2>&1 || gerror G19 "flag-on run exited non-zero"
python3 scripts/tdoa_gate.py --stdout "$WORK/g19.log" \
    "$WORK/g19/tdoa_static_868_seed7.csv" || fail G19
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=static_868 --seed=7 \
    --duration=900 --trace=false --tier1Tdoa=true --gatewayEdgeServer=true \
    --outdir="$WORK/g19e" > "$WORK/g19e.log" 2>&1 || gerror G19 "edge-server run exited non-zero"
python3 scripts/tdoa_gate.py --stdout "$WORK/g19e.log" \
    "$WORK/g19e/tdoa_static_868_seed7.csv" || fail G19
bash scripts/tdoa_gate_selftest.sh || fail G19
finish G19

# ---------------- G20: NLOS scores produced, checked and fed to PCS (L.2.2, Physical 1.3/2.5)
# PCS term 3 has read a boolean tag since it was written (K.8: the tag fires on 75-78% of
# links). --nlosClassifier gives every ranged link the spec's tier-specific NLOS_score --
# a synthesised UWB CIR's leading edge against its peak, the 2.4 GHz ToF distance against
# the RSSI, the 868 MHz link's RSSI/SNR variability -- and scores each against the channel
# model's own LOS/NLOS draw. --pcsNlosClassifier makes term 3 mean(1 - NLOS_score).
#
# G20 runs the unit suite, then the same short run three ways. OFF and CLASSIFIER-ONLY
# must write byte-identical arm_summary.csv: the scores decide nothing until fed, and the
# CIR draws from its own stream. Both flag-on runs are read by the gate: the matrix is its
# rows, the rows honour their detector, one tier has every cell >= 5, the term varies, and
# it is fed on every scored cycle exactly when the feed is on.
#
# THE CIR CANNOT FILL ITS OWN MATRIX IN ANY SCENARIO RUN, and G20 does not pretend it can:
# no decoded UWB link is NLOS in the model (the UWB NLOS penalty exceeds UWB's margin, and
# at UWB distances the outdoor NLOS probability is ~0.1%). The matrix G20 requires full is
# the 868 one. Negative fixtures, including the flag off, the classifier-only run offered
# as a feed run, and a UWB-only run, are in scripts/nlos_classifier_gate_selftest.sh (rule 6).
printf '\n--- G20 NLOS scores produced, checked and fed to PCS (L.2.2) ---\n'
mkdir -p "$WORK/g20off" "$WORK/g20d" "$WORK/g20f"
./build/scratch/ns3.47-ca_tbl_nlos_test-optimized || fail G20
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=ca_tbl_full --seed=7 \
    --duration=900 --trace=false --outdir="$WORK/g20off" \
    > "$WORK/g20off.log" 2>&1 || gerror G20 "flag-off run exited non-zero"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=ca_tbl_full --seed=7 \
    --duration=900 --trace=false --nlosClassifier=true --outdir="$WORK/g20d" \
    > "$WORK/g20d.log" 2>&1 || gerror G20 "classifier-only run exited non-zero"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --arms=ca_tbl_full --seed=7 \
    --duration=900 --trace=false --nlosClassifier=true --pcsNlosClassifier=true \
    --outdir="$WORK/g20f" > "$WORK/g20f.log" 2>&1 || gerror G20 "feed run exited non-zero"
if cmp -s "$WORK/g20off/arm_summary.csv" "$WORK/g20d/arm_summary.csv"; then
    printf '  G20 classifier alone: arm_summary.csv byte-identical to the flag off\n'
else
    printf '  G20 classifier alone CHANGED arm_summary.csv -- it must decide nothing unfed\n'
    fail G20
fi
python3 scripts/nlos_classifier_gate.py --forbid-fed --stdout "$WORK/g20d.log" \
    "$WORK/g20d/nlos_links_ca_tbl_full_seed7.csv" \
    "$WORK/g20d/nlos_summary_ca_tbl_full_seed7.csv" || fail G20
python3 scripts/nlos_classifier_gate.py --require-fed --stdout "$WORK/g20f.log" \
    "$WORK/g20f/nlos_links_ca_tbl_full_seed7.csv" \
    "$WORK/g20f/nlos_summary_ca_tbl_full_seed7.csv" || fail G20
bash scripts/nlos_classifier_gate_selftest.sh || fail G20
finish G20

# ---------------- G20b: --uwbNlosModel=ieee802154a is report/PREREG_UWB_NLOS.md sect 2 (M.2)
# The registered model: the UWB LOS/NLOS state from the 3GPP InF-SL law, and on an NLOS
# draw the IEEE 802.15.4a NLOS-minus-LOS path loss, deterministic in distance. The
# formula on EVERY evaluation, decoded or lost, is checked by the unit suite G20 has just
# run ("engine, ieee802154a"). This gate checks the scenario: in a short legacy-topology
# UWB run with the model on, the NLOS share of polled UWB links is far above anything the
# legacy model can produce (so the flag reaches the engine through the config macro), every
# decoded NLOS row carries dPL(distM) to 1e-6 dB and every LOS row 0 (the registration's P4).
# Its configuration is deliberately NOT one of the registered cells. The default stays
# legacy, whatever the registered runs show; G2-G6's null behaviour covers that.
#
# Negative fixtures in scripts/uwb_nlos_model_gate_selftest.sh, including the same run with
# the model off (rule 6).
printf '\n--- G20b UWB NLOS model is the registered one (M.2) ---\n'
mkdir -p "$WORK/g20b"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --topology=1 --arms=static_uwb \
    --envFacility=0 --vegFacility=0 --uwbTriad=1 --nlosClassifier=true --duration=600 \
    --trace=false --seed=101 --uwbNlosModel=ieee802154a --outdir="$WORK/g20b" \
    > "$WORK/g20b.log" 2>&1 || gerror G20b "model-on run exited non-zero"
python3 scripts/uwb_nlos_model_gate.py "$WORK/g20b/nlos_links_static_uwb_seed101.csv" \
    "$WORK/g20b/nlos_summary_static_uwb_seed101.csv" || fail G20b
bash scripts/uwb_nlos_model_gate_selftest.sh || fail G20b
finish G20b

# ---------------- G21: the estimator-location default moves energy and nothing else (L.2.3)
# --gatewayEdgeServer became TRUE by default on 2026-09-29 on the evidence that it changes
# what the node is billed and not what the system does (B3 C6: seven accuracy columns
# byte-identical on 20/20 seeds). This keeps that true. It reads two runs the suite has
# already made, at the same seed and duration from the same binary: G3's, at defaults, and
# G6's, with --gatewayEdgeServer=false (arm_summary.csv does not depend on --trace). Every
# non-energy column must match, tx_/cad_/sleep_ included; every row with a fix must differ
# in totalJ, and every row without one must not; an unused tier must not be charged.
#
# AND WHICH RADIO THE DOWNLINK IS BILLED ON (TECH_DEBT M.10, 2026-09-30). Since then it is
# billed on the tier the fix came from, so a hybrid arm's floor-solved fix is an 868 MHz
# downlink rather than one on the active tier. One more run, the same seed and duration
# at --edgeDownlinkTier=active (the old bill), is compared with G3's: only energy may
# move, only as a transfer onto 868 MHz from the active tier, only where 868 MHz
# transmitted, and at least one row must move -- so a reverted default goes red here.
#
# Negative fixtures in scripts/edge_default_gate_selftest.sh, built from a fresh real
# triple, including the node-side run offered as both sides -- the edge path dead -- and
# the active-tier run offered as the defaults -- the downlink default reverted (rule 6).
printf '\n--- G21 the edge-server default moves energy and nothing else (L.2.3, M.10) ---\n'
mkdir -p "$WORK/g21_active"
./build/scratch/ns3.47-ca_tbl_causal_sim-optimized --seed="$SEED" --duration="$DUR" \
    --trace=false --edgeDownlinkTier=active --outdir="$WORK/g21_active" \
    > "$WORK/g21_active.log" 2>&1 || gerror G21 "active-tier run exited non-zero"
if [ ! -s "$WORK/causal/arm_summary.csv" ] || [ ! -s "$WORK/g6_nodeside/arm_summary.csv" ] \
   || [ ! -s "$WORK/g21_active/arm_summary.csv" ]; then
    gerror G21 "G3's, G6's or the active-tier run produced no arm_summary -- nothing to compare"
else
    python3 scripts/edge_default_gate.py "$WORK/causal/arm_summary.csv" \
        "$WORK/g6_nodeside/arm_summary.csv" \
        --active "$WORK/g21_active/arm_summary.csv" || fail G21
fi
bash scripts/edge_default_gate_selftest.sh || fail G21
finish G21

# ---------------- G28: the spec's calibrated PCS is expressible and reaches the policy (DC-6)
# The spec's PCS is w1*t1 + w2*t2 + w3*t3 with weights AND thresholds calibrated by
# leave-one-out (Physical 2.5). Until 2026-09-30 neither could be given: the thresholds
# had no flag and a weight of 0 -- LOOCV's answer is (3, 0, 0) -- was silently the default.
# 18 short runs, read by scripts/pcs_calibrated_gate.py: --pcsForm=calibrated at weights
# (1, 1, 1) and the legacy thresholds must reproduce --pcsForm=legacy byte-for-byte, trace
# included; each of the three observable thresholds, moved alone, must move the decision
# it owns; --pcsW2=0 must remove exactly the geometry term from every scored cycle; what
# was resolved must sit in each flag's own tier slot; and a missing value, an inverted
# pair (explicit or resolved against a built-in) and the 868 MHz down threshold, which
# decides nothing, are refused. The UWB thresholds' EFFECT is not checked, and the gate
# says why: no regime this build has delivers a UWB fix.
#
# Negative fixtures in scripts/pcs_calibrated_gate_selftest.sh, built from these runs,
# including --pcsW2=0 ignored (the tree before this gate), a threshold that reaches
# nothing, two tiers' slots swapped, and an inverted pair accepted (rule 6).
printf '\n--- G28 the calibrated PCS is expressible and reaches the policy (DC-6) ---\n'
bash scripts/pcs_calibrated_gate.sh "$WORK/g28" || fail G28
bash scripts/pcs_calibrated_gate_selftest.sh "$WORK/g28" || fail G28
finish G28

# ---------------- G29: a SUSPECT fix is downweighted, not rejected (DC-7, Physical 2.6)
# The spec flags a suspect fix, forbids it alone to justify a de-escalation, and has it
# "downweight[ed] in PCS regardless of raw trace(Sigma)". The default rejects it. Under
# --suspectRecovery=downweight it is fused at R x --suspectInflateFactor and its PCS is
# scaled by --suspectPcsFactor. G29 runs the integrity check's unit suite (21 checks, DC-8's included),
# then six runs at NC8's configuration, read by scripts/suspect_downweight_gate.py.
# Not one suspect fix is rejected, and every one is counted. At inflate 1 and factor 1,
# downweight IS bounded with N = 1, differing in the trace's `rejected` column only. The
# PCS factor alone moves pcs, only on suspect cycles, by exactly x 0.5. The inflate
# factor alone leaves a larger trace(P) at the first suspect cycle. The factor is refused
# where it would do nothing.
#
# Negative fixtures in scripts/suspect_downweight_gate_selftest.sh, built from these
# runs, including the default's run offered as the downweight run -- the tree before DC-7
# -- and each factor not applied (rule 6).
printf '\n--- G29 a SUSPECT fix is downweighted, not rejected (DC-7) ---\n'
./build/scratch/ns3.47-ca_tbl_integrity_test-optimized || fail G29
bash scripts/suspect_downweight_gate.sh "$WORK/g29" || fail G29
bash scripts/suspect_downweight_gate_selftest.sh "$WORK/g29" || fail G29
finish G29

# ---------------- G30: the integrity check's eligibility is read from the NLOS score (DC-8)
# The spec calls a fix SUSPECT on Mahalanobis disagreement "AND NLOS_score is LOW"
# (Physical 2.6). The default reads "every link tagged LOS", and under the default tag that
# set is empty -- the control below evaluates ~300 fixes at seed 7 and finds 0 all-LOS, so
# the check can never fire (TECH_DEBT I.1). --integrityNlosFromScore reads the mean score
# of the fix set's scored links. G29 has already run the unit suite, whose DC-8 section
# checks the rule itself. Three runs, read by scripts/integrity_score_gate.py:
#   - the policy's own record of each evaluated fix (integrity_*) is recounted from the
#     scorer's nlos_links_* rows -- the fix set, its scored links, their mean;
#   - every verdict follows the rule at the threshold the run was given (0.5 and 0.1);
#   - the trace, arm_summary and stdout agree with the record;
#   - only the checking arm writes it;
#   - the flag without the classifier is refused.
#
# Negative fixtures in scripts/integrity_score_gate_selftest.sh, built from these runs,
# including the control offered as the flag run (the tree before DC-8) and the 0.1 run's
# verdicts taken at 0.5 (a threshold that does not arrive) (rule 6).
printf '\n--- G30 the integrity check reads the NLOS score (DC-8) ---\n'
bash scripts/integrity_score_gate.sh "$WORK/g30" || fail G30
bash scripts/integrity_score_gate_selftest.sh "$WORK/g30" || fail G30
finish G30

# ---------------- G31: table entries carry the producer's velocity (DC-10, Physical 2.1)
# The spec's entry carries a velocity estimate. The wire format billed the two fields,
# and every producer published 0, 0. Under --entryVelocity:
#   - a field node publishes its EKF velocity;
#   - a finder publishes its GNSS velocity, the displacement over the time since its last
#     publication;
#   - a gateway publishes 0.
# Two pairs of runs, flag off and on, read by scripts/entry_velocity_gate.py: the NC2
# searcher regime, where entries travel by digest, and the NC4 relay regime, where peers
# publish too. Nothing reads the velocity yet, so the flag must move no other output, byte
# for byte. Every producer's read-back publication must equal what it was handed. Each
# finder's is recounted from its own published displacement. Every held entry must carry
# the velocity published under its sequence number. Gateways must carry 0.
#
# Negative fixtures in scripts/entry_velocity_gate_selftest.sh, built from these runs,
# including every velocity 0 (the tree before DC-10), a trace that moved when the flag
# came on, and a velocity changed in transit (rule 6).
printf '\n--- G31 table entries carry the producer velocity (DC-10) ---\n'
bash scripts/entry_velocity_gate.sh "$WORK/g31" || fail G31
bash scripts/entry_velocity_gate_selftest.sh "$WORK/g31" || fail G31
finish G31

# ---------------- G32: each tier's identity-query driver sends on its own radio (NW-3)
# Every tier's C3 query driver was bound to the first anchor MAC -- gateway 101's 868 MHz
# radio -- so a "2.4 GHz" query went out with 868 MHz's SF and bandwidth (TECH_DEBT L.2).
# --queryTierBinding=per-tier binds each to that tier's radio; given explicitly, either value
# prints the binding. Three runs in NC5's query regime, read by
# scripts/query_binding_gate.py:
#   - explicit first is the default, byte for byte;
#   - under first, the bound MAC's airtime decomposes EXACTLY into 868 MHz and UWB frame
#     times -- the defect, observed;
#   - under per-tier, each driver is on its tier's radio at that tier's time on air,
#     recomputed from the Semtech and 802.15.4z formulas;
#   - the flag without queries is refused.
#
# Negative fixtures in scripts/query_binding_gate_selftest.sh, built from these runs,
# including per-tier binding nothing (the tree before NW-3) and a 2.4 GHz driver billed at
# 868 MHz airtime (rule 6).
printf '\n--- G32 each query driver sends on its own tier radio (NW-3) ---\n'
bash scripts/query_binding_gate.sh "$WORK/g32" || fail G32
bash scripts/query_binding_gate_selftest.sh "$WORK/g32" || fail G32
finish G32

# ---------------- G33: the escalation handshake as MAC sect 8 specifies it (MC-1)
# By default an ACK clears its receiver's OLDEST pending frame, an anchor ACKs a request
# before arbitrating (so a denial is never retried), the pre-emption send carries no terms,
# the others carry the previous cycle's, and de-escalations are signalled too.
# --handshakeFixes fixes all five. Three runs in NC9's regime with arbitration and two peer
# tags, read by scripts/handshake_fixes_gate.py:
#   - --handshakeFixes=false is the default, byte for byte;
#   - the default's bare ACKs and off-UWB requests, observed;
#   - under the flag: every request says target=2 and sits on an escalation into UWB; every
#     ACK names a GRANT/RESPONSE; every GRANT names a request and says granted or denied;
#     denials are retried; the terms are this cycle's, recomputed from the trace;
#   - the flag without handshake frames is refused.
#
# Negative fixtures in scripts/handshake_fixes_gate_selftest.sh, built from these runs
# (rule 6). The MAC cases (ACK by id, deny then retry) are in ca_tbl_packet_validator [7].
printf '\n--- G33 the escalation handshake as MAC sect 8 specifies it (MC-1) ---\n'
bash scripts/handshake_fixes_gate.sh "$WORK/g33" || fail G33
bash scripts/handshake_fixes_gate_selftest.sh "$WORK/g33" || fail G33
finish G33

# ---------------- G34: the spec's triggered update and last gasp (MC-2)
# By default the only TRIGGERED_UPDATE is StartHandshake's RECEDING push and nothing counts
# it (TECH_DEBT M.9). --triggeredUpdates adds a large-correction push and a last gasp for
# the measured node. Three runs at seed 7 with a 3 J battery, read by
# scripts/triggered_updates_gate.py:
#   - --triggeredUpdates=false is the default, byte for byte;
#   - each large correction agrees with the trace (estimate, threshold, active tier);
#   - every reason-coded frame follows its trigger; the last gasp is the last frame the
#     node originated; the stdout counts equal the CSV's;
#   - --triggeredUpdateK without the flag is refused.
#
# Negative fixtures in scripts/triggered_updates_gate_selftest.sh, built from these runs
# (rule 6). The MAC cases are in ca_tbl_packet_validator [8].
printf '\n--- G34 the spec triggered update and last gasp (MC-2) ---\n'
bash scripts/triggered_updates_gate.sh "$WORK/g34" || fail G34
bash scripts/triggered_updates_gate_selftest.sh "$WORK/g34" || fail G34
finish G34

# ---------------- G35: the uplink of a tier-2/3 range to the gateway estimator (SY-1)
# With the estimator on the gateways (the default), a range measured by two-way time of
# flight is left at the node and the frame that carries it up was never billed (TECH_DEBT
# L.2.3). --edgeUplinkRanges bills it. Three runs of all six arms (seed 7, 900 s), read by
# scripts/edge_uplink_gate.py:
#   - --edgeUplinkRanges=false is the default, byte for byte;
#   - only energy moves: every non-energy summary column and every trace column but cumJ
#     is byte-identical; tier-2/3 tx_/airtime_ only rise; a silent tier is never charged;
#   - static_2p4 is billed; the extra joules per extra second are one TX power per radio;
#     the stdout airtime equals the bill;
#   - the flag with the estimator on the node is refused.
#
# Negative fixtures in scripts/edge_uplink_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G35 the uplink of a tier-2/3 range to the gateways is billed (SY-1) ---\n'
bash scripts/edge_uplink_gate.sh "$WORK/g35" || fail G35
bash scripts/edge_uplink_gate_selftest.sh "$WORK/g35" || fail G35
finish G35

# ---------------- G36: tier-1 and tier-2 SF and bandwidth from the CLI (SY-3)
# Physical 1.1 makes SF7-SF12 and 125/250/500 kHz configurable; phy[] was hard-coded.
# --sf868/--bw868/--sf2p4/--bw2p4 replace it when given, and a non-default bandwidth
# shifts the engine's sensitivity table by 10 log10(BW/BW0). Four runs (seed 7, 600 s),
# read by scripts/phy_flags_gate.py:
#   - the four flags at their defaults are the default, byte for byte;
#   - the SY-3 PHY line's offset and time on air, recomputed;
#   - every arm's engine sensitivity is the table entry plus the offset;
#   - static_868's airtime is cycles x ToA at the run's SF/BW, and static_2p4's a whole
#     number of frames;
#   - out-of-range values are refused.
#
# Negative fixtures in scripts/phy_flags_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G36 tier-1 and tier-2 SF and bandwidth from the CLI (SY-3) ---\n'
bash scripts/phy_flags_gate.sh "$WORK/g36" || fail G36
bash scripts/phy_flags_gate_selftest.sh "$WORK/g36" || fail G36
finish G36

# ---------------- G37: the transmit-power-drop and antenna-loss fault classes (SY-5)
# The docx's evaluation induces cold-soaked batteries and detuned or covered antennas;
# only range bias, silence and depletion existed. --injectTxPowerDropDb and
# --injectAntennaLossDb lower the measured node's link budget over the seeded
# --injectBiasFraction window. Four runs (seed 7, 900 s), read by
# scripts/link_fault_gate.py:
#   - magnitudes of 0 are no fault, byte for byte;
#   - the window is the seeded one, and the fault acts in it and not before;
#   - the tier-1 skew factor is 10^(dB/(10 n)), applied on > 0 links;
#   - the drop is transmit-only, the antenna loss reciprocal;
#   - a magnitude without its window, or a negative one, is refused.
#
# Negative fixtures in scripts/link_fault_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G37 the transmit-power-drop and antenna-loss fault classes (SY-5) ---\n'
bash scripts/link_fault_gate.sh "$WORK/g37" || fail G37
bash scripts/link_fault_gate_selftest.sh "$WORK/g37" || fail G37
finish G37

# ---------------- G38: gateway placement shapes (MS-2)
# GEO-01 compares gateway shapes the scenario could not build: perimeter, cluster, star,
# L-shape and an optimiser's file. --gwLayout builds them, in every tier list, ids 101+.
# Short runs at boxHalf 5000 with 5 gateways, read by scripts/gw_layout_gate.py:
#   - --gwLayout=legacy is the default, byte for byte;
#   - every shape's coordinates recomputed from its documented construction, camp
#     included (base camp, or the west midpoint);
#   - the deployment the run used has those gateways in all three tier lists;
#   - a file layout is its rows, clamped to the box;
#   - four refusals.
#
# Negative fixtures in scripts/gw_layout_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G38 gateway placement shapes (MS-2) ---\n'
bash scripts/gw_layout_gate.sh "$WORK/g38" || fail G38
bash scripts/gw_layout_gate_selftest.sh "$WORK/g38" || fail G38
finish G38

# ---------------- G39: Cases A/B solved inside Step(), after the prediction (DC-11)
# --sparseCaseA solves before Step() against the previous posterior, and Step() then counts
# the cycle a no-fix (and, with relays, updates on the same pair again). --sparseInStep
# solves after Predict() on the final set. NC3's regime four ways and NC4's relayed one,
# read by scripts/sparse_in_step_gate.py:
#   - --sparseInStep=false is the default, byte for byte;
#   - the old path's solved cycles recorded as no-fixes, observed;
#   - every accepted solve is one position fuse and zero range updates, a fix in the trace,
#     no demotion; the propagated prior, not the previous posterior; the census complete;
#   - relays completing a two-range set take the full path, never both;
#   - --sparseCaseA with --sparseInStep is refused.
#
# Negative fixtures in scripts/sparse_in_step_gate_selftest.sh, built from these runs
# (rule 6). The policy cases are in ca_tbl_sparse_anchor_test (G-less unit suite).
printf '\n--- G39 Cases A/B solved inside Step(), after the prediction (DC-11) ---\n'
bash scripts/sparse_in_step_gate.sh "$WORK/g39" || fail G39
bash scripts/sparse_in_step_gate_selftest.sh "$WORK/g39" || fail G39
finish G39

# ---------------- G40: the prediction takes a synthetic-IMU control input (DC-1)
# Physical 2.2 predicts with an IMU control input; the filter was constant velocity.
# --imuPredict drives PredictWithControl from a dead-reckoning error model whose covariance
# is the ACCUMULATED error since the last fused fix. NC3's regime, read by
# scripts/imu_predict_gate.py:
#   - --imuPredict=false is the default, byte for byte;
#   - every coasted cycle moved by exactly u;
#   - every residual and covariance is the stated model, recomputed with the cited constants;
#   - Q_u is the PSD increment of the accumulation, which resets exactly on a fused fix;
#   - NEES across 20 seeds inside the chi^2 band (one sample per seed: the errors are per run).
#
# Negative fixtures in scripts/imu_predict_gate_selftest.sh, built from these runs (rule 6),
# among them an independent per-step Q, which fails NEES. The model's unit cases are in
# ca_tbl_imu_test.
printf '\n--- G40 the prediction takes a synthetic-IMU control input (DC-1) ---\n'
bash scripts/imu_predict_gate.sh "$WORK/g40" || fail G40
bash scripts/imu_predict_gate_selftest.sh "$WORK/g40" || fail G40
finish G40

# ---------------- G41: Case D, a single range on the propagated state (DC-4)
# Step() discarded a single range and coasted, counting it toward demotion; Physical 2.4D
# applies it as a constraint on the IMU-propagated state. --caseD does, behind a NIS guard,
# and the cycle reaches the escalation decision. NC3's regime with --sparseInStep and
# --imuPredict, read by scripts/case_d_gate.py:
#   - --caseD=false is the flag absent, byte for byte;
#   - a range went in exactly when its NIS passed 6.63;
#   - every Case D cycle is a one-range non-fix IMU-predicted cycle that did not demote;
#   - every one reached the decision (PCS computed), and some wanted to escalate;
#   - the stdout counts equal the CSV's; one refusal and one warning.
#
# Negative fixtures in scripts/case_d_gate_selftest.sh, built from these runs (rule 6). The
# policy cases are in ca_tbl_sparse_anchor_test.
printf '\n--- G41 Case D, a single range on the propagated state (DC-4) ---\n'
bash scripts/case_d_gate.sh "$WORK/g41" || fail G41
bash scripts/case_d_gate_selftest.sh "$WORK/g41" || fail G41
finish G41

# ---------------- G42: Case B resolves against the IMU-propagated prior (DC-2)
# Physical 2.4 resolves Case B's orientation by IMU heading; the code chose with the prior,
# a recorded deviation. Under --imuPredict --sparseInStep the prior IS the last posterior +
# the IMU's u_k. NC3's regime with four finders, seeds 1-4, with and without --imuPredict,
# read by scripts/case_b_imu_gate.py:
#   - every solve labelled by its prior (IMU / constant-velocity);
#   - Case B occurs under --imuPredict;
#   - every prior there is the previous posterior + u, recounted from the imu_ file.
#
# Negative fixtures in scripts/case_b_imu_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G42 Case B resolves against the IMU-propagated prior (DC-2) ---\n'
bash scripts/case_b_imu_gate.sh "$WORK/g42" || fail G42
bash scripts/case_b_imu_gate_selftest.sh "$WORK/g42" || fail G42
finish G42

# ---------------- G43: held entries carried forward before use (DC-13)
# A held finder entry was used where it was reported, inflated isotropically by walk
# speed x age. --entryPrediction (with --entryVelocity) uses x + v age and a source-type Q.
# NC9's regime with pseudo-anchor finders and digests, read by
# scripts/entry_prediction_gate.py:
#   - --entryPrediction=false is the flag absent, byte for byte;
#   - every substitution is x0 + v age with (0.5 age)^2, recomputed; moving entries move;
#   - every substituted entry is one node 1 held (DC-10's entries_ record);
#   - the stdout counts equal the CSV's; the flag without --entryVelocity is refused.
#
# Negative fixtures in scripts/entry_prediction_gate_selftest.sh, built from these runs.
printf '\n--- G43 held entries carried forward before use (DC-13) ---\n'
bash scripts/entry_prediction_gate.sh "$WORK/g43" || fail G43
bash scripts/entry_prediction_gate_selftest.sh "$WORK/g43" || fail G43
finish G43

# ---------------- G44: the IMU witness against the raw radio fix (DC-9)
# --imuCrossCheck compared the diverging SHS track with the EKF estimate. Under
# --imuWitnessSource=model the synthetic IMU track is compared with the cycle's raw fix --
# not the estimate, which already contains u -- and the counters are split. NC9's regime,
# read by scripts/imu_witness_gate.py:
#   - --imuWitnessSource=shs is the default witness, byte for byte;
#   - the track is the anchor + u; disagreement and tolerance recomputed; the raw fix is not
#     the estimate;
#   - evaluations, refusals and absorbed refusals consistent, none absorbed with the
#     evidence gate off; two refusals.
#
# Negative fixtures in scripts/imu_witness_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G44 the IMU witness against the raw radio fix (DC-9) ---\n'
bash scripts/imu_witness_gate.sh "$WORK/g44" || fail G44
bash scripts/imu_witness_gate_selftest.sh "$WORK/g44" || fail G44
finish G44

# ---------------- G45: real mesh links (NW-0)
# The PHY provider linked only field nodes to anchors, so the "mesh" was a star with anchor
# reflection. --meshLinks=all links every registered pair on a shared tier, makes DISCOVERY
# one-hop, polls anchors only, sleeps the node's idle radios and bills its relays. NC9's
# regime with peers, handshakes and per-tier identity queries, read by
# scripts/mesh_links_gate.py:
#   - --meshLinks=star is the default, byte for byte;
#   - finder->gateway, gateway->gateway and tag->tag frames delivered under all, none under
#     star; no DISCOVERY relayed under all;
#   - nothing received or relayed at the node on a sleeping radio; floods terminate;
#   - the node's relays billed; the poll guard fired; one refusal.
#
# Negative fixtures in scripts/mesh_links_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G45 real mesh links (NW-0) ---\n'
bash scripts/mesh_links_gate.sh "$WORK/g45" || fail G45
bash scripts/mesh_links_gate_selftest.sh "$WORK/g45" || fail G45
finish G45

# ---------------- G46: every field node is a measured subject (MS-1)
# Only tag 0 ran the pipeline; the other tags were protocol peers or fixed-tier relays, and
# PeerRequestDriver sent constant requests in their name. --measuredSubjects=N runs the core
# of tag 0's cycle for tags 2..N on their own accounts, each in its own slot of a round.
# NC9's regime with five tags, frames and arbitration, read by scripts/subjects_gate.py:
#   - --measuredSubjects=1 writes nothing new;
#   - subject_summary.csv has N x arms x seeds rows; subject 1's row is arm_summary's;
#   - steps, policy cycles and trace rows all equal duration/dt per subject (a relay that is
#     a subject is stepped once); fixes, cycles, escalations and RMSE recounted from traces;
#   - sect 6 per subject: an unused tier is charged for sleep only;
#   - subjects send their own requests; files digested; two refusals and a warning.
#
# Negative fixtures in scripts/subjects_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G46 every field node is a measured subject (MS-1) ---\n'
bash scripts/subjects_gate.sh "$WORK/g46" || fail G46
bash scripts/subjects_gate_selftest.sh "$WORK/g46" || fail G46
finish G46

# ---------------- G47: finders search for specific people (MS-1 finder tasking)
# Every finder steered on tag 0's entry, so with five subjects four were never searched
# for. --finderTasking=roundrobin tasks finder k to subject (k mod N) + 1 and spreads each
# group over its subject's ellipse. G43's converging-finder regime with five tags, read by
# scripts/finder_tasking_gate.py:
#   - --finderTasking=tag0 is the default, byte for byte;
#   - every finder-cycle names the right subject, and a converging finder's entry is that
#     subject's own published estimate (recomputed from its trace), never tag 0's;
#   - the goal is the entry plus the within-group spread; one row per finder-cycle;
#   - four refusals.
#
# Negative fixtures in scripts/finder_tasking_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G47 finders search for specific people (MS-1 finder tasking) ---\n'
bash scripts/finder_tasking_gate.sh "$WORK/g47" || fail G47
bash scripts/finder_tasking_gate_selftest.sh "$WORK/g47" || fail G47
finish G47

# ---------------- G48: the reverse path really exists (NW-8)
# The MAC was never told who transmitted a frame, so --reversePath cached a QUERY's
# originator and sent the RESPONSE one hop to it on hit and miss alike. --reversePathHop
# caches the previous hop, unicasts the RESPONSE hop by hop, floods on a miss and absorbs
# retransmitted copies. G32's query regime under --meshLinks=all with the event log, read
# by scripts/reverse_path_gate.py:
#   - every unicast hop goes to the sender's previous hop, recomputed from QUERY rows;
#   - forwarded, delivered and duplicates recounted per (query, answerer);
#   - paths of more than one hop exist; --reversePath alone is unchanged; two refusals.
#
# Negative fixtures in scripts/reverse_path_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G48 the reverse path really exists (NW-8) ---\n'
bash scripts/reverse_path_gate.sh "$WORK/g48" || fail G48
bash scripts/reverse_path_gate_selftest.sh "$WORK/g48" || fail G48
finish G48

# ---------------- G49: a UWB escalation commits only on a confirmed grant (NW-7)
# The tier changed inside Step() and nothing at the node read ESC_GRANT, so a node could run
# on UWB with no anchor's grant. --grantGatedUwb makes the escalation a pending request
# committed by a delivered GRANT(granted). G33's handshake regime with the event log, read
# by scripts/grant_gated_gate.py:
#   - every UWB entry of every subject has a confirm in the slice before it, matched to a
#     delivered GRANT frame; requests are exactly the trace's pending cycles;
#   - no healthy demotion or escalation while pending; counts recounted; static arms exempt;
#   - without the flag some UWB entries have no grant at all; a refusal.
#
# Negative fixtures in scripts/grant_gated_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G49 a UWB escalation commits only on a confirmed grant (NW-7) ---\n'
bash scripts/grant_gated_gate.sh "$WORK/g49" || fail G49
bash scripts/grant_gated_gate_selftest.sh "$WORK/g49" || fail G49
finish G49

# ---------------- G50: QUERY and RESPONSE carry what the spec says (NW-9)
# A QUERY carried one manifest, a RESPONSE no entry and no query id, nothing at the
# requester handled it, and an answering target still rebroadcast. --queryV2 answers every
# listed manifest with the entry and relays only what is left. G32's query regime under mesh
# links and the reverse path, five subjects, a five-manifest batch, read by
# scripts/query_v2_gate.py:
#   - without the flag nothing v2 is written or carried;
#   - every answer is the named subject's own published state, recomputed from its trace;
#   - answered + relayed manifests partition each received list; relay iff something left;
#   - the NW-9 line recounted; digests; three refusals.
#
# Negative fixtures in scripts/query_v2_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G50 QUERY and RESPONSE carry what the spec says (NW-9) ---\n'
bash scripts/query_v2_gate.sh "$WORK/g50" || fail G50
bash scripts/query_v2_gate_selftest.sh "$WORK/g50" || fail G50
finish G50

# ---------------- G51: query-triggered escalation and arbitration as specified (NW-4 + NW-5)
# No path led from a QUERY to escalation, and the C4 arbiter scored the battery spent, a
# constant T_query, forgot denials, let only gateways arbitrate and took a 2.4 GHz request
# as UWB reach. The five-subject regime with URGENT v2 queries, --grantGatedUwb and the
# event log, 1 200 s, read by scripts/arbitration_v2_gate.py:
#   - every score recomputed; every grant from the queue the argmax of its cycle;
#   - UWB-reach evidence behind every grant and queueing, none behind a refusal;
#   - grants from the queue, one committed at its subject; finders arbitrate;
#   - URGENT queries latched, hook escalations, requests carrying is_query_triggered;
#   - the NW-5 line recounted; the C4 control writes nothing; three refusals.
#
# Negative fixtures in scripts/arbitration_v2_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G51 query-triggered escalation and arbitration as specified (NW-4 + NW-5) ---\n'
bash scripts/arbitration_v2_gate.sh "$WORK/g51" || fail G51
bash scripts/arbitration_v2_gate_selftest.sh "$WORK/g51" || fail G51
finish G51

# ---------------- G52: anchors gossip their queue as well as their grants (NW-6)
# GRANT_GOSSIP carried grants only, so two arbiters could hold the same request in their
# queues and each grant it. --gossipQueue gossips the queue and extends the lower-id
# tie-break to it; finders gossip over the mesh. G51's regime at seed 1, 1 800 s, with grant
# gossip and mesh links, read by scripts/queue_gossip_gate.py:
#   - queue items gossiped and heard by arbiters, finders among the senders;
#   - every yield had a higher-id holder; a yielder never grants the request after;
#   - the NW-6 line recounted; grants-only gossip carries no queue; a refusal.
#
# Negative fixtures in scripts/queue_gossip_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G52 anchors gossip their queue as well as their grants (NW-6) ---\n'
bash scripts/queue_gossip_gate.sh "$WORK/g52" || fail G52
bash scripts/queue_gossip_gate_selftest.sh "$WORK/g52" || fail G52
finish G52

# ---------------- G53: hop provenance reaches the decision and the RESULT (NW-1, steps 1-2)
# The measured tag's Step() was passed a literal 0 and the RESULT said 0, though C5 knew each
# relayed range's depth. --hopProvenance passes the fused set's deepest leg and carries it
# as hop_count_at_fix (hopWeight stays 0). G17's relay-chain regime, static_2p4 and
# ca_tbl_full, read by scripts/hop_provenance_gate.py:
#   - every cycle's depth and relayed count recounted from relay_chain_*'s admitted tag legs;
#   - fused fixes carry depths 1 and 2; the NW-1 line equals the log; the control; a refusal.
#
# Negative fixtures in scripts/hop_provenance_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G53 hop provenance reaches the decision and the RESULT (NW-1) ---\n'
bash scripts/hop_provenance_gate.sh "$WORK/g53" || fail G53
bash scripts/hop_provenance_gate_selftest.sh "$WORK/g53" || fail G53
finish G53

# ---------------- G54: the base station's session is fed by delivered RESPONSEs (TA-1a)
# The session layer was opened by the measured tag for itself and fed its own EKF every
# cycle. --sessionOverMesh opens the base station's session (requester 0) over what its
# queries ask, fed only by RESPONSEs delivered to a gateway. G50's regime with
# --sessionLayer, read by scripts/session_gate.py:
#   - every result is a gateway delivery, once per answer, and every delivery is fed;
#   - each RESULT is the delivered entry; the state chain holds and leaves SEARCHING on
#     an answer; time-to-first-fix is the first delivered result; the control; refusals.
#
# Negative fixtures in scripts/session_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G54 the base station session is fed by delivered RESPONSEs (TA-1a) ---\n'
bash scripts/session_gate.sh "$WORK/g54" || fail G54
bash scripts/session_gate_selftest.sh "$WORK/g54" || fail G54
finish G54

# ---------------- G55: LOCATED_PRECISE on a confirmed UWB grant (TA-3), batch spread (TA-4)
# The session went precise on any result from a UWB fix. --sessionPreciseOnGrant makes it
# precise on a delivered entry naming a confirmed grant (NW-7), and the TA-1 line reports
# the batch's precision spread. G49's five-subject regime with v2 batch queries, mesh links
# and the base station's session, 1 200 s, read by scripts/precise_gate.py:
#   - every first-precise time is the first granted result, and PRECISE is entered on one;
#   - no target stamped precise by an ungranted UWB fix; the spread is max - min;
#   - without the flag the default rule holds; a refusal.
#
# Negative fixtures in scripts/precise_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G55 LOCATED_PRECISE on a confirmed UWB grant (TA-3, TA-4) ---\n'
bash scripts/precise_gate.sh "$WORK/g55" || fail G55
bash scripts/precise_gate_selftest.sh "$WORK/g55" || fail G55
finish G55

# ---------------- G56: every finder runs its own search (TA-1b)
# Only the base station searched. --finderSessions gives each finder its own session for its
# round-robin subject, fed only by the answers that reach it over the reverse path, and
# cancels it once the finder is within --finderCancelM of its target. G54's regime with
# finders tasked round-robin, plus G47's converging regime for the cancel, read by
# scripts/finder_session_gate.py:
#   - every finder result is an answer that reached that finder, once; every one is fed;
#   - finders search for their assigned subjects and leave SEARCHING on an answer;
#   - cancels within the distance close the session for good (and do occur at 30 m);
#   - lines recounted; the control; a refusal.
#
# Negative fixtures in scripts/finder_session_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G56 every finder runs its own search (TA-1b) ---\n'
bash scripts/finder_session_gate.sh "$WORK/g56" || fail G56
bash scripts/finder_session_gate_selftest.sh "$WORK/g56" || fail G56
finish G56

# ---------------- G57: the requester drives escalation (TA-2)
# Only a node's own PCS asked for UWB. --requesterEscalation makes the base station submit an
# escalation request for a target whose delivered answer has a low PCS, routed to the arbiter
# the target's own entry names as in UWB reach (never the nearest gateway), scored there with
# query_triggered set; the on-behalf GRANT is taken by the target as its escalation. G47's
# converging regime, read by scripts/reqesc_gate.py:
#   - every request follows the rule (a clean low-PCS answer, one per slot hold);
#   - every request sent went to the arbiter the target named, which had reach evidence;
#   - the arbiter scored each as logged; delivered grants accepted, then UWB the next cycle;
#   - the TA-2 line recounted; the control; a refusal.
#
# Negative fixtures in scripts/reqesc_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G57 the requester drives escalation (TA-2) ---\n'
bash scripts/reqesc_gate.sh "$WORK/g57" || fail G57
bash scripts/reqesc_gate_selftest.sh "$WORK/g57" || fail G57
finish G57

# ---------------- G58: per-hop variance and NLOS enter a relayed range sigma (NW-1 step 3)
# C5 composed sigma_eff from the engine's sigma and the relay's covariance alone.
# --hopVarianceTerms adds each leg's RSSI/SNR variability, converted to range by the tier's
# path-loss slope, and inflates a leg the tier's NLOS score calls NLOS. G53's relayed regime
# with the NLOS classifier, read by scripts/hop_variance_gate.py:
#   - every decision row carries the leg's readings and terms;
#   - the variability, its conversion, the NLOS verdict and sigma_leg are recomputed;
#   - sigma_eff is composed from sigma_leg within [0, trace P];
#   - both terms fire on admitted legs, at depths 1 and 2; lines recounted; the control;
#     two refusals.
#
# Negative fixtures in scripts/hop_variance_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G58 per-hop variance and NLOS enter a relayed range sigma (NW-1 step 3) ---\n'
bash scripts/hop_variance_gate.sh "$WORK/g58" || fail G58
bash scripts/hop_variance_gate_selftest.sh "$WORK/g58" || fail G58
finish G58

# ---------------- G59: every measured subject routes its own fixes, on its own tier (NW-2)
# --fixRouting routed the relays on --relayTier; the measured tag never routed, and subjects
# 2..N routed on --relayTier whatever tier they ranged on. --fixRoutingSubjects runs one
# router per tier and lets a node take part only on the tier it ranged on that cycle;
# --routeAlpha/Beta/Gamma/Slack weight the confidence cost. G18b's regime on the full arm
# with five subjects, read by scripts/subject_routing_gate.py:
#   - sect 6 per routed frame, against tag 0's trace and each subject's subjtrace;
#   - a hop to a next hop on another tier is refused, never sent;
#   - the measured tag and subjects deliver fixes, on two tiers;
#   - every routed row's cost recomputed from the run's weights (and beta 0 drops a term);
#   - router blocks recounted; the control (no subjects); three refusals, one of them the
#     old breach, --fixRouting with subjects and without the flag (TECH_DEBT N.12, refused
#     since 2026-10-03).
#
# Negative fixtures in scripts/subject_routing_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G59 every measured subject routes its own fixes on its own tier (NW-2) ---\n'
bash scripts/subject_routing_gate.sh "$WORK/g59" || fail G59
bash scripts/subject_routing_gate_selftest.sh "$WORK/g59" || fail G59
finish G59

# ---------------- G60: Case C's relative shape at the base station (DC-3)
# A 0-anchor cycle was counted as Case C and coasted. --caseCRelative lets such a subject
# range the peer subjects it hears; the ranges reach the base station in its answers, which
# reconstructs each connected set by classical MDS (a pair as its distance) and fuses
# nothing. G54's regime, read by scripts/case_c_gate.py:
#   - every peer range on a 0-anchor cycle of its node, on its tier, to another subject;
#   - delivery checked against the gateways' answers, inside the 10 s window;
#   - the base station's sets and shapes recomputed from the delivered ranges;
#   - nothing fused; pairs and shapes both assembled; the line recounted; the control;
#     a refusal.
#
# Negative fixtures in scripts/case_c_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G60 Case C relative shape at the base station (DC-3) ---\n'
bash scripts/case_c_gate.sh "$WORK/g60" || fail G60
bash scripts/case_c_gate_selftest.sh "$WORK/g60" || fail G60
finish G60

# ---------------- G61: the LR1121 radio basis (SY-2)
# The energy model billed tiers 1 and 2 on an SX1262 and an SX1280; the spec puts both on one
# Semtech LR1121. --radioBasis=lr1121 bills them from DS.LR1121.W.APP Rev 2.0 and changes
# currents only. Pairs that differ only in the basis, read by scripts/radio_basis_gate.py:
#   - the default configuration, six arms: every non-energy value identical, and every
#     energy bucket the SX one times the current ratio (UWB unchanged);
#   - five measured subjects: the same ratios on their rows;
#   - G16's gossip regime: the gateways' gossip accounts at the ratios;
#   - the SY-2 line, the preset setting the basis, a refusal.
#
# Negative fixtures in scripts/radio_basis_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G61 the LR1121 radio basis (SY-2) ---\n'
bash scripts/radio_basis_gate.sh "$WORK/g61" || fail G61
bash scripts/radio_basis_gate_selftest.sh "$WORK/g61" || fail G61
finish G61

# ---------------- G62: measured subjects in the relay chain (TECH_DEBT N.3, N.15)
# Measured subjects stepped through the MS-1 pipeline and never ranged another node, so a
# range through a subject was depth 1 and depth 2 could not arise when every field node is a
# subject. --subjectRelayChain puts them in L.1.2's chain. G17's regime with four subjects,
# read by scripts/subject_chain_gate.py:
#   - subjects range holders and fuse; tag 0 reaches depth 2 through a subject;
#   - A2 and sigma honest; every depth >= 2 earned by an earlier fuse (G17's rules);
#   - holders are lower-id subjects, awake on the subject's own tier; no exchange on 868;
#   - the subject-chain line recounted; the control; two refusals.
#
# Negative fixtures in scripts/subject_chain_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G62 measured subjects in the relay chain (N.3, N.15) ---\n'
bash scripts/subject_chain_gate.sh "$WORK/g62" || fail G62
bash scripts/subject_chain_gate_selftest.sh "$WORK/g62" || fail G62
finish G62

# ---------------- G63: the active tier fused with the floor (TECH_DEBT N.14)
# When the active tier came up short of three, a cycle used the 868 MHz floor's set if IT had
# three, and the active tier's 1-2 ranges otherwise: a UWB range was never fused while the
# floor solved, and two floor ranges were dropped whenever a node was off 868 MHz.
# --fuseFloorActive fuses the two and runs the sparse cases on the union. The preset at 5 km
# and in its endgame, read by scripts/fuse_floor_gate.py:
#   - every union formed only where the old path does not apply, the sum of its parts, and
#     labelled with the active tier when it holds active ranges;
#   - Step()'s fix kind fits the set's size; tag 0's trace rows agree with the file;
#   - UWB-delivered fixes in the endgame (G24's zero), the N.14 line recounted, the
#     control, a refusal.
#
# Negative fixtures in scripts/fuse_floor_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G63 the active tier fused with the floor (N.14) ---\n'
bash scripts/fuse_floor_gate.sh "$WORK/g63" || fail G63
bash scripts/fuse_floor_gate_selftest.sh "$WORK/g63" || fail G63
finish G63

# ---------------- G64: a finder's session drives escalation (TA-1b; TECH_DEBT N.10)
# Only the base station asked for UWB on a target's behalf (TA-2). --finderRequesterEscalation
# lets each finder's own session ask too: in its own queue when it holds UWB-reach evidence of
# the target, else at the arbiter the target's entry names. G57's converging regime, read by
# scripts/finderreq_gate.py:
#   - every request follows a clean low-PCS result in that finder's session, one per 10 s;
#   - own requests only with the finder's evidence; named ones never to itself;
#   - each sent request scored at its arbiter as logged; some granted;
#   - the TA-1b line recounted; the control; a refusal.
#
# Negative fixtures in scripts/finderreq_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G64 a finder session drives escalation (TA-1b) ---\n'
bash scripts/finderreq_gate.sh "$WORK/g64" || fail G64
bash scripts/finderreq_gate_selftest.sh "$WORK/g64" || fail G64
finish G64

# ---------------- G65: subjects bill their range uplink (SY-1 for subjects; N.3, row 55)
# --edgeUplinkRanges billed tag 0's tier-2/3 range uplink only. --subjectEdgeUplink bills the
# subjects' too. Five subjects at defaults otherwise, read by scripts/subject_uplink_gate.py:
#   - only the subjects' energy moves, only tx on tiers 2 and 3; tag 0's files identical;
#   - each subject's rise is the line's airtime at the radio's TX power, exactly;
#   - no subject billed on a tier it never transmitted on; the warning; a refusal.
#
# Negative fixtures in scripts/subject_uplink_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G65 subjects bill their range uplink (SY-1, N.3) ---\n'
bash scripts/subject_uplink_gate.sh "$WORK/g65" || fail G65
bash scripts/subject_uplink_gate_selftest.sh "$WORK/g65" || fail G65
finish G65

# ---------------- G66: subjects send MC-2's large correction (N.3, row 55)
# --triggeredUpdates sent tag 0's large corrections only. --subjectTriggeredUpdates sends the
# subjects' too. G34's regime with five subjects at --triggeredUpdateK=0.5 (at k = 1 no
# subject correction exceeds one prior sigma at the seeds tried), read by
# scripts/subject_trig_gate.py:
#   - every row consistent with the subject's own trace (estimate, threshold, tier);
#   - every subject reason=1 frame within 2 s of one of its triggers; the line recounted;
#   - the control; a refusal.
#
# Negative fixtures in scripts/subject_trig_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G66 subjects send the large correction (MC-2, N.3) ---\n'
bash scripts/subject_trig_gate.sh "$WORK/g66" || fail G66
bash scripts/subject_trig_gate_selftest.sh "$WORK/g66" || fail G66
finish G66

# ---------------- G67: subjects run the battery fault and its last gasp (N.3, row 55)
# --batteryDepleteJ silenced tag 0 only. --subjectBatteryDeplete runs it for the subjects,
# with a last gasp under --subjectTriggeredUpdates. G34's regime with five subjects and a 3 J
# budget, read by scripts/subject_battery_gate.py:
#   - each death at the cycle the subject's trace crosses the budget;
#   - after it no fix and no frame it originated, but one last gasp, heard;
#   - the line recounted; the control (the warning); a refusal.
#
# Negative fixtures in scripts/subject_battery_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G67 subjects run the battery fault (N.3) ---\n'
bash scripts/subject_battery_gate.sh "$WORK/g67" || fail G67
bash scripts/subject_battery_gate_selftest.sh "$WORK/g67" || fail G67
finish G67

# ---------------- G68: a subject's finder range uses the finder's report (N.21)
# Subjects 2..N ranged a finder against its TRUE position, with the engine's sigma. They never
# held a finder entry, because only tag 0 asked the finders' digest question. Under
# --subjectFinderPseudoAnchor a subject asks it too, uses the freshest entry it holds
# (carried forward, its covariance projected into sigma), and drops a finder range it holds
# no entry for. G57's converging regime with entry prediction, read by
# scripts/subject_pseudo_gate.py:
#   - subjects asked and used reported positions; each carried forward as DC-13 says;
#   - sigma within its bounds; the positions are not the truth; tag 0's own finder
#     entries not drowned by the subjects' questions; the line recounted;
#   - the control; a refusal.
#
# Negative fixtures in scripts/subject_pseudo_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G68 a subject finder range uses the finder report (N.21) ---\n'
bash scripts/subject_pseudo_gate.sh "$WORK/g68" || fail G68
bash scripts/subject_pseudo_gate_selftest.sh "$WORK/g68" || fail G68
finish G68

# ---------------- G69: no finder range uses the finder's true position (N.21, tag 0)
# Under --finderPseudoAnchor tag 0 replaced a finder's true position with its report only
# when it held an entry, and otherwise kept the truth. Under --finderPseudoAnchorStrict that
# range is dropped, and a report whose variance cannot be projected is used uninflated.
# G68's regime with 2 m of finder GNSS error (so a report is never the truth), read by
# scripts/finder_strict_gate.py:
#   - tag 0 used reports and dropped ranges it held no entry for;
#   - every substitution logged; no used position at the truth; the line recounted;
#   - the control; a refusal.
#
# Negative fixtures in scripts/finder_strict_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G69 no finder range uses the true position (N.21) ---\n'
bash scripts/finder_strict_gate.sh "$WORK/g69" || fail G69
bash scripts/finder_strict_gate_selftest.sh "$WORK/g69" || fail G69
finish G69

# ---------------- G70: a silenced radio relays no other node's frame (N.1)
# SetSilent() gates Send() only, so a radio silenced by a spent battery or by
# --injectSilentId went on relaying other nodes' floods. Under --silenceStopsRelay the MAC
# refuses them at CAD and counts them; the node's own queued frames (the last gasp) still
# leave. G34's regime with the per-frame event log, read by scripts/silence_relay_gate.py:
#   - by default the dead node relays (the defect reproduces); with the flag it sends
#     nothing after its death but the gasp, and relays are refused;
#   - under --injectSilentId nothing inside the window, and the node back after it;
#   - the control; a refusal.
#
# Negative fixtures in scripts/silence_relay_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G70 a silenced radio relays nothing (N.1) ---\n'
bash scripts/silence_relay_gate.sh "$WORK/g70" || fail G70
bash scripts/silence_relay_gate_selftest.sh "$WORK/g70" || fail G70
finish G70

# ---------------- G71: a dead node draws nothing more (N.20)
# The listen and sleep accounting never read the battery, so a node whose budget ran out
# went on paying for reception, the search window and sleep (and tag 0 for the handshakes
# its coasting filter asked for). Under --deadBatteryNoDraw none of it is billed after the
# death. G67's regime with --silenceStopsRelay, read by scripts/dead_draw_gate.py:
#   - by default a dead node's cumJ keeps rising (the defect reproduces); with the flag it
#     is flat after the death, for tag 0 and every subject;
#   - the N.20 line recounted from the traces; the control; two refusals.
#
# Negative fixtures in scripts/dead_draw_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G71 a dead node draws nothing more (N.20) ---\n'
bash scripts/dead_draw_gate.sh "$WORK/g71" || fail G71
bash scripts/dead_draw_gate_selftest.sh "$WORK/g71" || fail G71
finish G71

# ---------------- G72: analyse_pcs_forms.py reads an undefined statistic as undefined (M.8)
# A score constant over a seed's fix cycles has no Spearman rho, and the script read the NaN
# interval as "indistinguishable". Under --strict-undefined it reads "undefined" and prints
# each cell's fix-cycle count; its default output is the registered one, byte for byte.
# A synthetic tree in a temp dir (the campaign's traces are not tracked), read by
# scripts/pcs_forms_undefined_gate.py.
#
# Negative fixtures in scripts/pcs_forms_undefined_gate_selftest.sh: mutated copies of the
# script, outside the tree (rule 6).
printf '\n--- G72 an undefined statistic reads undefined (M.8) ---\n'
python3 scripts/pcs_forms_undefined_gate.py || fail G72
bash scripts/pcs_forms_undefined_gate_selftest.sh || fail G72
finish G72

# ---------------- G73: the sidecar digests the visualiser's outputs (M.4)
# events_*, nodes_*, nbrtable_*, loctable_* and deployment.json were written under
# --vizEvents and never digested. Under --digestVizOutputs each gets a SHA-256 line in
# run_id.txt. A 300 s run with every visualiser output, read by scripts/viz_digest_gate.py:
#   - every visualiser file digested, and every digest line verifies;
#   - with the flag or without it every output but run_id.txt is identical;
#   - the control; a refusal.
#
# Negative fixtures in scripts/viz_digest_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G73 the visualiser outputs are digested (M.4) ---\n'
bash scripts/viz_digest_gate.sh "$WORK/g73" || fail G73
bash scripts/viz_digest_gate_selftest.sh "$WORK/g73" || fail G73
finish G73

# ---------------- G74: every radio half-duplex (N.6)
# CaTblChannel::IsBusy skips the observer's own frames, so a radio could start a second
# frame while its first was on air, and received while transmitting. --halfDuplex=1 counts
# both and changes nothing; =2 sends the frame back to CAD and drops the reception. Seed 7,
# 900 s, defaults, read by scripts/half_duplex_gate.py:
#   - count-only identical to off, and the defect present at defaults;
#   - enforced: every such frame deferred, every deaf reception an events_ row;
#   - the control; a refusal.
#
# Negative fixtures in scripts/half_duplex_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G74 every radio half-duplex (N.6) ---\n'
bash scripts/half_duplex_gate.sh "$WORK/g74" || fail G74
bash scripts/half_duplex_gate_selftest.sh "$WORK/g74" || fail G74
finish G74

# ---------------- G75: L.1.5's RECEDING eager push is counted (M.9)
# Under --mobilityFromRange a node whose mean range grows pushes its entry as one
# TRIGGERED_UPDATE, and nothing counted it. --reportRecedingPushes reports the handshakes on
# the RECEDING branch and the push frames sent. Seed 7, 900 s, triggered updates off, the
# event log, read by scripts/receding_push_gate.py:
#   - the counts are non-zero and consistent with the redundant class; the pushes heard in
#     events_ are at most the handshakes; a report only (outputs identical);
#   - the control; a refusal.
#
# Negative fixtures in scripts/receding_push_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G75 the RECEDING push is counted (M.9) ---\n'
bash scripts/receding_push_gate.sh "$WORK/g75" || fail G75
bash scripts/receding_push_gate_selftest.sh "$WORK/g75" || fail G75
finish G75

# ---------------- G76: run_id.txt records the binary that ran (M.3)
# The source line is git HEAD of the working directory, so a binary launched from another
# tree records a clean, wrong commit. --stampBinaryHash adds the SHA-256 and path of
# /proc/self/exe. Runs launched from outside the repository, read by
# scripts/binary_stamp_gate.py: the stamp is the binary's, a copy keeps its hash, outputs
# identical, the control.
#
# Negative fixtures in scripts/binary_stamp_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G76 the binary that ran is recorded (M.3) ---\n'
bash scripts/binary_stamp_gate.sh "$WORK/g76" || fail G76
bash scripts/binary_stamp_gate_selftest.sh "$WORK/g76" || fail G76
finish G76

# ---------------- G77: every measured subject runs tier-1 TDoA (row 55)
# Under --tier1Tdoa only tag 0's broadcast was stamped and solved. --subjectTier1Tdoa gives
# each subject its own instance (its own streams, log and report lines). The preset at seed 7,
# read by scripts/subject_tdoa_gate.py: a file per subject, digested; OK solves, each line
# recounted from its file; fusion held by the subject's own policy; no stamp beyond a billed
# reply; tag 0's line unchanged; the control and the WARNING; a refusal.
#
# Negative fixtures in scripts/subject_tdoa_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G77 every subject runs tier-1 TDoA (row 55) ---\n'
bash scripts/subject_tdoa_gate.sh "$WORK/g77" || fail G77
bash scripts/subject_tdoa_gate_selftest.sh "$WORK/g77" || fail G77
finish G77

# ---------------- G78: every measured subject scores its own links (row 55)
# Under --nlosClassifier only tag 0's links were scored, so a subject's PCS term 3 and
# integrity eligibility had nothing to read. --subjectNlosClassifier gives each subject its
# own classifier. The preset at seed 7, read by scripts/subject_nlos_gate.py: files per
# subject, digested; scored links; the subjects' own Step() fed the score to PCS; fix cycles
# recounted from the subject traces; tag 0's line unchanged; the control and the WARNING;
# a refusal.
#
# Negative fixtures in scripts/subject_nlos_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G78 every subject scores its own links (row 55) ---\n'
bash scripts/subject_nlos_gate.sh "$WORK/g78" || fail G78
bash scripts/subject_nlos_gate_selftest.sh "$WORK/g78" || fail G78
finish G78

# ---------------- G79: every subject's escalation is vetted by its own witnesses (row 55)
# Subjects' policies carried --imuCrossCheck and --corroborationCheck, but only tag 0 handed
# its policy a cross-check, so no subject escalation was ever vetted (Physical 2.6).
# --subjectIntegrityWitness computes both witnesses per subject. The preset at seed 7, read
# by scripts/subject_witness_gate.py: files per subject, digested; evaluations and witnesses;
# lines recounted from files; the witness rules row by row; the control and the WARNING; a
# refusal of the SHS source.
#
# Negative fixtures in scripts/subject_witness_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G79 every subject escalation is vetted (row 55) ---\n'
bash scripts/subject_witness_gate.sh "$WORK/g79" || fail G79
bash scripts/subject_witness_gate_selftest.sh "$WORK/g79" || fail G79
finish G79

# ---------------- G80: the MAC sect 2 time-on-air table (--toaTable)
# The spec asks for ToA at each SF/BW against each packet type's size, reported. The table
# is written from the MAC's own sizes and ToA function; scripts/toa_table_gate.py recomputes
# every row with an independent Semtech formula, checks the low-data-rate rule, the frame
# sizes, the digest, and that nothing else changes.
#
# Negative fixtures in scripts/toa_table_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G80 the time-on-air table (MAC sect 2) ---\n'
bash scripts/toa_table_gate.sh "$WORK/g80" || fail G80
bash scripts/toa_table_gate_selftest.sh "$WORK/g80" || fail G80
finish G80

# ---------------- G81: a requester's request travels as a frame (register row 52; N.10)
# A requester's escalation request was handed to its arbiter's MAC instantly and unbilled,
# even when the arbiter was a moving finder. --requestOverMesh carries it as an on-behalf
# ESC_REQUEST: from the gateway that heard the finder arbiter (the base station's), or from
# the finder's own radio (a named request). G64's regime, read by scripts/reqcarry_gate.py:
#   - every carriage has the right carrier, which had heard the arbiter;
#   - every request to a finder arbiter is carried or unheard, with its carriage row;
#   - every obo_submit has exactly one cause, a carried one the frame's delivery, never the
#     carriage instant; every delivery is scored;
#   - the N.10 line recounted; the control; a refusal.
#
# Negative fixtures in scripts/reqcarry_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G81 a requester request travels as a frame (N.10) ---\n'
bash scripts/reqcarry_gate.sh "$WORK/g81" || fail G81
bash scripts/reqcarry_gate_selftest.sh "$WORK/g81" || fail G81
finish G81

# ---------------- G82: run_id.txt records the commit that BUILT the binary (M.3)
# G76's hash names a binary but not the commit that compiled it. --stampBuildCommit writes
# the commit and tracked-modification count that scratch/catbl_build_stamp.cmake stamped
# into the binary at build time. Runs launched from outside the repository, read by
# scripts/build_stamp_gate.py: the line agrees with the generated stamp and with the
# repository now (G1 has just built it), the source line cannot say it, outputs identical,
# the control.
#
# Negative fixtures in scripts/build_stamp_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G82 the commit that built the binary is recorded (M.3) ---\n'
bash scripts/build_stamp_gate.sh "$WORK/g82" || fail G82
bash scripts/build_stamp_gate_selftest.sh "$WORK/g82" || fail G82
finish G82

# ---------------- G83: both colliding frames are judged (N.22)
# The channel erased a frame when it completed, so of two overlapping frames only the one
# ending first was lost. --collisionBothLost keeps a completed frame while a frame on air
# overlaps it, and judges the later one against it. G74's regime, read by
# scripts/both_lost_gate.py:
#   - late losses occur, each an events_ row, and the N.22 line equals the rows;
#   - each names a frame that ended before it, within 5 s, sent by anyone but the receiver;
#   - the control. No magnitude compared across the flag (rule 8).
#
# Negative fixtures in scripts/both_lost_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G83 both colliding frames are judged (N.22) ---\n'
bash scripts/both_lost_gate.sh "$WORK/g83" || fail G83
bash scripts/both_lost_gate_selftest.sh "$WORK/g83" || fail G83
finish G83

# ---------------- G84: one LR1121 serves 868 MHz and 2.4 GHz (N.6 per chip)
# --halfDuplex was per radio, so a node's two LoRa bands transmitted and received at once.
# --halfDuplexChip pairs them as one chip under --radioBasis=lr1121. G74's regime on that
# basis, read by scripts/chip_duplex_gate.py:
#   - count only per chip changes no output, and its counts add up with the per-radio ones;
#   - enforced, every frame due over either band waits, and every lost reception is a row;
#   - the control; two refusals.
#
# Negative fixtures in scripts/chip_duplex_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G84 one chip serves two bands (N.6 per chip) ---\n'
bash scripts/chip_duplex_gate.sh "$WORK/g84" || fail G84
bash scripts/chip_duplex_gate_selftest.sh "$WORK/g84" || fail G84
finish G84

# ---------------- G85: the fuse narrowed to a short floor (N.14, FUSE-02)
# --fuseFloorActive fused a short active set with any floor set, and FUSE-01b found the
# endgame CEP95 cost over its registered bound. --fuseFloorShort forms the union only when
# the floor is short too. G63's regime, read by scripts/fuse_short_gate.py:
#   - under the narrowed fuse no union has a floor of three or more, and unions occur;
#   - the full fuse does form such unions (the control); the N.14 line; a refusal.
#
# Negative fixtures in scripts/fuse_short_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G85 the fuse narrowed to a short floor (N.14) ---\n'
bash scripts/fuse_short_gate.sh "$WORK/g85" || fail G85
bash scripts/fuse_short_gate_selftest.sh "$WORK/g85" || fail G85
finish G85

# ---------------- G86: airtime per tier and message type (MAC sect 2, Transport sect 7)
# The spec asks for the airtime the digest saves against full pushes, and reverse-path routing
# against flooding, as reported numbers. --reportAirtime sums every MAC's own counters per
# tier and message type, with a full-push counterfactual per DIGEST sent. The preset with the
# report, without it, and with --reversePath=false, read by scripts/airtime_gate.py:
#   - the report changes nothing else; its rows add up to the frames the channel carried;
#   - every tier with digests has a counterfactual; the flooding pair is what it claims.
#
# Negative fixtures in scripts/airtime_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G86 airtime per tier and message type (MAC sect 2) ---\n'
bash scripts/airtime_gate.sh "$WORK/g86" || fail G86
bash scripts/airtime_gate_selftest.sh "$WORK/g86" || fail G86
finish G86

# ---------------- G87: the Poucet-style fusion arm (the spec's comparison table)
# The spec compares the system with fixed-threshold switching, Poucet-style fusion and
# single-hop confidence. --arms=poucet_fusion ranges all three tiers every cycle and fuses
# them, never switching, every radio billed. The preset's endgame, read by
# scripts/poucet_arm_gate.py: the arm moves no other arm and stays out of --arms=all; it
# never escalates; every radio is awake and billed; its labels name tiers it could range.
#
# Negative fixtures in scripts/poucet_arm_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G87 the Poucet-style fusion arm ---\n'
bash scripts/poucet_arm_gate.sh "$WORK/g87" || fail G87
bash scripts/poucet_arm_gate_selftest.sh "$WORK/g87" || fail G87
finish G87

# ---------------- G88: the dual-band LoRa fusion arm (the LoRa comparators on both bands)
# The outdoor-LoRa comparison (report/LORA_CMP_RESULTS.md) covered 868 MHz RSSI and RSSI + TDoA
# and 2.4 GHz ToF separately. --arms=lora_fusion is poucet_fusion without UWB: both LoRa radios
# ranged and fused every cycle, UWB asleep. Read by scripts/lora_fusion_gate.py: the arm moves
# no other arm and stays out of --arms=all; it never escalates; no UWB exchange, listen or
# label; both LoRa radios billed; some fixes put the two bands into one set.
#
# Negative fixtures in scripts/lora_fusion_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G88 the dual-band LoRa fusion arm ---\n'
bash scripts/lora_fusion_gate.sh "$WORK/g88" || fail G88
bash scripts/lora_fusion_gate_selftest.sh "$WORK/g88" || fail G88
finish G88

# ---------------- G89: the four N.26 fixes (TECH_DEBT N.26, HANDOFF_2026_10_05 sect 3)
# --loraDualBase, --uwbCrossTierPoll, --integrityChi2 (with --mahalUseR) and
# --tdoaInnovationGate, each off and on. Read by scripts/n26_fixes_gate.py: nothing fires with
# the flags off; the static arm is untouched; the dual base ranges both LoRa tiers and fuses
# them; cross-tier polls are addressed; the threshold moves every SUSPECT; the TDoA gate
# refuses on the seed whose TDoA went wrong.
#
# Negative fixtures in scripts/n26_fixes_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G89 the four N.26 fixes ---\n'
bash scripts/n26_fixes_gate.sh "$WORK/g89" || fail G89
bash scripts/n26_fixes_gate_selftest.sh "$WORK/g89" || fail G89
finish G89

# ---------------- G90: register row 17, PCS term 1 as the spec's literal 1/trace(Sigma)
# --pcsTerm1Inverse replaces the bounded traceRef/(traceRef+trace) with 1/trace. Read by
# scripts/pcs_term1_gate.py: under the legacy form each fix row's score decomposes with
# t3 in [0, 1] only for the term the run used (literal on, bounded off), the forms differ on
# the data, and the v2 refusal.
# Negative fixtures in scripts/pcs_term1_gate_selftest.sh (rule 6).
printf '\n--- G90 PCS term 1 as the literal 1/trace (row 17) ---\n'
bash scripts/pcs_term1_gate.sh "$WORK/g90" || fail G90
bash scripts/pcs_term1_gate_selftest.sh "$WORK/g90" || fail G90
finish G90

# ---------------- G92: every results/ path a tracked document cites is held, or recorded lost
# G10 checks backtick paths in named documents and report/*.md, and counts a results/ citation
# as resolved if the directory is committed OR excluded. G92 asks the stricter question for
# EVERY tracked .md at the root, in docs/ (not docs/archive/), report/ and the propagation
# study: does the repository hold the evidence? A directory passes with a tracked sidecar; one
# recorded in RESULTS_NONREGENERABLE.tsv is reported and passes; one allow-listed in
# EXCLUDED.md ```reviewed-cited-evidence``` passes; anything else fails. Ported 2026-10-16
# from the local line (G18 there). FAIL BY FINDING when added: 15 cited paths are not held,
# among them p10_env_v7, p10_env_v8 and p10_plane_v7, which the Technical Report cites. The
# remedy is regeneration or a recorded loss -- never a widened allow-list. Fixture first.
printf '\n--- G92 cited results paths are held (fixture, then the tree) ---\n'
if bash scripts/catbl_cited_evidence_fixture.sh; then
    python3 scripts/cited_evidence_gate.py || fail G92
else
    gerror G92 "the G92 fixture did not behave -- the gate's verdict would mean nothing"
fi
finish G92

# ---------------- G93: each tier's receiver applies the DATA-SHEET sensitivity (D-8)
# G14 checks that the tables and their SF index agree -- the D1 defect. Nothing checked the
# VALUES against a data sheet, and tier 2's table is the SX1280's 1625 kHz row, used as if it
# were an 800 kHz one: ~6 dB pessimistic at the default, and SY-3's --bw2p4 shift is measured
# from that wrong origin (~3 dB at 1625 kHz). scratch/ca_tbl_sensitivity_probe.cc calls each
# engine's own GetSensitivityThreshold() (re-derives nothing); scripts/
# sensitivity_fidelity_check.py holds Table 6-1 and Table 3-8, sharing no code with it.
# Fixture first (fourteen directions; seven for tier 3, DW3000 Table 9 by --uwbMode). Then the default, which is FAIL BY FINDING until the D-8
# campaign is decided -- and two corrected configurations, which MUST pass: if the
# correction itself is broken that is an ERROR, not the expected red.
# Ported from the local line (G19 there); docs/LOCAL_LINE_INTEGRATION.md.
printf '\n--- G93 receiver sensitivity against the data sheets (fixture, corrections, default) ---\n'
G93_BIN=./build/scratch/ns3.47-ca_tbl_sensitivity_probe-optimized
if ! bash scripts/catbl_sensitivity_fixture.sh; then
    gerror G93 "the G93 fixture did not behave -- the gate's verdict would mean nothing"
elif [ ! -x "$G93_BIN" ]; then
    gerror G93 "no probe binary at $G93_BIN -- build ca_tbl_sensitivity_probe"
else
    G93_OK=1
    "$G93_BIN" --t2SensitivityRowKHz=812.5 > "$WORK/g93_row.csv" 2>/dev/null &&
        python3 scripts/sensitivity_fidelity_check.py "$WORK/g93_row.csv" scratch/ca_tbl_causal_sim.cc > "$WORK/g93_row.txt" || G93_OK=0
    "$G93_BIN" --t2SensitivityRowKHz=1625 --bw2p4=1625000 > "$WORK/g93_row1625.csv" 2>/dev/null &&
        python3 scripts/sensitivity_fidelity_check.py "$WORK/g93_row1625.csv" scratch/ca_tbl_causal_sim.cc --bw2p4 1625000 > "$WORK/g93_row1625.txt" || G93_OK=0
    for m in 6m8 850k; do  # tier 3 in each --uwbMode, against DW3000 Table 9 (TECH_DEBT 2.4)
        "$G93_BIN" --t2SensitivityRowKHz=812.5 --uwbMode=$m > "$WORK/g93_uwb_$m.csv" 2>/dev/null &&
            python3 scripts/sensitivity_fidelity_check.py "$WORK/g93_uwb_$m.csv" scratch/ca_tbl_causal_sim.cc --uwbMode $m > "$WORK/g93_uwb_$m.txt" || G93_OK=0
    done
    if [ "$G93_OK" -ne 1 ]; then
        cat "$WORK/g93_row.txt" "$WORK/g93_row1625.txt" "$WORK"/g93_uwb_*.txt 2>/dev/null
        gerror G93 "the D-8 correction does not pass the data-sheet check -- the fix is broken"
    else
        printf 'the D-8 correction passes at 812.5 kHz and at 1625 kHz (--bw2p4); tier 3 passes in --uwbMode 6m8 and 850k\n'
        "$G93_BIN" > "$WORK/g93_default.csv" 2>/dev/null || gerror G93 "probe exited non-zero"
        if ! python3 scripts/sensitivity_fidelity_check.py "$WORK/g93_default.csv" scratch/ca_tbl_causal_sim.cc; then
            printf '\n  G93 is FAIL BY FINDING: tier 2 applies the 1625 kHz row at 800 kHz (D-8)\n'
            fail G93
        fi
    fi
fi
finish G93

# ---------------- G91: the local line's IMU sensor model and 5-state filter, against closed forms
# Ported 2026-10-16 (docs/LOCAL_LINE_INTEGRATION.md; G17 on the local line). CaTblImuSensorModel
# (BMI270 data sheet) and CaTblImuEkf [x, y, theta, b, s] -- a filter that ESTIMATES the gyro
# bias and stride scale DC-1 leaves unobserved. Not wired into the scenario, so no run output
# moves. scripts/imu_closed_form_check.py computes the expected statistics in closed form from
# the printed parameters, sharing no code with the model. The fixture runs the nominal model
# (must pass), eight models broken in one term each and two broken filters (no stride state,
# zero process noise) -- each must fail on THAT term's case. Seconds, no network simulation.
printf '\n--- G91 IMU sensor model and 5-state filter: closed forms, NEES, ten negative fixtures ---\n'
bash scripts/catbl_imu_fixture.sh || fail G91
finish G91

# ---------------- G94: the 5-state filter stays honest through a 1000 s outage
# G91 exercises 50 s outages. A Gaussian predict drops the second-order along-track shortening
# a heading error causes, L(1 - cos d), and is overconfident beyond ~2 min (NEES 11.8 at 500 s,
# 178 at 1000 s with a perfect channel). Moment-matched coasting adds |path|^2 Var(cos d) and
# holds NEES 1.5-2.7 to 1000 s. The fixture runs the validator's dwell + outage diagnostic
# both ways: moment-matched must pass, the plain EKF must fail on the outage line.
printf '\n--- G94 5-state filter consistency over a 1000 s outage (fixture both ways) ---\n'
bash scripts/catbl_imu_long_outage_fixture.sh || fail G94
finish G94

# ---------------- G95: --imuFilter=ekf5 is wired, learns, and is off by default (N.28)
# DC1-BIAS measured DC-1's filter failing with any realistic gyro bias: it has no heading, bias
# or scale state, so DC-1's heading error is never corrected. --imuFilter=ekf5 runs the 5-state
# CaTblImuEkf on the same IMU output. scripts/ekf5_gate.py reads the preset's endgame at
# 0.5 deg/s (seed 7, 900 s): every prediction went through ekf5 (moving + dwell = DC-1's cycles),
# the bias estimate is within 50 % of DC-1's true bias and the heading offset within 0.2 rad of
# its true error; the default is byte-identical to an explicit cv; ekf5 does not leak into a
# default run; and the two meaningless combinations are refused.
# Negative fixtures in scripts/ekf5_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G95 the 5-state filter on DC-1 (--imuFilter=ekf5; N.28) ---\n'
bash scripts/ekf5_gate.sh "$WORK/g95" || fail G95
bash scripts/ekf5_gate_selftest.sh "$WORK/g95" || fail G95
finish G95

# ---------------- G96: --ekf5Robust=8, CONSIDER, is wired, reached and off by default (N.33)
# --ekf5Robust=8 takes a fix of fewer than 3 ranges -- in practice Case D's single range -- as a
# Schmidt update: position only, theta, b and s and their variances untouched. EKF5-CONSIDER
# REJECTED it (report/EKF5_CONSIDER_RESULTS.md); it stays a default-off diagnostic, and this gate
# keeps its wiring honest. scripts/ekf5_consider_gate.py reads the preset at 5 km, seed 19, 600 s,
# 0.15 deg/s (Case D fires there under the current preset): the mode's line is present, it
# considered > 0 updates and set no other bit, it considered exactly Case D's applied updates, and
# its run differs from mode 0's; --ekf5Robust=0 is the flag absent byte for byte; the mode does
# not leak into a default run; and it is refused without ekf5 or out of range. The filter-level property
# is ca_tbl_imu_test's N.33 cases. Negative fixtures in scripts/ekf5_consider_gate_selftest.sh.
printf '\n--- G96 Schmidt updates for sparse fixes in the 5-state filter (--ekf5Robust=8; N.33) ---\n'
bash scripts/ekf5_consider_gate.sh "$WORK/g96" || fail G96
bash scripts/ekf5_consider_gate_selftest.sh "$WORK/g96" || fail G96
finish G96

# ---------------- G97: --imuStrideSigmaPct adds per-step stride noise to DC-1 as specified, off by default
# DC-1's dead reckoning had no per-cycle noise at all (its stride exact up to one per-run scale). The flag adds
# a per-step relative stride error; scripts/imu_stride_gate.py reads tag 0's imu_ trace at 5 km, seed 7, 600 s,
# 5 %: the along-track residual's mean square over the moving cycles is the model's sigma^2 l |d| within 25 %;
# the flag at 0 is the flag absent byte for byte; it does not leak; it is refused without --imuPredict or
# negative. The per-cycle law and its stated Q_u are ca_tbl_imu_test's stride cases.
printf '\n--- G97 per-step stride noise in DC-1 (--imuStrideSigmaPct) ---\n'
bash scripts/imu_stride_gate.sh "$WORK/g97" || fail G97
bash scripts/imu_stride_gate_selftest.sh "$WORK/g97" || fail G97
finish G97

# ---------------- G98: --acquireHandoverCurvature is wired, reached and off by default (N.58)
# The acquisition cloud handed over once its SD was under a quarter of the cycle's MEDIAN range, which km-long
# 868 MHz ranges dominate; precise ToF ranges were then linearised hundreds of metres off. The flag also requires
# l1 <= 2 r sigma for every range. scripts/acq_curvature_gate.py reads the preset at 5 km, seed 5, unknown start,
# 600 s: the guard held > 0 cycles, its run differs from the unguarded one, false is the flag absent byte for
# byte, it does not leak, and it is refused without --acquireParticles.
printf '\n--- G98 the acquisition cloud curvature guard (--acquireHandoverCurvature; N.58) ---\n'
bash scripts/acq_curvature_gate.sh "$WORK/g98" || fail G98
bash scripts/acq_curvature_gate_selftest.sh "$WORK/g98" || fail G98
finish G98

# ---------------- G99: --imuMagSigmaDeg, a magnetometer heading reference fused by ekf5
# A gyro-only heading's error grows without bound (REAL-IMU 5 km seed 5: 1.87 rad at 0.15 deg/s). The flag adds a
# magnetometer reading of the IMU's accumulated heading error each cycle (white + Gauss-Markov), fused by ekf5 as a
# direct theta reading at the independent-equivalent variance. scripts/imu_mag_gate.py reads that cell: the reading
# is fused on every IMU cycle, the final heading error is 1.869 rad without it and under 0.2 with it; 0 is the flag
# absent byte for byte; it does not leak; refused without ekf5 or negative. Unit cases in ca_tbl_imu_test.
printf '\n--- G99 a magnetometer heading reference (--imuMagSigmaDeg) ---\n'
bash scripts/imu_mag_gate.sh "$WORK/g99" || fail G99
bash scripts/imu_mag_gate_selftest.sh "$WORK/g99" || fail G99
finish G99

# ---------------- G150: --ekf5FinderConsider, finder GNSS offsets as consider parameters (numbered G150: main already had a G100)
# scripts/finder_consider_gate.py reads the endgame, seed 1, realistic IMU, --finderPosSigma=2, 600 s: the flag
# applied to > 0 finder ranges, and the fused 2.4 GHz finder ranges' R lost exactly the GNSS part (base^2 - on^2
# within [3, 5] m^2: measured 4.00); false is the flag absent byte for byte; no leak; refused without ekf5 or with
# a robust mode. The consistency property is ca_tbl_imu_test's (NEES 2.08 against 53 naive).
printf '\n--- G150 finder GNSS offsets as consider parameters (--ekf5FinderConsider) ---\n'
bash scripts/finder_consider_gate.sh "$WORK/g150" || fail G150
bash scripts/finder_consider_gate_selftest.sh "$WORK/g150" || fail G150
finish G150

# ---------------- G159: --pcsByteScale, the PCS byte a table entry carries (TECH_DEBT N.7)
# scripts/pcs_byte_gate.py reads the preset's endgame, seed 7, 600 s: by default no session result decodes a PCS
# above 1.0 (the defect: the requester rule compares it with 1.377 and never refuses); with --pcsByteScale=4 results
# carry PCS above 1 and some reach the threshold, so the rule has cases to refuse; 1 is the flag absent byte for
# byte; a scale outside [1, 64] is refused.
printf '\n--- G159 the PCS byte carries PCS above 1 (--pcsByteScale) ---\n'
bash scripts/pcs_byte_gate.sh "$WORK/g159" || fail G159
bash scripts/pcs_byte_gate_selftest.sh "$WORK/g159" || fail G159
finish G159

# ---------------- G160: --finderTasking=pairs, two finders per subject (TECH_DEBT N.62, ANCHOR-SUPPLY)
# scripts/pairs_gate.py reads the 5 km preset, seed 5, the realistic stack, 600 s: pairs sends finders 2k and 2k+1 to
# one subject and roundrobin sends no subject two; the flag changes tag 0's trace; the preset's roundrobin given
# explicitly is the flag absent byte for byte (spec_profile.txt's provenance line aside); an unknown tasking, and
# pairs with no finders, are refused.
printf '\n--- G160 finder pairs (--finderTasking=pairs) ---\n'
bash scripts/pairs_gate.sh "$WORK/g160" || fail G160
bash scripts/pairs_gate_selftest.sh "$WORK/g160" || fail G160
finish G160

# ---------------- G161: the receiver corrections (--uwbSensitivityDbm, --iqOverloadOnly) and the probe columns that
# measure them (--probeNominalMargin; IQ-TERM). scripts/receiver_gate.py reads three probes and the endgame preset:
# the IQ term is reached on every point; UWB at -99.3 dBm moves only UWB, by 4.7 dB; --iqOverloadOnly raises the
# nominal margin everywhere, by the IQ term on average; both flags at their defaults are the flags absent byte for
# byte; a sensitivity outside [-130, -60] is refused.
printf '\n--- G161 receiver corrections (--uwbSensitivityDbm, --iqOverloadOnly) ---\n'
bash scripts/receiver_gate.sh "$WORK/g161" || fail G161
bash scripts/receiver_gate_selftest.sh "$WORK/g161" || fail G161
finish G161

# ---------------- G162: --traceNegInfo, the negative-information measurement (N.57 / N.51)
# scripts/neginfo_gate.py reads the endgame preset at seed 205 (its subjects lock onto wrong roots), 600 s, with and
# without the flag: one trace per subject with the registered header, rows only on a precise tier and within 150 m,
# every other output byte-identical, and nothing written by default.
printf '\n--- G162 negative-information trace (--traceNegInfo) ---\n'
bash scripts/neginfo_gate.sh "$WORK/g162" || fail G162
bash scripts/neginfo_gate_selftest.sh "$WORK/g162" || fail G162
finish G162

# ---------------- G163: --integrityCheck, the Switching-Point Integrity Check as a switch (DESIGN_DECISIONS 19)
# scripts/integrity_check_gate.py: with the check off ca_tbl_full's every output equals ca_tbl_no_integrity's but for
# the arm name; with it on the check flags suspects and off it flags none; true is the flag absent at code defaults.
printf '\n--- G163 the integrity check as a switch (--integrityCheck) ---\n'
bash scripts/integrity_check_gate.sh "$WORK/g163" || fail G163
bash scripts/integrity_check_gate_selftest.sh "$WORK/g163" || fail G163
finish G163

# ---------------- G164: --uwbMode, tier 3 on one DW3000 Table 9 row (TECH_DEBT 2.4)
# scripts/uwb_mode_gate.py: 6m8 and 850k move only UWB's sensitivity, by the row against -104 dBm; the ranging
# integrates the row's preamble; the billed 20-byte frame equals the 802.15.4z closed form for the row; legacy is the
# flag absent byte for byte; an unknown mode or a mode with an explicit --uwbSensitivityDbm is refused.
printf '\n--- G164 the DW3000 operating mode (--uwbMode) ---\n'
bash scripts/uwb_mode_gate.sh "$WORK/g164" || fail G164
bash scripts/uwb_mode_gate_selftest.sh "$WORK/g164" || fail G164
finish G164

# ---------------- G165: finder dissemination and tasking (plan items 23, 23b, 24)
# scripts/finder_dissem_gate.py: --beaconCarriesEntry puts the sender's entry on DISCOVERY, finders merge it and no
# other radio does, and the entry a finder steers on is fresher; --digestOwnFirst answers with the responder's own
# entry; --finderTasking=need gives every subject but tag 0 a finder at dispatch; --finderStaleSearch circles a last
# known position; all four absent are byte-identical; an unknown tasking is refused.
printf '\n--- G165 finder dissemination and tasking ---\n'
bash scripts/finder_dissem_gate.sh "$WORK/g165" || fail G165
bash scripts/finder_dissem_gate_selftest.sh "$WORK/g165" || fail G165
finish G165

# ---------------- G166: five items cut on 2026-10-20, built 2026-10-21 (N.17, 3.5, N.3, M.1(b); plan items 9, 27)
# scripts/cut_items_gate.py: subject energy buckets close on j_tier; Case A pre-fusion is taken and moves the result;
# gateways' CAD senses each other and decides some CADs; subjects classify mobility and push on RECEDING; the relays'
# round meets the MAC frames of its window and the result moves; all five absent are byte-identical; two refusals.
printf '\n--- G166 cut items built (subject buckets, Case A pre-fuse, anchor-pair CAD, subject mobility, round in slice) ---\n'
bash scripts/cut_items_gate.sh "$WORK/g166" || fail G166
bash scripts/cut_items_gate_selftest.sh "$WORK/g166" || fail G166
finish G166

# ---------------- G167: --oracleTrigger, ORACLE-ESC's mechanism (report/PREREG_ORACLE_ESC.md)
# scripts/oracle_esc_gate.py: --oracleTrigger=false is byte-identical to the flag absent; true is announced, reaches
# no other arm, counts decisions on the true error for fixed_threshold's tag 0 and subjects, and every fixed_threshold
# de-escalation then has a true squared error below T/2 (the flag-absent control's do not all).
printf '\n--- G167 oracle trigger (fixed_threshold on the true squared error) ---\n'
bash scripts/oracle_esc_gate.sh "$WORK/g167" || fail G167
bash scripts/oracle_esc_gate_selftest.sh "$WORK/g167" || fail G167
finish G167

# ---------------- G168: --tdoaToaScale, TDOA-TIMING's mechanism (report/PREREG_TDOA_TIMING.md)
# scripts/tdoa_timing_gate.py: --tdoaToaScale=1 is byte-identical to the flag absent; 0.01 with --tdoaPpsSigmaNs=0 is
# announced and collapses static_868's tier-1 TDoA error below a tenth; 0 is refused.
printf '\n--- G168 TDoA arrival-time scale ---\n'
bash scripts/tdoa_timing_gate.sh "$WORK/g168" || fail G168
bash scripts/tdoa_timing_gate_selftest.sh "$WORK/g168" || fail G168
finish G168

# ---------------- G169: --benefitLambda / --benefitSkip868, TII-1's mechanism (report/PREREG_PARETO1.md)
# scripts/benefit_rule_gate.py: lambda 0 is byte-identical to the flags absent; lambda > 0 reaches only fixed_threshold,
# skips 868 MHz slots, lowers its 868 MHz energy and changes its trace.
printf '\n--- G169 predicted-benefit hand-off rule ---\n'
bash scripts/benefit_rule_gate.sh "$WORK/g169" || fail G169
bash scripts/benefit_rule_gate_selftest.sh "$WORK/g169" || fail G169
finish G169

# ---------------- G170: TII-3 (--benefitNisInflate, --benefitHeartbeat868N, --benefitSkipNisMax)
printf '\n--- G170 TII-3 consistency-aware benefit ---\n'
bash scripts/tii3_gate.sh "$WORK/g170" || fail G170
bash scripts/tii3_gate_selftest.sh "$WORK/g170" || fail G170
finish G170

# ---------------- G171: --searchLaunchAtS alone dispatches the party (DD 27's realistic study)
printf '\n--- G171 overdue alarm ---\n'
bash scripts/overdue_gate.sh "$WORK/g171" || fail G171
bash scripts/overdue_gate_selftest.sh "$WORK/g171" || fail G171
finish G171

# ---------------- G172: --rangeHeightCorrect, mast slant ranges projected to the ground (DD 28)
printf '\n--- G172 range height correction ---\n'
bash scripts/height_gate.sh "$WORK/g172" || fail G172
bash scripts/height_gate_selftest.sh "$WORK/g172" || fail G172
finish G172

# ---------------- G173: --acquireSideOfRoad, the work area's side of a gateway line (DD 29)
printf '\n--- G173 side of the gateway line ---\n'
bash scripts/side_of_road_gate.sh "$WORK/g173" || fail G173
bash scripts/side_of_road_gate_selftest.sh "$WORK/g173" || fail G173
finish G173

# ---------------- G174: the search party under a 2.4 GHz-only design (DD 30-32)
printf '\n--- G174 search party fixes ---\n'
bash scripts/search_doctrine_gate.sh "$WORK/g174" || fail G174
bash scripts/search_doctrine_gate_selftest.sh "$WORK/g174" || fail G174
finish G174

# ---------------- G175: --reacquireSigmaM, a lost filter re-enters particle acquisition (DD 34)
printf '\n--- G175 re-acquisition ---\n'
bash scripts/reacquire_gate.sh "$WORK/g175" || fail G175
bash scripts/reacquire_gate_selftest.sh "$WORK/g175" || fail G175
finish G175

# ---------------- G176: --incidentRandom, a different incident on every seed (DD 35)
printf '\n--- G176 randomised incident ---\n'
bash scripts/incident_gate.sh "$WORK/g176" || fail G176
bash scripts/incident_gate_selftest.sh "$WORK/g176" || fail G176
finish G176

# ---------------- G177: collapse extension, World rubble model (DD 36-37)
printf '\n--- G177 rubble model: values vs source rows, A5 targets, paths, no-leak ---\n'
bash scripts/rubble_gate.sh "$WORK/g177.out" || fail G177
bash scripts/rubble_gate_selftest.sh || fail G177
finish G177

# ---------------- G178: collapse extension, World generator (DD 37)
printf '\n--- G178 collapse generator: determinism, keyed links, refusals, obs/truth split ---\n'
bash scripts/collapse_world_gate.sh "$WORK/g178" || fail G178
bash scripts/collapse_world_gate_selftest.sh || fail G178
finish G178

# ---------------- G179: --collapse in the main simulator, 20 buried workers and 1 (DD 39)
printf '\n--- G179 collapse through the full pipeline (N = 20 and N = 1) ---\n'
bash scripts/collapse_main_gate.sh "$WORK/g179" || fail G179
bash scripts/collapse_main_gate_selftest.sh || fail G179
finish G179

# ---------------- G180: --interferenceFrameKey, copies of one broadcast do not collide (DD 41)
printf '\n--- G180 interference frame key ---\n'
bash scripts/frame_key_gate.sh "$WORK/g180" || fail G180
bash scripts/frame_key_gate_selftest.sh || fail G180
finish G180

# ---------------- G181: DD 46-48 (UWB futility gate, depth B2, finder frame B3)
printf '\n--- G181 collapse mechanisms: UWB futility gate, depth, finder frame ---\n'
bash scripts/collapse_mech_gate.sh "$WORK/g181" || fail G181
bash scripts/collapse_mech_gate_selftest.sh || fail G181
finish G181

# ---------------- G182: estimators on synthetic truth (B1 exact, B4 exact via neighbours, rigidity refusals)
printf '\n--- G182 B1 / B4 estimators on synthetic truth ---\n'
python3 scripts/collapse/synthetic_gate.py || fail G182
bash scripts/collapse_synthetic_gate_selftest.sh || fail G182
finish G182

# ---------------- G184: --sparseRangeGeometry, a two-range fix keeps its geometry (DD 54)
printf '\n--- G184 two-range fix geometry ---\n'
bash scripts/sparse_geometry_gate.sh "$WORK/g184" || fail G184
bash scripts/sparse_geometry_gate_selftest.sh "$WORK/g184" || fail G184
finish G184

# ---------------- G185/G186: one 868 MHz ledger per device (DD 56) and peer fusion by split covariance intersection (DD 57)
printf '\n--- G185 / G186 shared duty cycle and peer fusion ---\n'
bash scripts/duty_sci_gate.sh "$WORK/g185" || fail G185
bash scripts/duty_sci_gate_selftest.sh "$WORK/g185" || fail G185
finish G185

# ---------------- G187: the smoother's heading random walk (DD 59)
printf '\n--- G187 heading random walk in the smoother ---\n'
bash scripts/theta_walk_gate.sh "$WORK/g187" || fail G187
bash scripts/theta_walk_gate_selftest.sh "$WORK/g187" || fail G187
finish G187

# ---------------- G188: one 868 MHz ledger per searcher's device (DD 60)
printf '\n--- G188 searchers 868 MHz ledger ---\n'
bash scripts/finder_duty_gate.sh "$WORK/g188" || fail G188
bash scripts/finder_duty_gate_selftest.sh "$WORK/g188" || fail G188
finish G188

# ---------------- G189: mast height and rubble delay in the 868 MHz arrival stamps (DD 62, DD 63)
printf '\n--- G189 arrival stamps: height and rubble ---\n'
bash scripts/tdoa_height_gate.sh "$WORK/g189" || fail G189
bash scripts/tdoa_height_gate_selftest.sh "$WORK/g189" || fail G189
finish G189
# ---------------- G190: published uncertainty from the correlated-error shadow (DD 75)
printf '\n--- G190 sigma shadow ---\n'
bash scripts/sigma_shadow_gate.sh "$WORK/g190" || fail G190
bash scripts/sigma_shadow_gate_selftest.sh "$WORK/g190" || fail G190
finish G190

# ---------------- G191: Phase 0 (DD 43) and the digging order (plan B6, DD 41/51): constants against their source rows,
# DD 43's numbers, --phase0Timing output-only, survival and dig-time against DEBRUY-T2 and the formula, policies blind to
# the truth, the range-or-dig start rule; five mutated copies must fail.
printf '\n--- G191 Phase 0 and digging order ---\n'
python3 scripts/phase0_dig_gate.py --fixtures --sim ./build/scratch/ns3.47-ca_tbl_causal_sim-optimized || fail G191
finish G191

# ---------------- G192: searchers with both LoRa radios poll and steer on both (DD 78)
printf '\n--- G192 searcher polls on both LoRa radios ---\n'
bash scripts/finder_both_lora_gate.sh "$WORK/g192" || fail G192
bash scripts/finder_both_lora_gate_selftest.sh "$WORK/g192" || fail G192
finish G192

# ---------------- G183: no-leak, simulator side (DD 52): system-side collapse functions name no World identifier
printf '\n--- G183 simulator no-leak ---\n'
python3 scripts/collapse_sim_leak_check.py || fail G183
bash scripts/collapse_sim_leak_check_selftest.sh || fail G183
finish G183

# ---------------- G152: --ekf5Window, the sliding-window smoother of the 5-state filter (TECH_DEBT N.62)
# scripts/window_gate.py reads the 5 km preset, seed 5, the realistic stack, 600 s, the cell N.62 diagnosed: the
# window solved (> 0) without a failure and took tag 0's median error below the EKF's (measured 10.1 against 215.0 m);
# 0 is the flag absent byte for byte; no leak; refused without ekf5, with a robust mode, or a window under 2. Its
# consistency and the one-anchor recovery are ca_tbl_imu_test's window cases.
printf '\n--- G152 the sliding-window smoother (--ekf5Window) ---\n'
bash scripts/window_gate.sh "$WORK/g152" || fail G152
bash scripts/window_gate_selftest.sh "$WORK/g152" || fail G152
finish G152

# ---------------- G151: --ekf5Iterate, the iterated (IEKF) range update of the 5-state filter (TECH_DEBT N.58)
# scripts/iterate_gate.py reads the 5 km preset, seed 5, unknown start, realistic IMU, 600 s, the acquisition N.58
# traced: updates were iterated (> 0), with more passes than updates (the linearisation point moved), and the
# trace changed; 0 is the flag absent byte for byte; no leak; refused without ekf5, with a robust mode, or a
# negative pass count. That it is consistent where the single update is not is ca_tbl_imu_test's iterated cases.
printf '\n--- G151 the iterated range update (--ekf5Iterate) ---\n'
bash scripts/iterate_gate.sh "$WORK/g151" || fail G151
bash scripts/iterate_gate_selftest.sh "$WORK/g151" || fail G151
finish G151

# ---------------- G101: --ekf5RelayGate, a chi^2 gate on relayed ranges only
# scripts/relay_gate_gate.py reads the endgame, seed 3, 300 s, the cell where a relay gave z = -25: relayed > 0,
# 0 < gated < relayed, the run differs from the ungated one; false is the flag absent byte for byte; no leak;
# refused without ekf5 or with a robust mode. That it gates relays only is ca_tbl_imu_test's relay gate cases.
printf '\n--- G101 a chi^2 gate on relayed ranges (--ekf5RelayGate) ---\n'
bash scripts/relay_gate_gate.sh "$WORK/g101" || fail G101
bash scripts/relay_gate_gate_selftest.sh "$WORK/g101" || fail G101
finish G101

# ---------------- G102: --ekf5StateBounds, the bias and stride scale projected onto +/- k prior sigmas
# scripts/state_bounds_gate.py reads REAL-STACK's 5 km seed 12 under the full stack, 1800 s: the projection fired,
# the final scale is inside 4 x 0.0266 with it (-0.1064) and outside without it (-0.3397), the bias inside its
# bound; 0 is the flag absent byte for byte; no leak; refused without ekf5 or negative.
printf '\n--- G102 the bias and stride scale held to their physical bounds (--ekf5StateBounds) ---\n'
bash scripts/state_bounds_gate.sh "$WORK/g102" || fail G102
bash scripts/state_bounds_gate_selftest.sh "$WORK/g102" || fail G102
finish G102

# ---------------- G24: the preset is conformant (P6, plan sect 3.2)
# --specProfile sets every spec flag the user did not give. G24 runs the preset, its
# endgame variant (finders converging in a 750 m box; the owner's decision after MS-3), each
# at seeds 7, 8 and 9 (TECH_DEBT N.19), the last-gasp run, and the preset with one flag off
# per mechanism, read by
# scripts/spec_profile_gate.py:
#   - the preset reproduces its own settings given as flags, byte for byte;
#   - spec_profile.txt lists every setting, and an explicit flag is kept;
#   - every router runs the preset's routing weights, CAMP-SPEC's pick (0,0,1,1), and
#     the preset with routing turned off explicitly still runs;
#   - --hopVarianceTerms is not in the preset (owner decision, N.11);
#   - every mechanism has a non-zero population summed over its three seeds (a zero in
#     all three is FAIL);
#   - with each mechanism's flag off its population is 0; the --topology=1 refusal, and
#     the preset with --fixRoutingSubjects=false refused (N.12).
# FAIL BY FINDING today: four mechanisms have no population under the preset (TECH_DEBT N.15),
# since FIXES-N26 joined it (2026-10-08): Case A fixes, arbitration pre-emptions, queue gossip
# items and grant tie-break verdicts. UWB-delivered fixes are no longer zero.
#
# Negative fixtures in scripts/spec_profile_gate_selftest.sh, built from these runs (rule 6).
printf '\n--- G24 the preset is conformant (P6) ---\n'
bash scripts/spec_profile_gate.sh "$WORK/g24" || fail G24
bash scripts/spec_profile_gate_selftest.sh "$WORK/g24" || fail G24
finish G24

# ---------------- G120: tier-2 field-error flags and the covariance trace columns
# --tofFieldSigmaM, --tofFieldBiasM (Mueller et al., ICL-GNSS 2021, doi
# 10.1109/ICL-GNSS51451.2021.9452277) and --traceCovariance. Read by scripts/tof_field_gate.py:
# the flags at their defaults change no byte; the covariance columns are appended and are the
# filter's (pxx + pyy = traceSigma); the sigma floor reaches every tier-2 fix; the bias moves
# the probe's tier-2 error by the bias and moves no random draw.
# Negative fixtures in scripts/tof_field_gate_selftest.sh (rule 6).
printf '\n--- G120 tier-2 field error and covariance trace ---\n'
bash scripts/tof_field_gate.sh "$WORK/g120" || fail G120
bash scripts/tof_field_gate_selftest.sh "$WORK/g120" || fail G120
finish G120

# ---------------- G100: --imuQuScale, the IMU increment covariance multiplier (S2 Part A, A1)
# Read by scripts/acc_a_gate.py: the flag at 1 changes no byte; at 10 the per-cycle growth of
# trace(P) on cycles without a fix is >= 5x that at 1, for tag 0 and for the subjects (both call
# sites). Negative fixtures in scripts/acc_a_gate_selftest.sh (rule 6).
printf '\n--- G100 IMU increment covariance multiplier ---\n'
bash scripts/acc_a_gate.sh "$WORK/g100" || fail G100
bash scripts/acc_a_gate_selftest.sh "$WORK/g100" || fail G100
finish G100

# ---------------- G130: --unknownStart, --traceSubjectConsistency, --measVarScale (S2-C)
# Read by scripts/unk_start_gate.py: the three flags at their defaults change no byte; the
# consistency columns are appended to the subject traces and nothing else moves; under
# --unknownStart no filter starts at its truth and range-free first rows sit at the box centre;
# --measVarScale=4 doubles the first fused cycle's RMS sigma exactly. Negative fixtures in
# scripts/unk_start_gate_selftest.sh (rule 6).
printf '\n--- G130 unknown start, subject consistency trace, range-variance multiplier ---\n'
bash scripts/unk_start_gate.sh "$WORK/g130" || fail G130
bash scripts/unk_start_gate_selftest.sh "$WORK/g130" || fail G130
finish G130

# ---------------- G131: --nlosRSource, which NLOS tag keys R and the LOS count in Step() (S2-C)
# Read by scripts/nlos_r_gate.py: 'operative' given explicitly changes no byte; 'none' leaves no
# NLOS count; 'detector' counts NLOS only on cycles the detector called NLOS, and the oracle run
# is shown to differ from it. Negative fixtures in scripts/nlos_r_gate_selftest.sh (rule 6).
printf '\n--- G131 NLOS tag source for R ---\n'
bash scripts/nlos_r_gate.sh "$WORK/g131" || fail G131
bash scripts/nlos_r_gate_selftest.sh "$WORK/g131" || fail G131
finish G131

# ---------------- G132: --acquireMinAnchors, the acquisition rule under --unknownStart (S2-C)
# Read by scripts/acq_gate.py: 0 given explicitly changes no byte; at 3 no node fixes from fewer
# than 3 ranges before its first fix from 3 or more, where the control does. Negative fixtures in
# scripts/acq_gate_selftest.sh (rule 6).
printf '\n--- G132 acquisition rule ---\n'
bash scripts/acq_gate.sh "$WORK/g132" || fail G132
bash scripts/acq_gate_selftest.sh "$WORK/g132" || fail G132
finish G132

# ---------------- G133: --acquireReinit, acquisition re-initialisation under --unknownStart (R1, N.54)
# Read by scripts/acqreinit_gate.py: false given explicitly changes no byte; true prints at most one
# ACQREINIT line per field-node filter (at least one), the control none, and tag 0's trace changes.
# Negative fixtures in scripts/acqreinit_gate_selftest.sh (rule 6).
printf '\n--- G133 acquisition re-initialisation ---\n'
bash scripts/acqreinit_gate.sh "$WORK/g133" || fail G133
bash scripts/acqreinit_gate_selftest.sh "$WORK/g133" || fail G133
finish G133

# ---------------- G134: --foliageDepthClamp, foliage depth clamped to the link length (B3f)
# Read by scripts/foliage_gate.py: false given explicitly changes no byte (probe and sim); true clamps
# (FOLIAGECLAMP firings > 0), raises UWB PDR at <= 10 m, and leaves 868 MHz probe rows >= 500 m identical.
# Negative fixtures in scripts/foliage_gate_selftest.sh (rule 6).
printf '\n--- G134 foliage depth clamp ---\n'
bash scripts/foliage_gate.sh "$WORK/g134" || fail G134
bash scripts/foliage_gate_selftest.sh "$WORK/g134" || fail G134
finish G134

# ---------------- G135: S1 --rssiRangeFromShadowing and S2 --tofErrorModel (master plan v2), via the probe
printf '\n--- G135 RSSI-from-shadowing and ToF error presets ---\n'
bash scripts/b3s_gate.sh "$WORK/g135" || fail G135
bash scripts/b3s_gate_selftest.sh "$WORK/g135" || fail G135
finish G135

# ---------------- G136: B2 --dualBaseOnDemand (master plan v2)
printf '\n--- G136 dual base on demand ---\n'
bash scripts/b2_gate.sh "$WORK/g136" || fail G136
bash scripts/b2_gate_selftest.sh "$WORK/g136" || fail G136
finish G136

# ---------------- G137: B1 --traceRanges (tag 0's per-range log)
printf '\n--- G137 per-range log ---\n'
bash scripts/rangelog_gate.sh "$WORK/g137" || fail G137
bash scripts/rangelog_gate_selftest.sh "$WORK/g137" || fail G137
finish G137

# ---------------- G138: V1 --rngKeyed (master plan v3; TECH_DEBT 1.1)
printf '\n--- G138 keyed random numbers ---\n'
bash scripts/rngkeyed_gate.sh "$WORK/g138" || fail G138
bash scripts/rngkeyed_gate_selftest.sh "$WORK/g138" || fail G138
# keyed draws are exact: moments against the ns-3 streams, every distribution law the sampler offers
./build/scratch/ns3.47-rngkeyed_dist_test-optimized || fail G138
finish G138

# ---------------- G139: V2a --nlosRangeBias (master plan v3)
printf '\n--- G139 NLOS range bias ---\n'
bash scripts/nlosbias_gate.sh "$WORK/g139" || fail G139
finish G139

# ---------------- G140: V2b --rangeErrorNoLinkLeak and --probeTerms (master plan v3)
printf '\n--- G140 868 MHz range error kept out of reception ---\n'
bash scripts/linkleak_gate.sh "$WORK/g140" || fail G140
bash scripts/linkleak_gate_selftest.sh "$WORK/g140" || fail G140
finish G140

# ---------------- G141: V3 --rangeBiasStates, --rssiSigmaLogNormal (master plan v3; TECH_DEBT N.51)
printf '\n--- G141 consider biases for correlated 868 MHz range errors ---\n'
bash scripts/consider_gate.sh "$WORK/g141" || fail G141
finish G141

# ---------------- G142: V4 --acquireParticles (master plan v3; TECH_DEBT N.54)
printf '\n--- G142 particle acquisition ---\n'
bash scripts/pfacq_gate.sh "$WORK/g142" || fail G142
finish G142

# ---------------- G144: V7 --rangeReplyPosition (master plan v3; TECH_DEBT H.2)
printf '\n--- G144 finder position carried in the ranging reply ---\n'
bash scripts/replypos_gate.sh "$WORK/g144" || fail G144
finish G144

# ---------------- G145: V5 --c2bEscalation (master plan v3; claim C2b)
printf '\n--- G145 escalation on reachability, not confidence ---\n'
bash scripts/c2b_gate.sh "$WORK/g145" || fail G145
finish G145

# ---------------- G146: V2a-2 --nlos3gppRMa (master plan v3; 3GPP TR 38.901 v17.0.0 RMa)
printf '\n--- G146 3GPP RMa LOS probability and NLOS loss ---\n'
bash scripts/nlos3gpp_gate.sh "$WORK/g146" || fail G146
finish G146

# ---------------- G147: the scope-2026-10-17 flags (B5, B6, B7, B11, C1, C2, C3, C5, B1)
printf '\n--- G147 scope flags: default identity and firing ---\n'
bash scripts/scope_flags_gate.sh "$WORK/g147" || fail G147
finish G147

# ---------------- G148: C4 --foliageP833 (scope 2026-10-17; ITU-R P.833-10 section 2.1)
printf '\n--- G148 ITU-R P.833-10 forest foliage ---\n'
bash scripts/foliage_p833_gate.sh "$WORK/g148" || fail G148
finish G148

# ---------------- G149: B2 --rssiCorrInflate (scope 2026-10-17; correlated-shadowing variance inflation)
printf '\n--- G149 868 MHz RSSI correlation inflation ---\n'
bash scripts/rssicorr_gate.sh "$WORK/g149" || fail G149
finish G149

# ---------------- G156: T2 --publishAfterStep (TECH_DEBT L.2 note): an entry carries the estimate of its own stamp
printf '\n--- G156 entry published after Step ---\n'
bash scripts/publish_after_step_gate.sh "$WORK/g156" || fail G156
finish G156

# ---------------- G157: T6 (TECH_DEBT H.3 / I.5): no adopted preset mechanism fires into a zero
printf '\n--- G157 preset mechanisms each change the output ---\n'
bash scripts/preset_efficacy_gate.sh "$WORK/g157" || fail G157
finish G157

# ---------------- G158: T41 (TECH_DEBT 5.3): current documents name only real flags; RULES.md's preset list is the code's
printf '\n--- G158 documents name real flags ---\n'
python3 scripts/doc_flags_gate.py || fail G158
printf 'A doc naming --thisFlagDoesNotExist=true.\n' > "$WORK/g158_fixture.md"
if python3 scripts/doc_flags_gate.py --docs "$WORK/g158_fixture.md" > /dev/null; then
    echo "  G158 fixture: a fake flag passed"; fail G158
else
    echo "  G158 fixture: a fake flag is refused"
fi
finish G158

# ---------------- G153: T29 --interferenceDistance (TECH_DEBT M.1): an interferer is scored at this receiver
printf '\n--- G153 interference attenuated by distance ---\n'
bash scripts/interference_distance_gate.sh "$WORK/g153" || fail G153
finish G153

# ---------------- G154: T12 --foliageScaleBounds (TECH_DEBT N.41): the foliage scaling is what the parameter file states
printf '\n--- G154 foliage scaling not capped by the clamp ---\n'
bash scripts/foliage_bounds_gate.sh "$WORK/g154" || fail G154
finish G154

# ---------------- G155: T46 --rssiRangeFromRxPower (TECH_DEBT O.9): the RSSI range carries foliage and fading
printf '\n--- G155 RSSI range from the received power ---\n'
bash scripts/rssi_rxpower_gate.sh "$WORK/g155" || fail G155
finish G155

# ---------------- G143: V6 --traceOnDemand, --onDemandCalibrate (master plan v3)
printf '\n--- G143 calibrated on-demand 2.4 GHz ---\n'
bash scripts/ondemand_cal_gate.sh "$WORK/g143" || fail G143
finish G143
# ---------------- G110: --dualBaseRelayTier, relay legs on 2.4 GHz under the dual base (S2 Part B, F1)
# Read by scripts/acc_b_gate.py: the flag given as false changes no byte or stdout line; on, tag 0's
# legs on 2.4 GHz with 868 MHz active, their admissions and the subjects' re-tiered exchanges are
# all > 0 and billed on 2.4 GHz; static_2p4 and lora_fusion are byte-identical on and off.
# Negative fixtures in scripts/acc_b_gate_selftest.sh (rule 6).
printf '\n--- G110 dual-base relay tier ---\n'
bash scripts/acc_b_gate.sh "$WORK/g110" || fail G110
bash scripts/acc_b_gate_selftest.sh "$WORK/g110" || fail G110
finish G110

# ---------------- G111: --subjectPreciseOnly, subjects fuse precise ranges without 868 MHz (S2 Part B, F2)
# Read by scripts/acc_b2_gate.py: the flag given as false changes no byte or stdout line; on, subject-
# cycles fused without 868 MHz and the ranges left out are > 0 and the subjects' traces change;
# static_2p4 and lora_fusion are byte-identical on and off. Negative fixtures in
# scripts/acc_b2_gate_selftest.sh (rule 6).
printf '\n--- G111 subject precise-only ---\n'
bash scripts/acc_b2_gate.sh "$WORK/g111" || fail G111
bash scripts/acc_b2_gate_selftest.sh "$WORK/g111" || fail G111
finish G111

# ---------------- G167: LIMITS (report/PREREG_LIMITS_2026-11-14.md): --arms=ca_tbl_two_tier and --tier1ExtraLossDb
# Read by scripts/two_tier_gate.py: the arm exists by name only (the default arms list has 6 rows, none of them it); it never
# ticks tier 2 (zero cycles, tx, rx, CAD, idle; tier-2 joules are the sleep current) on tag 0 and on every subject, and the
# same run shows ca_tbl_full using tier 2 and the arm reaching UWB, so the zero is not vacuous; the flag at 0 changes no byte;
# at +30 dB the probe's 868 MHz r80 falls and tiers 2/3 do not move. Negative fixtures in scripts/two_tier_gate_selftest.sh.
printf '\n--- G167 two-tier arm and tier-1 extra loss ---\n'
bash scripts/two_tier_gate.sh "$WORK/g167b" || fail G167
bash scripts/two_tier_gate_selftest.sh "$WORK/g167b" || fail G167
finish G167

# ---------------- G193: the ns-3 TestSuite lora-physics-engine (TECH_DEBT S). It failed 133 assertions from
# fdc0e7977 until 2026-12-10 because nothing ran it. Exit 2 (tests not configured, runner missing, suite name
# matched nothing) is ERROR, not FAIL. Negative fixtures in scripts/physics_suite_gate_selftest.sh (rule 6).
printf '\n--- G193 lora-physics-engine unit suite ---\n'
bash scripts/physics_suite_gate.sh
case $? in
    0) ;;
    1) fail G193 "lora-physics-engine suite has failing assertions" ;;
    *) gerror G193 "lora-physics-engine suite could not run (configure --enable-tests?)" ;;
esac
bash scripts/physics_suite_gate_selftest.sh || fail G193 "G193 negative fixtures"
finish G193

# ---------------- G198: --benefitArm (docs/DESIGN_DECISIONS.md section 82). The TII-1 predicted-benefit rule can drive
# ca_tbl_full / ca_tbl_no_integrity instead of fixed_threshold. Default off: V0/V1 are byte-identical to a binary built
# without the switch (needs a reference binary in BENEFIT_ARM_REF; without one that part is reported NOT RUN, not PASS),
# V2 moves only the ca_tbl row, V3 rejects a bogus value. Exit 2 (a run failed or wrote nothing) is ERROR, not FAIL.
# Negative fixtures in scripts/benefit_arm_gate_selftest.sh (rule 6).
printf '\n--- G198 --benefitArm ---\n'
bash scripts/benefit_arm_gate.sh "$PWD/build/scratch/ns3.47-ca_tbl_causal_sim-optimized" "$WORK/g198"
case $? in
    0) ;;
    1) fail G198 "--benefitArm: a switch check failed" ;;
    *) gerror G198 "--benefitArm gate could not run" ;;
esac
bash scripts/benefit_arm_gate_selftest.sh "$WORK/g198st" || fail G198 "G198 negative fixtures"
finish G198

# ---------------- G199: the two-phase switching line (docs/DESIGN_DECISIONS.md sections 83-91): TP-1 --twoPhaseFlatUntilLock, TP-2
# --twoPhaseLockLevelM2 / --twoPhaseReentryM2 / --twoPhaseExitDwell, RS-2 --caFilterReseed, DV-1 --subjDeadPollVeto*, and the log-only
# --shadowFloorVeto / --shadowFinderContact. Runs ca_tbl_zerogain_test (in no other gate) and requires a pass; every flag off is
# byte-identical to a reference binary (TWO_PHASE_REF; the REG-B binary is one; without it N0r/N1r are NOT RUN, not PASS); the TP-2
# knobs, the DV-1 sub-knobs and the shadow flags change nothing when their master is off; and on A_cur at 300 s W14 equals FT in every
# csv/json file while W8 does not (the control). Value validation is not checked: the flags do not validate (docs/TECH_DEBT.md).
# Exit 2 (a run failed or wrote nothing) is ERROR, not FAIL. Negative fixtures in scripts/two_phase_gate_selftest.sh (rule 6).
printf '\n--- G199 two-phase switching (TP-1, TP-2, RS-2, DV-1, shadow flags) ---\n'
bash scripts/two_phase_gate.sh "$PWD/build/scratch/ns3.47-ca_tbl_causal_sim-optimized" "$WORK/g199"
case $? in
    0) ;;
    1) fail G199 "two-phase switching: a check failed" ;;
    *) gerror G199 "two-phase switching gate could not run" ;;
esac
bash scripts/two_phase_gate_selftest.sh "$WORK/g199st" || fail G199 "G199 negative fixtures"
finish G199

# ---------------- G200: --maxActiveTier (MT-1, the UWB-off ablation; docs/DESIGN_DECISIONS.md section 92; report/PREREG_UWB_OFF.md). 3 (default) changes
# nothing, byte for byte against a reference binary (MT_REF; without one N0r is NOT RUN, not PASS); 2 gives zero UWB cycles and UWB transmit energy on
# the endgame, with a positive control that the default run does use UWB, a refusal count above zero, and FATAL for static_uwb and for any other value.
# Exit 2 (a run failed or wrote nothing) is ERROR, not FAIL. Negative fixtures in scripts/max_active_tier_gate_selftest.sh (rule 6).
printf '\n--- G200 maxActiveTier (MT-1) ---\n'
bash scripts/max_active_tier_gate.sh "$PWD/build/scratch/ns3.47-ca_tbl_causal_sim-optimized" "$WORK/g200"
case $? in
    0) ;;
    1) fail G200 "maxActiveTier: a check failed" ;;
    *) gerror G200 "maxActiveTier gate could not run" ;;
esac
bash scripts/max_active_tier_gate_selftest.sh "$WORK/g200st" || fail G200 "G200 negative fixtures"
finish G200

# ---------------- G201: the no-868 ablation arm (ca_tbl_no868, DD 93; report/PREREG_TIER_ABLATION.md). By arm name only: with it unselected the binary is
# byte-identical to a reference (T1_REF; without one N0r and N1r are NOT RUN, not PASS); the arm gives zero subject tier-1 cycles and still reaches UWB, with a
# positive control that ca_tbl_full does use tier 1. Exit 2 (a run failed or wrote nothing) is ERROR, not FAIL. Negative fixtures in scripts/no868_gate_selftest.sh.
printf '\n--- G201 no-868 arm (DD 93) ---\n'
bash scripts/no868_gate.sh "$PWD/build/scratch/ns3.47-ca_tbl_causal_sim-optimized" "$WORK/g201"
case $? in
    0) ;;
    1) fail G201 "no-868 arm: a check failed" ;;
    *) gerror G201 "no-868 gate could not run" ;;
esac
bash scripts/no868_gate_selftest.sh "$WORK/g201st" || fail G201 "G201 negative fixtures"
finish G201

# ------------------------------------------------------------------ summary
printf '\n\n================ GATE SUMMARY (seed=%s duration=%s) ================\n' "$SEED" "$DUR"
SUITE_BAD=0
for g in $GATE_ORDER; do
    st=${GATE_ST[$g]}
    printf '  %-4s %-6s %s\n' "$g" "$st" "${GATE_MSG[$g]:-}"
    [ "$st" = PASS ] || SUITE_BAD=1
done
if [ "${GATE_ST[G6]:-}" = FAIL ]; then
    printf '\n  G6 is FAIL BY DESIGN while pre-D1 evidence is still cited.\n'
    printf '  The remedy is baseline_v7: regenerate to NEW paths and move the citations.\n'
    printf '  Overwriting results/{causal,det_a,det_b} to make it green reintroduces the\n'
    printf '  defect e21666d removed -- a suite that rewrites the evidence it verifies.\n'
fi
if [ "${GATE_ST[G24]:-}" = FAIL ]; then
    printf '\n  G24 is FAIL BY FINDING: mechanisms with no population under the preset\n'
    printf '  (TECH_DEBT N.15). It passes when they are exercised or the owner accepts them.\n'
fi
if [ "$SUITE_BAD" -eq 0 ]; then
    printf '\n=== ALL GATES PASS (seed=%s duration=%s) ===\n' "$SEED" "$DUR"
    exit 0
fi
printf '\n=== SUITE FAILED -- see summary above ===\n'
exit 1
