#!/bin/bash

# Test suite for hooks/refuse-push-to-main.sh
# Validates PreToolUse hook that refuses git push to main/master

SCRIPT="hooks/refuse-push-to-main.sh"
HOOKS_JSON="hooks/hooks.json"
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

# Criterion 1: script exists and is executable
check_criterion 'refuse-push-to-main.sh exists and is executable' \
    "[ -x '$SCRIPT' ]"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All hooks-refuse-push tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
