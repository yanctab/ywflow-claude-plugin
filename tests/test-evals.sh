#!/bin/bash

# The structure of the eval cases. The live evals themselves run with
# `make eval`, since they call Claude and cost money.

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

# Criterion 1: eval case directories and prompt files must exist
check_criterion 'tests/evals/issue-runner/prompt.md exists' \
    "[ -f 'tests/evals/issue-runner/prompt.md' ]"
check_criterion 'tests/evals/prd-researcher/prompt.md exists' \
    "[ -f 'tests/evals/prd-researcher/prompt.md' ]"
check_criterion 'tests/evals/issue-slicer/prompt.md exists' \
    "[ -f 'tests/evals/issue-slicer/prompt.md' ]"

check_criterion 'tests/evals/issue-runner grader file exists' \
    "ls tests/evals/issue-runner/graders/*.md >/dev/null 2>&1"
check_criterion 'tests/evals/prd-researcher grader file exists' \
    "ls tests/evals/prd-researcher/graders/*.md >/dev/null 2>&1"
check_criterion 'tests/evals/issue-slicer grader file exists' \
    "ls tests/evals/issue-slicer/graders/*.md >/dev/null 2>&1"
check_criterion 'tests/evals/pr-reviewer/prompt.md exists' \
    "[ -f 'tests/evals/pr-reviewer/prompt.md' ]"
check_criterion 'tests/evals/pr-reviewer grader file exists' \
    "ls tests/evals/pr-reviewer/graders/*.md >/dev/null 2>&1"
check_criterion 'tests/evals/loop-orchestrator/prompt.md exists' \
    "[ -f 'tests/evals/loop-orchestrator/prompt.md' ]"
check_criterion 'tests/evals/loop-orchestrator grader file exists' \
    "ls tests/evals/loop-orchestrator/graders/*.md >/dev/null 2>&1"

echo ""
if [ $ERRORS -gt 0 ]; then
    echo "$ERRORS structural check(s) failed."
    exit 1
fi

echo "Structural checks passed."
