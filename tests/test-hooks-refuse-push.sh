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

HOOK_ABS="$(pwd)/$SCRIPT"

# Criterion 2: refusal cases — git push to main/master and variants are refused
refusal_cases=(
    'git push origin main'
    'git push origin master'
    'git push origin refs/heads/main'
    'git push origin HEAD:main'
    'git push -u origin main'
)

for cmd in "${refusal_cases[@]}"; do
    json="{\"tool_input\":{\"command\":\"$cmd\"}}"
    check_criterion "refused: $cmd (non-zero exit)" \
        "echo '$json' | bash '$HOOK_ABS' 2>/dev/null; [ \$? -ne 0 ]"
    check_criterion "refused: $cmd (stderr mentions pull request)" \
        "echo '$json' | bash '$HOOK_ABS' 2>&1 1>/dev/null | grep -qiE 'pull request|pr create'"
done

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All hooks-refuse-push tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
