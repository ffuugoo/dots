---
name: git
description: >-
  Use when staging or committing changes, rebasing, reordering or squashing commits,
  making fixup commits, managing stacked branches or worktrees, when exact Git behavior matters,
  or when `fetch`, `pull` or `push` fails on SSH key access.
---

# Git 🌳

This skill covers the Git commands.
The `dev` skill decides what goes into a commit and when to commit.

## Man Pages

When exact behavior matters, pick the page from [INDEX.md](INDEX.md).


## Before Changing Anything

Check the current branch with `git branch --show-current` before every commit, rebase or
`branch -f`. The user switches branches and worktrees between requests,
so a branch name from earlier in the session may be wrong.

Stage the exact paths a commit is about: `git add path/a.rs path/b.rs`.
Never use `git add -A`, `git add .` or `git add <dir>`.
The tree might hold untracked scratch that must stay out of commits:
planning files and directories such as `AI/`, `WIP/`, `*.bak.rs` and `*.wip.rs`.
Before committing, check `git status --short` and confirm the staged set matches the subject.

The user often has their own edits in the tree, staged or unstaged.
Keep them as they are unless asked.
If they clearly belong to the change being committed, say so and ask,
or include them when the user said to.


## Fixups

To change lines that a commit on the branch introduced:

1. Find the commit: `git log --oneline -L<start>,<end>:<file> <base>..HEAD`,
   or `git blame <base>..HEAD -- <file>`
2. Commit with `git commit --fixup=<hash> -m '<what the fix does>' -- <paths>`

`-m` adds the description as the body of the fixup commit.
Autosquash drops it, so the description is there only for review.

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

After rewriting history only to reorganize it (reorder, squash, move hunks),
check that `git diff <old-head> HEAD` is empty and show `git log --oneline <base>..`.


## Checks During a Rebase

After a rebase without conflicts, check only the head.
When a commit conflicts, resolve the conflict, run checks, then continue the rebase.
Check the head at the end. If it fails, look for a wrong conflict resolution
or for code that changed without a conflict. Don't recheck every commit.
See "Checks" in the `dev` skill for what to run.


## Rebasing Onto `dev`

Update local `dev` first: `git fetch origin dev:dev`.
This fails if `dev` is checked out in some worktree;
then use `git fetch origin dev` and rebase onto `origin/dev`.
Use `--autostash` if the user has unstaged edits, and report if the stash doesn't apply cleanly.

For stacked branches, rebase the top branch with `--update-refs`,
so the branches below it move too.

When the repo squash-merges PRs, after the lower branch of a stack is merged,
its commits on `dev` have new hashes, so rebase only the upper branch's own commits:

```zsh
git rebase --onto dev <old-lower-branch-tip> <upper-branch>
```


## SSH Access

`fetch`, `pull` and `push` reach GitHub over SSH.
The sandbox blocks private keys in `~/.ssh`,
so `ssh` should authenticate through `ssh-agent`.

On macOS, launchd starts `ssh-agent` on demand when something connects to its socket.
The socket moves on every boot (`/var/run/com.apple.launchd.<random>/Listeners`),
so the simplest way to allow it is to allow all Unix sockets in `~/.claude/settings.json`:

```json
{ "sandbox": { "network": { "allowAllUnixSockets": true } } }
```

The user adds keys in their own terminal: a sandboxed `ssh-add` can't read private keys,
and adding a key may prompt for its passphrase.

```zsh
ssh-add --apple-use-keychain ~/.ssh/id_ed25519   # add a key, save passphrase in keychain
ssh-add --apple-load-keychain                    # re-add keychain keys, e.g. after a reboot
```

When a remote operation fails with `Permission denied (publickey)` or an agent error,
run `ssh-add -l` to find the cause and tell the user how to fix it.

Don't retry the operation, switch the remote to HTTPS, or edit the sandbox settings.

- `Error connecting to agent: Operation not permitted`:
  The sandbox blocks the agent socket, the user should allow it in the sandbox settings.
- `Could not open a connection to your authentication agent`,
  or `Error connecting to agent: No such file or directory`:
  No agent runs at `$SSH_AUTH_SOCK`, the user should start one.
- `The agent has no identities.`: 
  The agent runs but holds no keys, the user should add them.

After the fix, `ssh-add -l` lists the keys and `ssh -T git@github.com` greets the user.
