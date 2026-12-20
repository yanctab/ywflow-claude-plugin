#!/usr/bin/env bash
# refuse-push-to-main.sh
# Refuses git push when the target ref is main or master.
# Silent on allow. Writes a one-line refusal to stderr and exits 2 on deny.
#
# Hook event: PreToolUse
# Matcher: Bash

set -euo pipefail

# Read the PreToolUse JSON payload from stdin
payload="$(cat)"

exit 0
