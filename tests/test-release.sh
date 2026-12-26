#!/bin/bash

# The two steps of a release, through the make targets, on a copy of the repo
# whose origin is a local bare clone and whose gh only notes what it was asked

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

repo="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)" || exit 1
trap 'rm -rf "${tmp:?}"' EXIT

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid
# this runs under `make test`: nothing of that make reaches the ones below
unset GIT_CONFIG_COUNT MAKEFLAGS MFLAGS MAKELEVEL VERSION

mkdir -p "$tmp/bin"
cat > "$tmp/bin/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >> "$GH_LOG"
GH
chmod +x "$tmp/bin/gh"
export PATH="$tmp/bin:$PATH" GH_LOG="$tmp/gh.log" CHECK_LOG="$tmp/check.log"

# the pretend origin is a bare clone of a seed repo, whose lint and test only
# note which version they saw
git init -q -b main "$tmp/seed"
mkdir -p "$tmp/seed/scripts" "$tmp/seed/.claude-plugin"
cp "$repo/Makefile" "$tmp/seed/"
printf 'lint test:\n\t@echo "$@ $$(jq -r .version .claude-plugin/plugin.json)" >> "$$CHECK_LOG"; test -z "$$CHECK_FAILS"\n' \
    >> "$tmp/seed/Makefile"
cp "$repo"/scripts/release*.sh "$tmp/seed/scripts/"
echo '{ "name": "demo", "version": "2.0.5" }' > "$tmp/seed/.claude-plugin/plugin.json"
git -C "$tmp/seed" add -A
git -C "$tmp/seed" commit -qm "start"
git clone -q --bare "$tmp/seed" "$tmp/origin.git"
# and it refuses a push to main, so that no script under test can make one
printf '#!/bin/sh\n! grep -q " refs/heads/main$"\n' > "$tmp/origin.git/hooks/pre-receive"
chmod +x "$tmp/origin.git/hooks/pre-receive"
git clone -q "$tmp/origin.git" "$tmp/work"
cd "$tmp/work" || exit 1

origin() {
    git -C "$tmp/origin.git" "$@"
}

version_on() {
    origin show "$1:.claude-plugin/plugin.json" | jq -r .version
}

# step 1: the version pull request
main_before="$(origin rev-parse main)"

echo minor | CHECK_FAILS=1 make release > "$tmp/out" 2>&1
status=$?
check_criterion "a release whose checks fail pushes nothing and opens nothing" \
    "[ $status -ne 0 ] && [ \"\$(origin for-each-ref --format='%(refname)')\" = refs/heads/main ] && [ ! -e '$GH_LOG' ]"
rm -f "${CHECK_LOG:?}"

echo minor | make release > "$tmp/out" 2>&1
status=$?

check_criterion "make release ends well" "[ $status -eq 0 ] || { cat '$tmp/out'; false; }"
check_criterion "lint and test run on the new version" \
    "[ \"\$(xargs < '$CHECK_LOG')\" = 'lint 2.1.0 test 2.1.0' ]"
check_criterion "it puts the new version on a branch of its own" \
    "[ \"\$(version_on chore/release-v2.1.0)\" = 2.1.0 ]"
check_criterion "it opens a pull request for that branch against main" \
    "grep -q '^pr create --base main --head chore/release-v2.1.0 --title chore(release): bump version to v2.1.0 ' '$GH_LOG'"
check_criterion "main in the origin is unchanged" \
    "[ \"\$(origin rev-parse main)\" = $main_before ]"
check_criterion "it sets no tag" "[ -z \"\$(origin tag)\" ]"
check_criterion "it leaves the checkout as it was, with no worktree of its own" \
    "[ -z \"\$(git status --porcelain)\" ] && [ \"\$(git rev-parse HEAD)\" = $main_before ] && [ \"\$(git worktree list | wc -l)\" -eq 1 ]"

# step 2: the tag on the merged commit
tag_commit() {
    origin rev-parse -q --verify "refs/tags/$1^{commit}"
}

refused() {
    ! make release-tag ${1:+"VERSION=$1"} > "$tmp/out" 2>&1 && grep -q "$2" "$tmp/out" || { cat "$tmp/out"; false; }
}

check_criterion "a version that is not merged is refused" \
    "refused 2.1.0 'origin/main has version 2.0.5, not 2.1.0' && [ -z \"\$(origin tag)\" ]"

# the version of the checkout is no stand-in for the one to release
check_criterion "make release-tag without a version is refused" \
    "refused '' 'Usage: make release-tag VERSION=X.Y.Z' && [ -z \"\$(origin tag)\" ]"

# the squash merge, and another one after it, made inside the origin
merge() {
    local commit
    commit="$(origin commit-tree "$1" -p main -m "$2")"
    origin update-ref refs/heads/main "$commit"
}
merge 'chore/release-v2.1.0^{tree}' "chore(release): bump version to v2.1.0 (#1)"
released="$(origin rev-parse main)"
merge 'main^{tree}' "a later change (#2)"

check_criterion "another version than the merged one is refused" \
    "refused 2.2.0 'origin/main has version 2.1.0, not 2.2.0' && [ -z \"\$(origin tag)\" ]"

# the checkout still has the old version
make release-tag VERSION=2.1.0 > "$tmp/out" 2>&1
status=$?
check_criterion "make release-tag ends well" "[ $status -eq 0 ] || { cat '$tmp/out'; false; }"
check_criterion "it tags the commit that brought the version to main" \
    "[ \"\$(tag_commit v2.1.0)\" = $released ]"
check_criterion "a tag that exists is refused" "refused 2.1.0 'the tag v2.1.0 exists'"

git tag -d v2.1.0 > /dev/null 2>&1
check_criterion "a tag that exists only in the origin is refused" \
    "refused 2.1.0 'the tag v2.1.0 exists' && [ \"\$(tag_commit v2.1.0)\" = $released ]"

origin tag -d v2.1.0 > /dev/null 2>&1
git tag v2.1.0
check_criterion "a tag that exists only in the checkout is refused" \
    "refused 2.1.0 'the tag v2.1.0 exists' && [ -z \"\$(origin tag)\" ]"

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "All release tests passed."
    exit 0
else
    echo "$ERRORS test(s) failed."
    exit 1
fi
