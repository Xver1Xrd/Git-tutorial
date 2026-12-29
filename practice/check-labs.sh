#!/usr/bin/env bash
# Изолированная проверка Git на учебных данных. Никаких сетевых вызовов.
set -euo pipefail
export GIT_CONFIG_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null
export LC_ALL=C GIT_TERMINAL_PROMPT=0
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_COMMON_DIR GIT_CONFIG_COUNT GIT_CONFIG_PARAMETERS
tmp=$(mktemp -d "${TMPDIR:-/tmp}/git-tutorial.XXXXXXXX")
trap 'rm -rf -- "$tmp"' EXIT
count=0
check() { if ! "$@"; then printf 'FAIL: %s\n' "$*" >&2; exit 1; fi; count=$((count+1)); }
eq() { [[ "$1" == "$2" ]]; }
identity() { git config --local user.name Student; git config --local user.email student@example.invalid; git config --local commit.gpgSign false; }
git init -q -b main "$tmp/lab"
cd "$tmp/lab"
identity
printf '# Project\n' > README.md
git add README.md
git commit -qm "docs: initialize"
check eq "$(git status --short)" ""
check eq "$(git rev-list --count HEAD)" 1
printf 'version=1\n' > app.conf
git add app.conf
printf 'version=2\n' > app.conf
check eq "$(git status --short)" "AM app.conf"
git commit -qm "feat: config"
check eq "$(git show HEAD:app.conf)" "version=1"
check eq "$(cat app.conf)" "version=2"
git add app.conf
git commit -qm "chore: update config"
check eq "$(git show HEAD:app.conf)" "version=2"
printf '.env\n*.log\nbuild/\n' > .gitignore
printf 'EXAMPLE_ONLY=true\n' > .env
git check-ignore -q .env
git add .gitignore
git commit -qm "chore: ignore"
check eq "$(git ls-files .env)" ""
check eq "$(git status --short)" ""
check eq "$(git log -1 --format=%s -S 'version=2' -- app.conf)" "chore: update config"
# FF merge
git switch -qc feature/docs
printf 'detail\n' >> README.md
git commit -qam "docs: details"
tip=$(git rev-parse HEAD)
git switch -q main
git merge --ff-only -q feature/docs
check eq "$(git rev-parse HEAD)" "$tip"
git branch -d feature/docs >/dev/null
# Real conflict and abort
printf 'color=blue\n' > theme.conf
git add theme.conf; git commit -qm "feat: theme"
git switch -qc feature/theme
printf 'color=green\n' > theme.conf
git commit -qam "feat: green"
git switch -q main
printf 'color=orange\n' > theme.conf
git commit -qam "feat: orange"
if git merge feature/theme >/dev/null 2>&1; then echo 'Expected conflict' >&2; exit 1; fi
check grep -q '^<<<<<<<' theme.conf
git merge --abort
check eq "$(cat theme.conf)" "color=orange"
if git merge feature/theme >/dev/null 2>&1; then echo 'Expected conflict' >&2; exit 1; fi
printf 'color=orange\n' > theme.conf
git add theme.conf
git commit -qm "merge: resolve theme"
check eq "$(git show -s --format=%P HEAD | wc -w | tr -d ' ')" 2
check eq "$(git status --short)" ""
git branch -d feature/theme >/dev/null
# Two clients and non-fast-forward
git init -q --bare --initial-branch=main "$tmp/remote.git"
git remote add origin "$tmp/remote.git"
git push -qu origin main
git clone -q "$tmp/remote.git" "$tmp/peer"
(
 cd "$tmp/peer"; identity
 printf 'peer\n' > peer.txt
 git add peer.txt; git commit -qm "docs: peer"
 git push -q
)
printf 'local\n' > local.txt
git add local.txt; git commit -qm "docs: local"
if git push -q >/dev/null 2>&1; then echo 'Expected rejection' >&2; exit 1; fi
count=$((count+1))
old=$(git rev-parse HEAD)
git fetch -q origin
git rebase -q origin/main
check test "$(git rev-parse HEAD)" != "$old"
git push -q
(
 cd "$tmp/peer"; git pull --ff-only -q
 check test -f local.txt
 check test -f peer.txt
 check eq "$(git rev-parse HEAD)" "$(git -C "$tmp/lab" rev-parse HEAD)"
)
# use parent checks, since subshell counters are isolated
check eq "$(git -C "$tmp/peer" rev-parse HEAD)" "$(git rev-parse HEAD)"
check test -f "$tmp/peer/local.txt"
check test -f peer.txt
# Cherry-pick, restore, reset, reflog, stash, revert
git switch -qc fix/notice
printf 'notice\n' > notice.txt
git add notice.txt; git commit -qm "fix: notice"
git switch -q main; git cherry-pick fix/notice >/dev/null
check eq "$(cat notice.txt)" notice
printf 'draft\n' > recovery.txt
git add recovery.txt; git restore --staged -- recovery.txt
check eq "$(cat recovery.txt)" draft
check eq "$(git status --short recovery.txt)" "?? recovery.txt"
git add recovery.txt; git commit -qm "docs: recovery sample"
saved=$(git rev-parse HEAD)
git branch backup/recovery
git reset --soft HEAD~1
check eq "$(git status --short recovery.txt)" "A  recovery.txt"
check eq "$(git reflog -1 --format=%H HEAD@{1})" "$saved"
git switch -qc rescue/recovery backup/recovery
check eq "$(git rev-parse HEAD)" "$saved"
check eq "$(git status --short)" ""
printf 'temporary\n' > temp-note.txt
git stash push -qu -m practice
check test ! -e temp-note.txt
git stash apply -q 'stash@{0}'
check eq "$(cat temp-note.txt)" temporary
git stash drop -q 'stash@{0}'
rm -- temp-note.txt
git revert --no-edit "$saved" >/dev/null
check test ! -e recovery.txt
check eq "$(git rev-parse HEAD~1)" "$saved"
# Actual binary search
printf 'OK\n' > state.txt
git add state.txt; git commit -qm "test: good baseline"
good=$(git rev-parse HEAD)
printf 'documentation\n' >> README.md; git commit -qam "docs: before bug"
printf 'FAIL\n' > state.txt; git commit -qam "bug: regression"
bad=$(git rev-parse HEAD)
printf 'more docs\n' >> README.md; git commit -qam "docs: after bug"
cat > "$tmp/state-test" <<'TEST'
#!/bin/sh
test "$(cat state.txt)" = OK
TEST
chmod +x "$tmp/state-test"
git bisect start >/dev/null
git bisect bad >/dev/null
git bisect good "$good" >/dev/null
git bisect run "$tmp/state-test" > "$tmp/bisect.log"
check eq "$(git rev-parse refs/bisect/bad)" "$bad"
git bisect reset >/dev/null 2>&1
printf 'OK\n' > state.txt; git commit -qam "fix: regression"
check "$tmp/state-test"
git tag -a v1.0.0 -m "Test release"
check eq "$(git rev-parse 'v1.0.0^{}')" "$(git rev-parse HEAD)"
git archive --format=tar --output="$tmp/release.tar" v1.0.0
tar -tf "$tmp/release.tar" > "$tmp/archive-list"
check grep -qx state.txt "$tmp/archive-list"
check test -z "$(grep -E '^\.git(/|$)' "$tmp/archive-list" || true)"
git worktree add -qb hotfix "$tmp/hotfix" HEAD
check eq "$(git branch --show-current)" rescue/recovery
check eq "$(git -C "$tmp/hotfix" branch --show-current)" hotfix
git worktree remove "$tmp/hotfix"
check test ! -e "$tmp/hotfix"
check eq "$(git status --short)" ""
printf '\nPASS: %d checks completed in isolated repositories.\n' "$count"
