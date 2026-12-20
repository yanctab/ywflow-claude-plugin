#!/usr/bin/env bash
# refuse-commit-on-main.sh
# Refuses git commit when the current branch is main or master.
#
# Hook event: PreToolUse
# Matcher: Bash
#
# Claude Code calls this hook before every Bash tool invocation.
# Sub-command gating (detecting "git commit") happens here.

set -euo pipefail

# Read PreToolUse JSON payload from stdin
payload=$(cat)

# Extract the command from tool_input.command
cmd=$(echo "$payload" | jq -r '.tool_input.command // ""')

# Only intercept commands that begin with "git commit"
# (allow leading env vars or "git -C <dir> commit" patterns)
if ! echo "$cmd" | grep -qE '(^|[[:space:]])git\s+(-[A-Za-z0-9_=. /"-]+\s+)*commit(\s|$)'; then
    exit 0
fi

# Only act inside a git work tree
if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    exit 0
fi

# Determine the current branch (symbolic-ref works even with no commits)
branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "")

# Refuse if on main or master
if [[ "$branch" == "main" || "$branch" == "master" ]]; then
    echo "Refused: cannot commit directly to '$branch'." >&2
    echo "Create a feature branch first: git checkout -b <slice-branch>" >&2
    exit 2
fi

exit 0
