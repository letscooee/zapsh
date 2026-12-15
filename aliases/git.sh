#!/usr/bin/env bash

# Use base from https://github.com/ohmyzsh/ohmyzsh/tree/master/plugins/git#aliases

# Branch/tag/commit related
## Reset all changes including the untracked changes (keeps .claude/ folders)
alias gr='git reset --hard && git clean -fd -e .claude/'
## Delete last commit
alias gdc='git reset --soft HEAD~1'

alias gcp='git cherry-pick'
alias gco='git checkout'
alias gs='git status'
alias gd='git diff --color'
alias gdel='git push origin --delete'
alias gsu='git submodule update --init'

# Cleaning related
#alias gclean='git clean -fd'
alias gdelrbr='git remote prune origin'
## Clean everything - uncommitted changes, untracked files, stale remote refs, merged branches and their worktrees
alias grepoclean='gr && gdelrbr && gbprune'

# Tag related
alias gt='git tag'
alias gta='git tag -a'
#alias gts='git tag --sort=creatordate'
alias gts='git for-each-ref --format="%(color:bold yellow)%(refname:short) %(color:bold blue)%(creatordate) %(color:bold red)%(*authorname)" refs/tags'
## Delete a tag locally and from remote if available
alias gtd='$ZAPSH_DIR/libexec/git-delete-tag.sh'

# Branch related
alias gb='git branch'
## Delete the local branch and remote tracking branch (useful when remote branch was rebased)
# shellcheck disable=SC2142
alias gbD='deleteBranch() { gb -D "$1" || true && gb -Dr origin/"$1" }; deleteBranch'
## Delete local branches merged (or squash-merged) into main, removing their clean worktrees
alias gbprune='$ZAPSH_DIR/libexec/git-prune-merged.sh'
## Checkout to a new branch/tag (pull the branch/tag from remote if not available)
# A function, not an alias, so it can cd into a worktree that already has the branch checked out
unalias gc 2>/dev/null
gc() {
    local dir
    dir=$("$ZAPSH_DIR/libexec/git-checkout.sh" "$@" 3>&1 1>&2) || return
    [[ -z $dir ]] || cd "$dir"
}
## Turn a worktree's branch into a normal one: check it out in the main checkout and remove the worktree
# A function, not an alias, so it can cd out of the worktree it removes
gunwt() {
    local dir
    dir=$("$ZAPSH_DIR/libexec/git-unworktree.sh" "$@" 3>&1 1>&2) || return
    [[ -z $dir ]] || cd "$dir"
}

# Remote operation related
alias gpush='$ZAPSH_DIR/libexec/git-push-pull.sh push'
alias gpull='$ZAPSH_DIR/libexec/git-push-pull.sh pull'
alias gpta='git push --tags'
alias gremotes='git remote -v'

# Stash related
alias gstl='git stash list --pretty=format:"%C(red)%h%C(reset) - %C(dim yellow)(%C(bold magenta)%gd%C(dim yellow))%C(reset) %<(70,trunc)%s %C(green)(%cD) %C(bold blue)<%an>%C(reset)"'

# Log related
alias gl='git log'
alias gl1="git log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)'"
alias gl2="git log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ad)%C(reset) %C(white)%s%C(reset) %C(dim white)- %an%C(reset)%C(bold yellow)%d%C(reset)'"
alias gl3="git log --pretty=format:'%Cred%ad%Creset %C(yellow)%h%Creset by %C(bold blue)%an%Creset, %s' --date=iso | sort -r | less"
alias glone='git log --graph --pretty=oneline --abbrev-commit'

# Rebase related
alias gbase='git rebase'
alias gbasec='git rebase --continue'
alias gbasea='git rebase --abort'
