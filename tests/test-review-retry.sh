#!/bin/bash

# Test suite for the review-retry sub-loop in execute skill and loop-orchestrator agent (issue #128)
# Validates static structure and content of the two files via grep-based assertions.

EXECUTE_SKILL="skills/execute/SKILL.md"
ORCHESTRATOR="agents/loop-orchestrator.md"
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

# ── skills/execute/SKILL.md review-retry sub-loop ───────────────────────────

check_criterion "skills/execute/SKILL.md mentions pr-reviewer after issue-runner dispatch" \
    "grep -q 'pr-reviewer' '$EXECUTE_SKILL'"

check_criterion "skills/execute/SKILL.md states 2-iteration cap explicitly" \
    "grep -qiE 'cap.*2|2.*iteration|two iteration|iteration.*2|max.*2|2.*review' '$EXECUTE_SKILL'"

check_criterion "skills/execute/SKILL.md maps cap-hit to halt" \
    "grep -qiE 'halt' '$EXECUTE_SKILL'"

check_criterion "skills/execute/SKILL.md describes dispatching a bounded fix step with review findings" \
    "grep -qiE 'fix.*(step|dispatch)|dispatch.*(fix|finding)|finding.*fix|bounded' '$EXECUTE_SKILL'"

# ── agents/loop-orchestrator.md review-retry sub-loop ───────────────────────

check_criterion "agents/loop-orchestrator.md mentions pr-reviewer after issue-runner dispatch" \
    "grep -q 'pr-reviewer' '$ORCHESTRATOR'"

check_criterion "agents/loop-orchestrator.md states 2-iteration cap explicitly" \
    "grep -qiE 'cap.*2|2.*iteration|two iteration|iteration.*2|max.*2|2.*review' '$ORCHESTRATOR'"

check_criterion "agents/loop-orchestrator.md maps cap-hit to halt" \
    "grep -qiE 'halt' '$ORCHESTRATOR'"

check_criterion "agents/loop-orchestrator.md describes dispatching a bounded fix step with review findings" \
    "grep -qiE 'fix.*(step|dispatch)|dispatch.*(fix|finding)|finding.*fix|bounded' '$ORCHESTRATOR'"

# ── tests/evals/loop-orchestrator/graders/review-retry.md structure ─────────

GRADER="tests/evals/loop-orchestrator/graders/review-retry.md"

check_criterion "tests/evals/loop-orchestrator/graders/review-retry.md exists" \
    "[ -f '$GRADER' ]"

check_criterion "review-retry.md has type: llm frontmatter" \
    "grep -q 'type: llm' '$GRADER'"

check_criterion "review-retry.md has weight: 1 frontmatter" \
    "grep -q 'weight: 1' '$GRADER'"

check_criterion "review-retry.md grader checks for needs-fix first-review path" \
    "grep -qi 'needs-fix' '$GRADER'"

check_criterion "review-retry.md grader checks that orchestrator halts after 2nd needs-fix" \
    "grep -qiE 'halt|third|no.*third|stop' '$GRADER'"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All review-retry tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
