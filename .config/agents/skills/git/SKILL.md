---
name: git
description: >-
  Use when committing, staging, rebasing, reordering or squashing commits, making fixup
  commits, managing stacked branches or worktrees, or when exact Git behavior matters
---

# Git 🌳

## Man Pages

When exact behavior matters, pick the page from [INDEX.md](INDEX.md)
and render it with `MANWIDTH=100 man <page> | col -bx`.


## Before Changing Anything

Check the current branch with `git branch --show-current` before every commit, rebase or
`branch -f`. The user switches branches and worktrees between requests,
so a branch name from earlier in the session may be wrong.

Stage the exact paths a commit is about: `git add path/a.rs path/b.rs`.
Never use `git add -A`, `git add .` or `git add <dir>`.
The tree holds untracked scratch that must stay out of commits:
`WIP/`, `*.bak.rs`, `*.wip.rs` and planning directories such as `consensus/`.
Before committing, check `git status --short` and confirm the staged set matches the subject.

The user often has their own edits in the tree, staged or unstaged.
Keep them as they are unless asked.
If they clearly belong to the change being committed, say so and ask,
or include them when the user said to.


## Review Modes

The user picks how a change lands. Common phrasings:

- "keep it unstaged", "let me review": edit the files, don't stage or commit
- "commit, don't push": commit, then stop and report the commit
- "do the edits unstaged, I staged mine": the user's edits are in the index;
  `git diff` shows only your edits, so the user can review them separately
- "check my edits": see the `dev` skill

When the user says "commit" without more detail on a branch under review,
use a fixup when a commit on the branch fits, and a plain commit otherwise.


## Commit Series

The user reviews branches commit by commit.
Make each commit one change that can be read, reverted or reworked on its own.
Put a decision the user might want to change into its own commit.
Prefer more small commits over fewer mixed ones.

Every commit should compile. Clippy and tests only need to pass at the head,
unless the user asks for more; `#[expect(dead_code)]` is fine in the middle of a series
when it allows a cleaner split.

After rewriting history only to reorganize it (reorder, squash, move hunks),
check that `git diff <old-head> HEAD` is empty and show `git log --oneline <base>..`.


## Fixups

To change lines that a commit on the branch introduced:

1. Find the commit: `git log --oneline -L<start>,<end>:<file> <base>..HEAD`,
   or `git blame <base>..HEAD -- <file>`
2. Commit with `git commit --fixup=<hash> -- <paths>`
3. If no commit on the branch touched or relates to these lines, make a plain commit on top

Don't autosquash until the user asks. When asked, autosquash without an editor:

```zsh
GIT_SEQUENCE_EDITOR=: git rebase -q -i --autosquash <base>
```

To turn a `WIP` commit at the tip into a fixup, amend it:
`git commit --amend -m "fixup! <target subject>"`.

`<base>` is `dev` for a branch made off `dev`, and the parent branch for a stacked branch.
Use `git merge-base` when unsure.


## Reordering and Moving Changes

Reorder without an interactive editor by writing the todo list to a file first.
Git appends the todo path to the editor command, so `cp` works as the editor:

```zsh
print -l "pick 9964c1916a" "pick d8960c7737" "fixup 461e952d67" "pick cf5b838660" > "$todo"
GIT_SEQUENCE_EDITOR="cp $todo" git rebase -i <base>
```

To move changes from commit A into commit B: stop at A with `edit`,
take the changes out with `git restore -s HEAD~ -- <paths>` and `git commit --amend`,
then commit them as `fixup! B` and autosquash.
If B comes before A and A depends on those lines, expect a conflict and resolve it
so both commits keep compiling.


## Rebasing Onto `dev`

Update local `dev` first: `git fetch origin dev:dev`.
This fails if `dev` is checked out in some worktree;
then use `git fetch origin dev` and rebase onto `origin/dev`.
Use `--autostash` if the user has unstaged edits, and report if the stash doesn't apply cleanly.

For stacked branches, rebase the top branch with `--update-refs`,
so the branches below it move too.

Qdrant squash-merges PRs. After the lower branch of a stack is merged,
its commits on `dev` have new hashes, so rebase only the upper branch's own commits:

```zsh
git rebase --onto dev <old-lower-branch-tip> <upper-branch>
```


## Worktrees

Worktrees live in `.worktree/<name>` in the Qdrant repo, which Git ignores.
A branch can be checked out in only one worktree; check `git worktree list` before
checking out a branch another agent may be working on.

The sandbox makes `.git/worktrees` read-only, apart from worktrees the current session
created. So `git worktree add` and `remove`, and commits or rebases inside a worktree
the user made, fail there with "Operation not permitted".
Give the user the exact command to run with `!` instead of retrying.

To create a worktree, suggest `! qwt.sh <name> [<base>]`. It creates `.worktree/<name>`
on branch `<name>` (off `dev` by default, or the existing branch),
and copies `.claude` and `.codex` from the main worktree.
To remove one, suggest `! git worktree remove .worktree/<name>`.
