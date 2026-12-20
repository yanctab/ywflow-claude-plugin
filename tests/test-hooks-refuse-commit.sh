#!/bin/bash
# test-hooks-refuse-commit.sh
# Tests for PreToolUse hook that refuses git commit on main/master.
#
# Covers all acceptance criteria for issue #81.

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

# ── Criterion 1: script exists and is executable ──────────────────────────────

check_criterion 'hooks/refuse-commit-on-main.sh exists and is executable' \
    "[ -x 'hooks/refuse-commit-on-main.sh' ]"

# ── Criteria 5 & 6: hooks.json declares PreToolUse Bash matcher ───────────────

HOOKS_JSON="hooks/hooks.json"

check_criterion 'hooks.json has a PreToolUse array' \
    "jq -e '.hooks.PreToolUse | type == \"array\"' '$HOOKS_JSON' > /dev/null"

check_criterion 'hooks.json PreToolUse has a Bash matcher entry' \
    "jq -e '.hooks.PreToolUse[] | select(.matcher == \"Bash\")' '$HOOKS_JSON' > /dev/null"

check_criterion 'hooks.json PreToolUse Bash entry references refuse-commit-on-main.sh' \
    "jq -r '.hooks.PreToolUse[] | select(.matcher == \"Bash\") | .hooks[0].command' '$HOOKS_JSON' | grep -q 'refuse-commit-on-main.sh'"

check_criterion 'hooks.json PreToolUse Bash entry uses \${CLAUDE_PLUGIN_ROOT}' \
    "jq -r '.hooks.PreToolUse[] | select(.matcher == \"Bash\") | .hooks[0].command' '$HOOKS_JSON' | grep -q '\${CLAUDE_PLUGIN_ROOT}'"

check_criterion 'hooks.json PostToolUse entry for Edit|Write|MultiEdit is unchanged' \
    "jq -e '.hooks.PostToolUse[] | select(.matcher == \"Edit|Write|MultiEdit\") | .hooks[0].command' '$HOOKS_JSON' | grep -q 'post-edit-lint.sh'"

# ── Behavioural tests ─────────────────────────────────────────────────────────

HOOK="hooks/refuse-commit-on-main.sh"
HOOK_ABS="$(realpath "$HOOK")"
PAYLOAD_COMMIT='{"tool_name":"Bash","tool_input":{"command":"git commit -m x"}}'
PAYLOAD_STATUS='{"tool_name":"Bash","tool_input":{"command":"git status"}}'

# Helper: create a tmp git repo on a named branch
make_git_repo() {
    local dir="$1"
    local branch="$2"
    git -C "$dir" init -q
    # Set branch to desired name explicitly
    git -C "$dir" symbolic-ref HEAD "refs/heads/$branch"
}

# Criterion 2a: git commit on main → exit 2 with branch name in stderr
TMPDIR_MAIN=$(mktemp -d)
make_git_repo "$TMPDIR_MAIN" "main"
# Run from inside the tmp git repo
exit_result_main=$(cd "$TMPDIR_MAIN" && echo "$PAYLOAD_COMMIT" | bash "$HOOK_ABS" 2>&1; echo "___EXIT:$?")
exit_code_main=$(echo "$exit_result_main" | grep '___EXIT:' | sed 's/.*___EXIT://')
stderr_main=$(echo "$exit_result_main" | grep -v '___EXIT:')

check_criterion 'git commit on main exits 2' \
    "[ '$exit_code_main' = '2' ]"

check_criterion 'git commit on main stderr mentions branch name "main"' \
    "echo '$stderr_main' | grep -q 'main'"

check_criterion 'git commit on main stderr mentions git checkout -b' \
    "echo '$stderr_main' | grep -q 'git checkout -b'"

rm -rf "$TMPDIR_MAIN"

# Criterion 2b: git commit on master → exit 2
TMPDIR_MASTER=$(mktemp -d)
make_git_repo "$TMPDIR_MASTER" "master"
exit_result_master=$(cd "$TMPDIR_MASTER" && echo "$PAYLOAD_COMMIT" | bash "$HOOK_ABS" 2>&1; echo "___EXIT:$?")
exit_code_master=$(echo "$exit_result_master" | grep '___EXIT:' | sed 's/.*___EXIT://')
stderr_master=$(echo "$exit_result_master" | grep -v '___EXIT:')

check_criterion 'git commit on master exits 2' \
    "[ '$exit_code_master' = '2' ]"

check_criterion 'git commit on master stderr mentions branch name "master"' \
    "echo '$stderr_master' | grep -q 'master'"

rm -rf "$TMPDIR_MASTER"

# Criterion 3: non-git-commit command on main → exit 0
TMPDIR_MAIN2=$(mktemp -d)
make_git_repo "$TMPDIR_MAIN2" "main"
exit_result_status=$(cd "$TMPDIR_MAIN2" && echo "$PAYLOAD_STATUS" | bash "$HOOK_ABS" 2>&1; echo "___EXIT:$?")
exit_code_status=$(echo "$exit_result_status" | grep '___EXIT:' | sed 's/.*___EXIT://')

check_criterion 'non-git-commit command on main exits 0' \
    "[ '$exit_code_status' = '0' ]"

rm -rf "$TMPDIR_MAIN2"

# Criterion 4: git commit on feature branch → exit 0
TMPDIR_FEAT=$(mktemp -d)
make_git_repo "$TMPDIR_FEAT" "feat/my-feature"
exit_result_feat=$(cd "$TMPDIR_FEAT" && echo "$PAYLOAD_COMMIT" | bash "$HOOK_ABS" 2>&1; echo "___EXIT:$?")
exit_code_feat=$(echo "$exit_result_feat" | grep '___EXIT:' | sed 's/.*___EXIT://')

check_criterion 'git commit on feature branch exits 0' \
    "[ '$exit_code_feat' = '0' ]"

rm -rf "$TMPDIR_FEAT"

# Criterion 7 (from Files section): outside a git worktree exits 0
TMPDIR_NOGIT=$(mktemp -d)
exit_result_nogit=$(cd "$TMPDIR_NOGIT" && echo "$PAYLOAD_COMMIT" | bash "$HOOK_ABS" 2>&1; echo "___EXIT:$?")
exit_code_nogit=$(echo "$exit_result_nogit" | grep '___EXIT:' | sed 's/.*___EXIT://')

check_criterion 'git commit outside git work tree exits 0' \
    "[ '$exit_code_nogit' = '0' ]"

rm -rf "$TMPDIR_NOGIT"

# ── Summary ───────────────────────────────────────────────────────────────────

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All hook tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
