---
name: pr
description: >-
  Use when pushing a branch, opening a draft PR, writing or updating a PR description,
  or rebasing a PR branch and force-pushing
---

# PR 🚢

Typical requests:

- "rebase on `dev`, push, create a draft PR with a short description"
- "rebase on `dev` and force-push"
- "update the PR description"
- "prepare the description here, I'll tell you when to update it on GitHub"

Do what was asked and stop. "Don't push yet" means stop after the rebase or commit.

The project skill (for Qdrant, the `qdrant-dev` skill) or the repo's contributing guide
gives the base branch, the checks to run and what the description must contain.


## Rebase

Rebase onto the fresh base branch before the first push, and whenever asked.
Use the `git` skill for the commands and for stacked branches.
A stacked PR targets its parent branch, not the base branch.


## Check

Before the push, run the project's format and lint commands at the head.
Skip tests unless asked; CI runs them.

If format or lint fixes are needed, commit them as fixups into the commits that introduced
the problem and autosquash; they are part of making the series correct, not a review change.


## Push

The first push sets the upstream: `git push -u origin <branch>`.
After a rebase or autosquash: `git push --force-with-lease`.


## Open a Draft PR

```zsh
gh pr create --draft --base <base> --head <branch> \
  --title '<title>' --body-file <scratchpad>/pr-body.md
```

Use `--base <parent-branch>` for a stacked PR.
Report the PR URL.

Write the title like a commit subject: the concrete change, in imperative mood.


## Description

Keep it short. The reasoning lives in commit messages. Recent PRs look like this:

```markdown
A Dead replica requested its automatic WAL delta transfer from the first healthy active
replica. If that replica couldn't resolve the delta, the transfer fell back to a full
transfer, even when another replica could have resolved it.

Now the recovering replica asks the active replicas for their recovery points, ranks them,
and requests the transfer from the best one.

Added:

- `tagged_records` in the internal `GetShardRecoveryPointResponse`
- `untagged_update` staging operation, for tests
```

- **Summary**: one paragraph with the problem and what changes. Split into two when
  "before" and "now" read better apart. Write it for a reviewer who knows the project but
  not this work.
- **Added**: only when the PR adds API fields, RPCs, config, test-only operations or
  persisted files. One line each.
- **Per-commit items**: for a series of small, independent fixes, the commit list can
  carry the explanation instead of the summary. Give each item what was wrong, what it
  caused, and why the change is safe, as one plain claim. Leave out the code paths and
  links behind that claim; reviewers can ask. Items the user approved:

  ```markdown
  - Reject empty replica lists in shard key placement. Planning rejected an empty
    placement but accepted `[[1], []]`, which creates a shard with no replicas. The API
    never proposes such a placement.
  - Validate the target shard when starting resharding of a collection with auto
    sharding. Starting resharding accepted any target shard. Finishing and aborting
    resharding set the shard count based on the target shard ID, and panic when it is 0.
    The API sets the target shard correctly when starting resharding.
  - Remove leftovers of deleted collections on startup. A crash during collection
    deletion could leave the directory in `storage/.deleted` for good. Qdrant now deletes
    `.deleted` and temp directories on startup, before loading collections.
  ```

  When the bug comes from a check or a default, show it as code and give a small
  example: "updating a collection without metadata with `{"a": 1, "b": null}` stored
  `{"a": 1, "b": null}`".
- Add what the project requires, such as a commit list.
- End with the attribution line, if the session gives one.

Leave out the PR template checklist.


## Update a Description

The user edits descriptions on GitHub. Start from the current body, not from scratch:

```zsh
gh pr view <pr> --json body --jq .body > <scratchpad>/pr-body.md
```

Update what the change made wrong: the summary, the commit list after a rebase or
autosquash, the prompts for new commits. Keep the user's wording elsewhere.
Then `gh pr edit <pr> --body-file <scratchpad>/pr-body.md`.

When asked to prepare a description for review, print it in chat and wait.
