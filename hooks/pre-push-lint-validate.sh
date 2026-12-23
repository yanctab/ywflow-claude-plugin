#!/usr/bin/env bash
# pre-push-lint-validate.sh
# Runs claude plugin validate on the repo before any git push, when the
# repo is a Claude Code plugin or marketplace (it has a manifest in
# .claude-plugin/). Other repos are not touched.
# Blocks the push and prints validation errors if it fails.
#
# Hook event: PreToolUse
# Matcher: Bash

set -euo pipefail

payload="$(cat)"
command="$(printf '%s' "$payload" | jq -r '.tool_input.command // ""')"

# Only gate on git push invocations
if ! printf '%s' "$command" | grep -qE '^(env[[:space:]]+[^=]+=\S+[[:space:]]+)*git(\s+-C\s+\S+)?\s+push(\s|$)'; then
    exit 0
fi

# Resolve repo root (works inside a worktree too)
repo_root="$(git rev-parse --show-toplevel 2>/dev/null || true)"
if [[ -z "$repo_root" ]]; then
    exit 0
fi

# Only plugin and marketplace repos have something to validate
if [[ ! -f "$repo_root/.claude-plugin/plugin.json" && ! -f "$repo_root/.claude-plugin/marketplace.json" ]]; then
    exit 0
fi

output="$(cd "$repo_root" && claude plugin validate . 2>&1)" || {
    echo "Refused: claude plugin validate failed — fix errors before pushing:" >&2
    echo "$output" >&2
    exit 2
}

exit 0
