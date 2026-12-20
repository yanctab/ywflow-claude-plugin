#!/usr/bin/env bash
# post-edit-lint.sh
# Runs make lint after Claude edits a source file.
# Silent on success. On failure, writes the errors to stderr and exits 2 so Claude sees them.
#
# Hook event: PostToolUse
# Matcher: Edit|Write|MultiEdit
#
# To install: add to .claude/settings.json hooks section or via /hooks

set -euo pipefail

# Only run if a Makefile exists with a lint target
if [[ ! -f "Makefile" ]]; then
    exit 0
fi

if ! grep -q "^lint:" Makefile 2>/dev/null; then
    exit 0
fi

# Run lint, capture output. The command runs inside `if` so that `set -e`
# does not end the script before the failure is reported.
if output=$(make lint 2>&1); then
    # Silent on success: nothing added to context
    exit 0
fi

# PostToolUse hooks reach Claude only through stderr with exit code 2
echo "Lint failed after file edit:" >&2
echo "$output" >&2
exit 2
