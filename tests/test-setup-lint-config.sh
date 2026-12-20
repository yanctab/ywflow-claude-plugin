#!/bin/bash

# Test suite for make setup and hook-based plugin validation
# Validates that claude is installed locally via make setup, that make lint
# is CI-safe (no claude dependency), and that the pre-push hook gates
# claude plugin validate before any push.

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

# Criterion 1: make setup installs the claude CLI
check_criterion 'Makefile setup installs claude CLI via install.sh' \
    "grep -q 'install.sh' Makefile && grep -q 'claude' Makefile"

# Criterion 2: make setup installs gh when absent
check_criterion 'Makefile setup installs gh when absent' \
    "grep -q 'command -v gh' Makefile"

# Criterion 3: make lint does NOT require claude (CI-safe)
check_criterion 'Makefile lint target does not invoke claude plugin validate' \
    "! grep -q 'claude plugin validate' Makefile"

# Criterion 4: ci.yml does NOT install claude CLI
check_criterion '.github/workflows/ci.yml does not install claude CLI' \
    "! grep -q 'install.sh' .github/workflows/ci.yml"

# Criterion 5: release.yml does NOT install claude CLI
check_criterion '.github/workflows/release.yml does not install claude CLI' \
    "! grep -q 'install.sh' .github/workflows/release.yml"

# Criterion 6: tests/fixtures/broken-frontmatter.md exists with malformed YAML frontmatter
check_criterion 'tests/fixtures/broken-frontmatter.md exists' \
    "test -f tests/fixtures/broken-frontmatter.md"

# Criterion 7: pre-push hook script exists and runs claude plugin validate
check_criterion 'hooks/pre-push-lint-validate.sh exists and runs claude plugin validate .' \
    "test -f hooks/pre-push-lint-validate.sh && grep -q 'claude plugin validate' hooks/pre-push-lint-validate.sh"

# Criterion 8: hooks.json wires the pre-push hook
check_criterion 'hooks/hooks.json wires pre-push-lint-validate.sh' \
    "grep -q 'pre-push-lint-validate.sh' hooks/hooks.json"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All setup/lint config tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
