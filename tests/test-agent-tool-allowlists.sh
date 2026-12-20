#!/bin/bash

# Test: agent frontmatter tool allowlists are narrowed to only the
# subcommands each agent actually invokes.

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

# Extract YAML frontmatter between the first pair of --- delimiters
get_frontmatter() {
    local file="$1"
    awk '/^---$/{c++; if(c==2) exit} c==1 && !/^---$/{print}' "$file"
}

# ── pr-creator: only git push and gh pr create are used ──────────────────────

check_criterion 'agents/pr-creator.md declares tools: Bash(git push *), Bash(gh *)' \
    "get_frontmatter agents/pr-creator.md | grep -q '^tools: Bash(git push \*), Bash(gh \*)$'"

# ── test-runner: only make test is used ──────────────────────────────────────

check_criterion 'agents/test-runner.md declares tools: Bash(make test)' \
    "get_frontmatter agents/test-runner.md | grep -q '^tools: Bash(make test)$'"

# ── lint-checker: only make lint is used ─────────────────────────────────────

check_criterion 'agents/lint-checker.md declares tools: Bash(make lint)' \
    "get_frontmatter agents/lint-checker.md | grep -q '^tools: Bash(make lint)$'"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All agent tool-allowlist tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
