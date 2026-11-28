---
name: qdrant-dev
description: >-
  Use for working on Qdrant code and Qdrant development workflows: implementing features
  and fixes, running unit and consensus tests, planning documents, investigating cluster
  incidents and which release has a fix, and Overlord, Qdrant's AI code review and
  development platform (overlord.qdrant.tech)
---

# Qdrant Dev 🚀

## Overlord

Overlord is Qdrant's AI code review and development platform at https://overlord.qdrant.tech.
When the user asks to do something on Overlord, gives an Overlord URL (`/r/…`)
or an `ovl_…` token, read [overlord.md](overlord.md) first.


## Implementation Defaults

The user wants to see the direction of a change before anyone spends time validating it.
Unless the request says otherwise:

- Split the work into small commits that each do one thing (see the `git` skill).
  Put a decision the user might want to change into its own commit
- Ask before decisions you are unsure about and the user would care about.
  Uncertain details in tests don't need a question.
  Ask in plain words: the options, and what each one changes
- Write tests only when they are small, until the user approves the implementation
- Run only the tests that check what you are changing, with a `nextest` filter.
  Don't run the full unit test suite and don't run integration tests,
  apart from one or two targeted consensus tests when the change needs them
- Check only the head of the branch, not every commit. This overrides the per-commit
  validation in the `dev` skill. CI runs the full suite at the head
- Commit, then stop and report. Push only when asked

Use the `rust` skill for Rust code and the `qdrant-pr` skill for pushing and PRs.


## Tests

Run unit tests for one crate with a filter:

```zsh
cargo nextest run -p storage --lib -E 'test(/self_removal|membership_save_failure/)'
```

Add `--features staging` for tests and code behind that feature.
`staging` enables test-only operations and failpoints in `collection`, `storage` and
`shard`; add a new staging operation when it makes a test much simpler.

Consensus tests in `tests/consensus_tests` start their own cluster from
`target/debug/qdrant`. Build it first, with `staging` when the tests use staging
operations, and run only the relevant files:

```zsh
cargo build --bin qdrant --features staging
uv --project tests run --python 3.14 pytest tests/consensus_tests/test_shard_wal_delta_transfer.py -q -n 4
```

Each test writes peer logs to `consensus_test_logs/<test name>/peer_*.log`.
Read those instead of rerunning a failed test with more output.


## Planning Directories

The user keeps untracked planning directories in the repo root, one per topic,
such as `consensus/`, `wal-delta/` and `rw-segregation/`.
Git never sees them; don't stage them.

- `plan.md` describes the design, what is done and what remains. It is the living document
- Sibling files hold one subtopic, such as `wal-delta/source-selection.md`
- `<topic>-prompt.md` is a task written for another agent;
  "read and execute `<file>`" means follow it as the task
- `<topic>-report.md` is the result of an investigation, often for another agent to read

When the user says a PR is merged and asks to update the plan:

1. Move finished work into a short "done" summary with PR numbers, and drop what no longer
   applies
2. Merge facts from subtopic files and reports that are still useful into `plan.md`
3. Copy every file you remove or shrink into `<dir>/.backup/<YYYY-MM-DD>-<reason>/` first

When working in a worktree, write reports into the planning directory of the main worktree
(`~/Developer/qdrant/<dir>/`), not the worktree's copy.


## Cluster Manager

Qdrant Cloud drives resharding, shard transfers and peer removal through the cluster
manager. Its source is in `~/Developer/qdrant-cluster-manager` (read-only).
When a bug needs a specific sequence of consensus operations, check whether the cluster
manager can produce that sequence before judging how likely the bug is in practice.


## Releases

Releases are tags named `vX.Y.Z`. PRs are squash-merged into `dev`, and each subject ends
with the PR number, such as `(#11691)`. Patch releases cherry-pick commits,
so a fix can have a different hash in a release than in `dev`.

```zsh
git tag -l 'v1.2*' --sort=-creatordate | head                 # recent releases
git log --oneline v1.18.3..dev                                # changes since a release
git log --oneline --fixed-strings --grep='(#10932)' v1.19.2   # is a PR in a release
git show v1.20.0:lib/collection/src/hash_ring.rs              # code at a release
```

To answer "is this a known bug, and is it fixed": check the planning documents first,
then the commits since the customer's release, then decide whether each fix is released
or only in `dev`.
