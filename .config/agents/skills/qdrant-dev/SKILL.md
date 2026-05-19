---
name: qdrant-dev
description: >-
  Use for working on Qdrant code and Qdrant development workflows: implementing features
  and fixes, running unit and consensus tests, pushing and opening PRs, planning documents,
  investigating cluster incidents and which release has a fix, and Overlord,
  Qdrant's AI code review and development platform (overlord.qdrant.tech)
---

# Qdrant Dev 🚀

## Overlord

Overlord is Qdrant's AI code review and development platform at https://overlord.qdrant.tech.
When the user asks to do something on Overlord, gives an Overlord URL (`/r/…`)
or an `ovl_…` token, read [overlord.md](overlord.md) first.


## Implementation Defaults

Follow "Working on a Change" in the `dev` skill.
Use the `rust` skill for Rust code.
Use the `pr` skill for pushing and PRs, with the Qdrant rules in "PRs" below.


## Tests

Run unit tests for one crate with a filter:

```zsh
cargo nextest run -p storage --lib -E 'test(/self_removal|membership_save_failure/)'
```

Add `--features staging` for tests and code behind that feature.
`staging` enables test-only operations and failpoints in `collection`, `storage` and
`shard`; add a new staging operation when it makes a test much simpler.

Run consensus tests in `tests/consensus_tests` only when the change needs them,
usually one or two test files. They start their own cluster from
`target/debug/qdrant`. Build it first, with `staging` when the tests use staging
operations, and run only the relevant files:

```zsh
cargo build --bin qdrant --features staging
uv --project tests run --python 3.14 pytest tests/consensus_tests/test_shard_wal_delta_transfer.py -q -n 4
```

Each test writes peer logs to `consensus_test_logs/<test name>/peer_*.log`.
Read those instead of rerunning a failed test with more output.


## PRs

PRs target `dev`, and a stacked PR targets its parent branch.

Before the push, run at the head:

```zsh
cargo +nightly fmt --all
cargo clippy --workspace --all-targets -- -D warnings
```

Add `--features staging` to clippy when the branch touches code behind that feature.
Skip `sg scan` unless asked; CI runs it.

`docs/CONTRIBUTING.md#contributing-with-ai` requires two more parts in the description:

- **Commits**: list the commits oldest first with `[AI]` or `[manual]`,
  or write "All commits are [AI]." when they all are.
  Leave the list out when the user asks for no commit list
- **Prompts**: the user's prompts that led to the commits, quoted, in a collapsed block.
  Group them by commit range when that helps. Skip the user's small follow-ups
  ("ok, do it", "push") and keep the ones that set direction.
  If the work spans earlier sessions, find the prompts in the session transcripts under
  `~/.claude/projects/<project-dir>/*.jsonl`

```markdown
- [AI] Rank the sources of a WAL delta without reading their WALs
- [manual] Rename `first_index` to `tagged_from`

<details>
<summary>Prompts</summary>

> Let's plan an improvement for WAL delta transfer. ...

</details>
```

Mark a commit `[AI]` when its message has a `Co-Authored-By: Claude` trailer:

```zsh
git log --reverse --format=%H <base>.. | while read -r hash; do
  declare tag=manual
  git log -1 --format=%B $hash | rg -q '^Co-Authored-By: Claude' && tag=AI
  print -- "- [$tag] $(git log -1 --format=%s $hash)"
done
```


## Planning Directories

The user keeps planning directories under `AI/` in the repo root, one per topic,
such as `AI/consensus/`, `AI/wal-delta/` and `AI/rw-segregation/`.
Git shows `AI/` as untracked; don't stage it.
The main worktree is `~/Developer/qdrant`.

See the `tend` skill for what the files hold and how to update them.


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
