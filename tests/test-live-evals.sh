#!/bin/bash

# The live evals cost money: `make test` never starts them, `make eval` does.
# A stand-in for claude notes how it is called, so nothing here calls Claude.

ERRORS=0

check_criterion() {
    local name="$1"
    local check="$2"

    if eval "$check"; then
        echo "PASS: $name"
    else
        echo "FAIL: $name"
        ERRORS=$((ERRORS + 1))
    fi
}

tmp="$(mktemp -d)" || exit 1
trap 'rm -rf "${tmp:?}"' EXIT

# this runs under `make test`: nothing of that make reaches the ones below
unset MAKEFLAGS MFLAGS MAKELEVEL

# with: a claude that only notes its arguments; without: no claude at all
mkdir "$tmp/with" "$tmp/without"
cat > "$tmp/with/claude" <<'CLAUDE'
#!/bin/sh
printf '%s\n' "$*" >> "$CLAUDE_LOG"
exit "${CLAUDE_EXIT:-0}"
CLAUDE
chmod +x "$tmp/with/claude"
for tool in bash sh env dirname ls make jq realpath; do
    ln -s "$(command -v "$tool")" "$tmp/without/$tool"
done
export CLAUDE_LOG="$tmp/claude.log"
: > "$CLAUDE_LOG"

evals_started() {
    grep -c '^plugin eval' "$CLAUDE_LOG"
}

# every script of `make test` but this one; whether they pass is not asked here
scripts="$(make -n test | grep -oE 'tests/test-[a-z-]+\.sh' | grep -v 'tests/test-live-evals.sh')"
check_criterion "make test checks the structure of the eval cases" \
    "grep -qx 'tests/test-evals.sh' <<< \"\$scripts\""
for script in $scripts; do
    PATH="$tmp/with:$PATH" bash "$script" > /dev/null 2>&1
done
check_criterion "no script of make test starts the live evals" "[ \"\$(evals_started)\" = 0 ]"

CLAUDE_EXIT=1 PATH="$tmp/with:$PATH" bash tests/test-evals.sh > "$tmp/out-with" 2>&1
status_with=$?
PATH="$tmp/without" bash tests/test-evals.sh > "$tmp/out-without" 2>&1
status_without=$?
check_criterion "the check of the eval cases passes with and without claude" \
    "[ $status_with -eq 0 ] && [ $status_without -eq 0 ]"
check_criterion "and says the same" "diff '$tmp/out-with' '$tmp/out-without'"

# make eval
: > "$CLAUDE_LOG"
PATH="$tmp/with:$PATH" make eval > "$tmp/out" 2>&1
status=$?
check_criterion "make eval runs the live evals once" \
    "[ $status -eq 0 ] && [ \"\$(evals_started)\" = 1 ] && grep -q '^plugin eval tests/evals/' '$CLAUDE_LOG' || { cat '$tmp/out'; false; }"
check_criterion "make eval says that it calls Claude and costs money" \
    "grep -q 'call Claude and cost money' '$tmp/out'"

CLAUDE_EXIT=1 PATH="$tmp/with:$PATH" make eval > "$tmp/out" 2>&1
status=$?
check_criterion "make eval fails when an eval fails" "[ $status -ne 0 ] && [ \"\$(evals_started)\" = 2 ]"

PATH="$tmp/without" make eval > "$tmp/out" 2>&1
status=$?
check_criterion "make eval without claude stops and says why" \
    "[ $status -ne 0 ] && grep -q 'claude is not installed' '$tmp/out' && ! grep -q 'cost money' '$tmp/out' || { cat '$tmp/out'; false; }"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All live eval tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
