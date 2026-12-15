#!/usr/bin/env bash
# Self-check for gunwt, run against a throwaway repo: tests/git-unworktree.sh
ZAPSH_DIR=$(cd "$(dirname "$0")/.." && pwd)
. "$ZAPSH_DIR/aliases/git.sh"
set -eo pipefail # after sourcing: git.sh's unalias fails when there is nothing to unalias

tmp=$(cd "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$tmp"' EXIT
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t

main="$tmp/main repo"
wt="$tmp/work tree"
git init --quiet -b main "$main"
cd "$main"
echo base > file && git add file && git commit --quiet -m base

check() { echo "ok   $1"; }
die() { echo "FAIL $1" >&2; exit 1; }
# gunwt must fail and leave feature/x checked out in the worktree
refuses() {
    ! gunwt "${@:2}" 2>/dev/null || die "$1: should have refused"
    [[ $(git -C "$wt" branch --show-current) == feature/x ]] || die "$1: worktree lost its branch"
    check "refuses: $1"
}

git worktree add --quiet -b feature/x "$wt"
(cd "$wt" && echo feature > file && git commit --quiet -am feature)

refuses "branch already in the main checkout"
refuses "unknown branch" feature
touch "$wt/new"; refuses "untracked file in the worktree" feature/x; rm "$wt/new"
git worktree lock "$wt"; refuses "locked worktree" feature/x; git worktree unlock "$wt"
echo conflict > file; refuses "conflicting change in the main checkout" feature/x; git checkout --quiet file

mkdir "$wt/sub" && cd "$wt/sub"
gunwt 2>/dev/null
[[ $PWD == "$main" && ! -e $wt && $(git branch --show-current) == feature/x && $(cat file) == feature ]] ||
    die "from inside the worktree"
check "from inside the worktree"

git checkout --quiet main
git worktree add --quiet "$wt" feature/x
mkdir sub && cd sub
gunwt feature/x 2>/dev/null
[[ $PWD == "$main/sub" && ! -e $wt && $(git branch --show-current) == feature/x ]] || die "by name from the main checkout"
check "by name from the main checkout"
