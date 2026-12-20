#!/bin/bash

# Test suite for make setup and make lint configuration
# Verifies that the Makefile and CI workflows contain the required tool install and validate steps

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

# Criterion 3: make lint runs claude plugin validate .
check_criterion 'Makefile lint target runs claude plugin validate .' \
    "grep -q 'claude plugin validate' Makefile"

# Criterion 4: ci.yml installs claude CLI before make lint/make test
check_criterion '.github/workflows/ci.yml installs claude CLI' \
    "grep -q 'install.sh' .github/workflows/ci.yml"

# Criterion 5: release.yml installs claude CLI before make lint/make test
check_criterion '.github/workflows/release.yml installs claude CLI' \
    "grep -q 'install.sh' .github/workflows/release.yml"

# Criterion 6: tests/fixtures/broken-frontmatter.md exists with malformed YAML frontmatter
check_criterion 'tests/fixtures/broken-frontmatter.md exists' \
    "test -f tests/fixtures/broken-frontmatter.md"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All setup/lint config tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
