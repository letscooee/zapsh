#!/usr/bin/env bash
# Turn a worktree's branch back into a normal one: check it out in the main checkout and remove the worktree.
# Refuses if the worktree has local changes or is locked.
#
# Usage: gunwt [branch]
#   branch  Defaults to the branch of the worktree you're in
#
# The main checkout's path is written to fd 3 when it is open (the gunwt shell function cds there).
set -eo pipefail

usage() { echo "Usage: gunwt [branch]"; }
fail() { echo -e "${RED:-}$*${NONE:-}" >&2; exit 1; }

case $1 in
    -h|--help) usage; exit 0 ;;
    -*) usage >&2; exit 1 ;;
esac

git rev-parse --git-dir >/dev/null 2>&1 || fail "Not inside a git repository"

branch=${1:-$(git branch --show-current)}
[[ -n $branch ]] || fail "Not on a branch (detached HEAD); pass one explicitly"
git show-ref --quiet --verify "refs/heads/$branch" || fail "No local branch named [$branch]"

# Forget worktrees whose folders no longer exist; their branches are already normal ones
git worktree prune

here=$(git rev-parse --show-toplevel)
main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')
worktree=$(git for-each-ref --format='%(worktreepath)' "refs/heads/$branch")

[[ -n $worktree ]] || fail "[$branch] isn't checked out in a worktree; it's already a normal branch"
[[ $worktree != "$main" ]] || fail "[$branch] is already in the main checkout $main"

[[ ! -e $(git -C "$worktree" rev-parse --git-path locked) ]] ||
    fail "Worktree $worktree is locked, so something may be using it. Unlock it first: git worktree unlock \"$worktree\""
changes=$(git -C "$worktree" status --porcelain)
[[ -z $changes ]] || fail "Worktree $worktree has local changes. Commit or stash them first:\n$changes"

# Git allows a branch in one worktree at a time: release it, and take it back if the main checkout can't switch
git -C "$worktree" checkout --quiet --detach
if ! git -C "$main" checkout --quiet "$branch"; then
    git -C "$worktree" checkout --quiet "$branch"
    fail "Couldn't check out [$branch] in $main. Nothing was changed."
fi

git -C "$main" worktree remove "$worktree" ||
    fail "[$branch] is now checked out in $main, but worktree $worktree couldn't be removed"

echo -e "${GREEN:-}[$branch] is now checked out in $main; removed worktree $worktree${NONE:-}"
[[ $here == "$main" ]] || { echo "$main" >&3; } 2>/dev/null || echo "cd \"$main\""
