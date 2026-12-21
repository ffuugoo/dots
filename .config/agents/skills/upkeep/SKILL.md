---
name: upkeep
description: >-
  Use when the user runs /upkeep: rebase the current branch, named branches or all
  in-progress branches onto their base, autosquash fixups and update their PRs
disable-model-invocation: true
---

# Upkeep 🧹

<!-- WIP: draft, to be refined -->

Bring branches up to date with their base branch and their PRs.
See the `git` skill for the commands and the `pr` skill for pushing to PRs.


## Which Branches

- `/upkeep`: the current branch
- `/upkeep <branch>…`: the named branches
- `/upkeep all`: every local branch with commits that are not in the base branch
  and a commit in the last few weeks.
  List the branches and confirm before starting

The base is `dev` in Qdrant and the default branch elsewhere.
A stacked branch is based on its parent branch;
rebase the top of the stack with `--update-refs`.


## Per Branch

1. Check the PR: `gh pr view <branch> --json number,state,headRefOid,baseRefName,url`.
   If the PR is merged or closed, don't rebase.
   Report it and offer to delete the local branch
2. Before rebasing, compare the local branch with the PR head (`origin/<branch>`):
   the same, ahead, behind or diverged.
   For a diverged branch, `git range-diff` shows whether the changes are the same
3. Rebase onto the base, as "Checks During a Rebase" in the `git` skill describes
4. If the branch has `fixup!` commits, ask whether to autosquash them
5. Push with `git push --force-with-lease` when the PR exists
   and the local branch had the same changes as the PR head before the rebase
6. Otherwise don't push:
   - The local branch has changes the PR doesn't: list them and ask what to push
   - The PR head has commits the local branch doesn't: report them
   - No PR exists: report the branch

A branch checked out in another worktree has to be rebased in that worktree.
If the sandbox blocks it, give the user the commands to run.


## Report

One line per branch: rebased, conflicts resolved, autosquashed, pushed,
or skipped and why. Then list the questions that are waiting for the user.
