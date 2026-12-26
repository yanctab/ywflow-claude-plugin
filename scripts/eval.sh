#!/usr/bin/env bash
# The live evals: they call Claude, so `make test` leaves them out.
set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v claude > /dev/null 2>&1; then
    echo "claude is not installed, and the live evals need it: run make setup" >&2
    exit 1
fi

echo "The live evals call Claude and cost money. Two runs can score differently."
echo ""
claude plugin eval tests/evals/ --trust-plugin --no-publish --allow-tools Bash Write Edit
echo ""
echo "All live evals passed."
