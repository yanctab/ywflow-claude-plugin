#!/bin/bash

# Test suite for ywflow.yaml plugin reference (issue #59)
# Validates that the plugin field is updated to ywflow and
# the ${plugin} interpolation sites are preserved.

YWFLOW_YAML="ywflow.yaml"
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

# Criterion 1: line 6 reads "plugin: ywflow"
check_criterion 'ywflow.yaml line 6 reads "plugin: ywflow"' \
    "[ \"\$(sed -n '6p' '$YWFLOW_YAML')\" = '  plugin: ywflow' ]"

# Criterion 2: the four \${plugin} interpolation sites on lines 32, 49, 67, 84 are untouched
check_criterion 'ywflow.yaml line 32 contains ${plugin} interpolation' \
    "grep -q '\${plugin}' <(sed -n '32p' '$YWFLOW_YAML')"

check_criterion 'ywflow.yaml line 49 contains ${plugin} interpolation' \
    "grep -q '\${plugin}' <(sed -n '49p' '$YWFLOW_YAML')"

check_criterion 'ywflow.yaml line 67 contains ${plugin} interpolation' \
    "grep -q '\${plugin}' <(sed -n '67p' '$YWFLOW_YAML')"

check_criterion 'ywflow.yaml line 84 contains ${plugin} interpolation' \
    "grep -q '\${plugin}' <(sed -n '84p' '$YWFLOW_YAML')"

# Criterion 3: no stale yanct-claude-plugin reference remains in the plugin field
check_criterion 'ywflow.yaml has no "plugin: yanct-claude-plugin" line' \
    "! grep -q '^  plugin: yanct-claude-plugin$' '$YWFLOW_YAML'"

# Criterion 4: review-pr workflow exists and accepts a PR URL
check_criterion 'ywflow.yaml has a review-pr workflow' \
    "grep -q '^  review-pr:' '$YWFLOW_YAML'"

check_criterion 'ywflow.yaml review-pr workflow accepts a url argument' \
    "grep -A 10 '^  review-pr:' '$YWFLOW_YAML' | grep -q 'url'"

# Criterion 5: execute.accepts list is unchanged (still contains url)
check_criterion 'ywflow.yaml execute workflow accepts url (unchanged)' \
    "grep -A 10 '^  execute:' '$YWFLOW_YAML' | grep -q 'url'"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All ywflow.yaml tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
