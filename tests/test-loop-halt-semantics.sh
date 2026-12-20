#!/bin/bash

# Test suite for loop-orchestrator halt semantics (issue #129)
# Statically asserts that agents/loop-orchestrator.md documents
# all five halt conditions, cost-ceiling flags, idempotency algorithm,
# cost accumulation, and halt summary shape.

FILE="agents/loop-orchestrator.md"
ERRORS=0

check_criterion() {
    local name="$1"
    local check="$2"

    if eval "$check"; then
        echo "PASS: $name"
        return 0
    else
        echo "FAIL: $name"
        ERRORS=$((ERRORS + 1))
        return 1
    fi
}

# ── Criterion 1: all five halt conditions are enumerated ─────────────────────

check_criterion 'halt condition: red-tests-twice (or equivalent)' \
    "grep -qi 'red-tests-twice\|red.*tests.*twice\|tests.*fail.*twice\|twice.*red' '$FILE'"

check_criterion 'halt condition: make-lint-unrecoverable (or lint-unrecoverable)' \
    "grep -qi 'make-lint-unrecoverable\|lint.*unrecoverable\|unrecoverable.*lint\|lint.*halt' '$FILE'"

check_criterion 'halt condition: review-cap (or review-iteration-cap)' \
    "grep -qi 'review-cap\|review.*cap\|review.*iteration.*cap\|review.*limit' '$FILE'"

check_criterion 'halt condition: idempotency' \
    "grep -qi 'idempoten' '$FILE'"

check_criterion 'halt condition: cost-ceiling' \
    "grep -qi 'cost.ceiling\|cost ceiling' '$FILE'"

# ── Criterion 9: test script wired into make test ────────────────────────────

check_criterion 'tests/test-loop-halt-semantics.sh is in the Makefile test target' \
    "grep -q 'test-loop-halt-semantics.sh' Makefile"

# ── Criterion 7: idempotency-halt.md grader exists ───────────────────────────

IDEMPOTENCY_GRADER="tests/evals/loop-orchestrator/graders/idempotency-halt.md"

check_criterion 'tests/evals/loop-orchestrator/graders/idempotency-halt.md exists' \
    "[ -f '$IDEMPOTENCY_GRADER' ]"

check_criterion 'idempotency-halt grader has type: llm frontmatter' \
    "grep -q 'type: llm' '$IDEMPOTENCY_GRADER'"

check_criterion 'idempotency-halt grader describes idempotency halt scenario' \
    "grep -qi 'idempoten' '$IDEMPOTENCY_GRADER'"

# ── Criterion 8: cost-ceiling-halt.md grader exists ──────────────────────────

COST_GRADER="tests/evals/loop-orchestrator/graders/cost-ceiling-halt.md"

check_criterion 'tests/evals/loop-orchestrator/graders/cost-ceiling-halt.md exists' \
    "[ -f '$COST_GRADER' ]"

check_criterion 'cost-ceiling-halt grader has type: llm frontmatter' \
    "grep -q 'type: llm' '$COST_GRADER'"

check_criterion 'cost-ceiling-halt grader covers no-flag case' \
    "grep -qi 'no.*flag\|without.*flag\|absent.*flag\|flag.*absent\|no.*ceiling.*flag' '$COST_GRADER'"

check_criterion 'cost-ceiling-halt grader covers flag-set case' \
    "grep -qi 'with.*flag\|flag.*set\|ceiling.*loop\|cost.ceiling.loop' '$COST_GRADER'"

# ── Criterion 5: halt summary shape documented ───────────────────────────────

check_criterion 'halt summary: slice title mentioned' \
    "grep -qi 'slice.*title\|title.*slice\|halted.*slice\|slice.*halted' '$FILE'"

check_criterion 'halt summary: halting condition mentioned' \
    "grep -qi 'halting condition\|halt.*condition\|condition.*halt' '$FILE'"

check_criterion 'halt summary: completed-slice list mentioned' \
    "grep -qi 'completed.slice\|slices.*completed\|completed.*before.*halt\|list.*complet' '$FILE'"

# ── Criterion 4: per-slice and per-loop cost accumulation documented ─────────

check_criterion 'cost accumulation across issue-runner invocations described' \
    "grep -qi 'issue.runner.*cost\|cost.*issue.runner' '$FILE'"

check_criterion 'cost accumulation across pr-reviewer invocations described' \
    "grep -qi 'pr.reviewer.*cost\|cost.*pr.reviewer' '$FILE'"

check_criterion 'cost-ceiling halt fires only when corresponding flag is set' \
    "grep -qi 'corresponding.*flag\|flag.*fires\|only.*when.*flag\|fires.*only.*when' '$FILE'"

# ── Criterion 3: idempotency comparison algorithm documented ─────────────────

check_criterion 'idempotency: strip whitespace normalisation described' \
    "grep -qi 'strip.*whitespace\|whitespace.*strip' '$FILE'"

check_criterion 'idempotency: lowercase normalisation described' \
    "grep -qi 'lowercase\|lower.case\|lower case' '$FILE'"

check_criterion 'idempotency: strip line/column numbers described' \
    "grep -qi 'line.*column\|column.*line\|strip.*line\|strip.*column' '$FILE'"

check_criterion 'idempotency: compare as sets/strings across consecutive reviews' \
    "grep -qi 'consecutive\|identical.*set\|set.*identical' '$FILE'"

# ── Criterion 2: both cost-ceiling flags documented + "no defaults/inactive" ──

check_criterion 'cost-ceiling flag --cost-ceiling-slice documented' \
    "grep -q -- '--cost-ceiling-slice' '$FILE'"

check_criterion 'cost-ceiling flag --cost-ceiling-loop documented' \
    "grep -q -- '--cost-ceiling-loop' '$FILE'"

check_criterion '"no defaults" prose present (or equivalent)' \
    "grep -qi 'no default' '$FILE'"

check_criterion '"inactive" prose present (without flag)' \
    "grep -qi 'inactive' '$FILE'"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All loop halt-semantics tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
