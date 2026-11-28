#!/bin/zsh

# Create a worktree in `.worktree/<name>` of the current repository, on branch <name>,
# and copy the agent settings (`.claude`, `.codex`) from the main worktree into it.
#
# Usage: qwt.sh <name> [<base>]
#
# <base> defaults to `dev`. If branch <name> already exists, the worktree checks it out
# and <base> is ignored.

set -euo pipefail

function main {
  if [[ $# -lt 1 || $# -gt 2 || -z $1 ]]; then
    print -u2 "usage: ${self:t} <name> [<base>]"
    return 2
  fi

  declare name=$1 base=${2:-dev}
  declare main=${$(git rev-parse --path-format=absolute --git-common-dir):h}
  declare tree=$main/.worktree/$name

  if [[ -e $tree ]]; then
    print -u2 "worktree path already exists: $tree"
    return 1
  fi

  if git -C $main show-ref --verify --quiet refs/heads/$name; then
    git -C $main worktree add $tree $name
  else
    git -C $main worktree add -b $name $tree $base
  fi

  for dir in .claude .codex; do
    [[ -d $main/$dir ]] && rsync -a --exclude worktrees --exclude .cc-writes $main/$dir $tree/
  done

  print $tree
}

self=$0 main $@
