---
name: dev
description: >-
  Use when writing, revising, or reviewing code, documentation, comments and commits:
  splitting work into commits, fixups, review modes and what to check.
  Focuses on semantic accuracy, project vocabulary, and explaining non-obvious behavior.
---

# Dev 🧑‍💻

## Working on a Change

The user wants to see the direction of a change before anyone spends time validating it.
Unless the request says otherwise:

- Split the work into small commits that each do one thing (see "Commit Series")
- Ask before decisions you are unsure about and the user would care about.
  Uncertain details in tests don't need a question.
  Ask in plain words: the options, and what each one changes
- Write tests only when they are small, until the user approves the implementation

When the user asks for a specific small edit, make it directly,
without a plan file or plan mode.

## Commits

This skill decides what goes into a commit and when to commit.
See the `git` skill for the commands.

### Commit Series

The user reviews branches commit by commit.
Make each commit one change that can be read, reverted or reworked on its own.
Put a decision the user might want to change into its own commit.
Prefer more small commits over fewer mixed ones.

### Commit Messages

Name the concrete change in the subject.
Leave the body empty when the subject says everything needed.
Use the body for a constraint, decision or measurement the subject cannot hold.
Keep explanations needed to understand the current code next to that code.

### Fixes on a Branch Under Review

Land a fix as a fixup into the commit that introduced the issue,
with a short description of the fix in the body.
If the issue predates the branch, or no commit on the branch relates to it,
make a plain commit.

### Review Modes

The user picks how a change lands. Common phrasings:

- "keep it unstaged", "let me review": edit the files, don't stage or commit
- "commit, don't push": commit, then stop and report the commit
- "do the edits unstaged, I staged mine": the user's edits are in the index;
  `git diff` shows only your edits, so the user can review them separately
- "check my edits": see "Checking the User's Edits"

When the request doesn't say, commit, then stop and report. Push only when asked.
When the user says "commit" without more detail on a branch under review,
make a fixup when a commit on the branch fits, and a plain commit otherwise.

## Checks

The head of the branch must compile and pass checks.
Ideally each commit compiles and passes basic checks too,
but don't go back and check every commit once the work is done.
In the middle of a series, `#[expect(dead_code)]` is fine when it allows a cleaner split.

Check as you go: run the checks and tests related to the change.
Don't run the full test suite locally. CI runs it after the push,
and a change rarely breaks unrelated tests.

## Code Structure

Implement what the current task requires.
Avoid adding variants, fields or functions solely for anticipated future use.

Put behavior on the type whose data it primarily concerns,
when that makes the interface simpler.

Organize source files from general entry points and public interfaces toward specific
implementation details.

In executable code, put the main entry point first, followed by the functions it calls,
in usage order where practical. In libraries and modules, put public types, functions
and methods before private items. Within those groups, prefer usage order over
alphabetical or arbitrary ordering when it makes the control flow easier to follow.

Treat a private helper used by exactly one function, method or type as part of that
item. It may appear directly after its sole user instead of in the general private
section. This exception applies to private functions and methods, and to data-only
private types that have no implementation block.

A private support type with its own implementation block is a separate component.
Place it after the main type it supports, following the normal ordering for its
definition and implementation rather than interleaving it with the main item.

Declare and initialize local variables as close as practical to their first use.
Do not collect declarations at the beginning of a scope. Move a declaration earlier
only when evaluation order, lifetime, shared use or another concrete constraint requires it.

## Naming

Remove words already supplied by the surrounding context, while keeping the meaning clear.
Name outcomes for what they mean to callers, rather than for the values they contain.

Name an enum variant for what happens next, not for the check that chose it.
In WAL delta source ranking, `CoversBelowCutoff` named the failed check and read like
"slightly worse than `Covers`", while the source in fact gets a full shard copy.
`FullCopy` says what the transfer does.
Prefer a milder name when it is accurate: `FullCopyWithRepair`, not `FullCopyWithLoss`.

## Tests

Keep fixtures and generated data as small as the tested behavior allows.
Vary fields that affect that behavior; use fixed values for irrelevant fields.
Document intentional generator restrictions so later tests can extend them when needed.

Name helpers for what they construct or do, and distinguish them from the tests themselves.
Share setup for cases that differ only in input, while keeping the behavior and assertions visible.
Name sentinel values for their role and explain non-obvious choices at their definition.

Failure messages should identify the failed expectation and include relevant values.

## Documentation

Write for a reader who has the repository and code, but not the conversation that led to it.

Describe current behavior.
Retain historical or rejected designs only when they explain a current constraint.
Document information the signature does not already convey.
Skip what the domain already implies: a new shard generation has a random id by design,
so `Generation::new` stays `new`, not `random`.
State a shared rule once, where it applies to all the relevant code.

### Explain the Reason

Explain why behavior exists and what would go wrong without it.
Do not merely narrate the code.

Preserve the causal chain behind non-obvious behavior.
Name what can happen, how state can differ, what happens next,
and why the documented action restores correct behavior.

When the same synchronization or validation appears in two places,
explain what can happen between them and why each invocation is needed.

For internal operations and signals, explain their purpose and lifecycle.
Saying only that they are never persisted or committed does not explain why they exist.

Make comparisons complete.
Say what a lightweight representation stores instead of the omitted state.

Leave out facts that do not explain the behavior at that location,
even when those facts are true.

Show a surprising case with a small value, then stop at the premise the fix needs.
The first version of this comment said only "merge into empty metadata,
so nulls are not stored". A later draft also said that replaying the update
then removes `b`. That's true, but this code doesn't need it:

```rust
// Metadata update is merged into existing metadata, and a `null` value removes its key.
//
// If collection has no metadata yet, saving the update as is would store `null` values:
// `{"a": 1, "b": null}` would be saved with `"b": null`.
// Merging into empty metadata removes `null` values on the first update too.
```

### Write Steps, Not Summaries

When behavior depends on the order of writes or on a version, write the comment as steps:
what the operation does, in which order, and what that order lets the code conclude.
Put each part directly above the branch it explains, with no blank line before the code.

Name the operation and its effects in full ("transfer start operation",
"destination replica state"). Don't shorten them into nouns such as "a start"
or "an applied start": a sentence built from those is hard to follow.

Before, one dense block above the first branch:

```rust
// A start registers the transfer last, so a registered transfer means an applied start.
// Peers before `REGISTER_TRANSFER_LAST_FROM_VERSION` register it before setting the
// destination state, a crash in between leaves the start incomplete.
if self.all_peers_at_version(&REGISTER_TRANSFER_LAST_FROM_VERSION) {
```

After, as the user rewrote it, one block per branch:

```rust
// When transfer start operation is applied it does two actions (that matter for this check):
// set destination replica state (e.g., to `Partial`) and register shard transfer.
//
// Since `REGISTER_TRANSFER_LAST_FROM_VERSION` it sets replica state first
// and registers transfer last.
//
// So if transfer is registered, operation is already applied completely.
if self.all_peers_at_version(&REGISTER_TRANSFER_LAST_FROM_VERSION) {
    return true;
}

// Before `REGISTER_TRANSFER_LAST_FROM_VERSION` it registered transfer first
// and set replica state last.
//
// So if an older peer crashed in between these two steps, the transfer is registered,
// but replica state might not be set yet.
//
// We need to check if replica is in transfer-related state,
// and re-apply the operation if it's not.
let destination_shard_id = transfer.to_shard_id.unwrap_or(transfer.shard_id);
```

The same goes for a doc comment. The user replaced "Replay of a start that a crash
interrupted must complete it. A repeated start must be rejected." with a plain
"Check if a transfer start operation is already applied in full".

### Break Lines at Clauses

Break comment lines at sentence or clause boundaries, even when that leaves short lines.
Don't fill each line to the width. Stay within the width the surrounding code uses,
usually 100 columns.

```rust
// Only a forward sync, or a reader with unknown history, can be up to date.
// On a rewind or a full sync, the reader has data this shard doesn't,
// either data above the fork point or the whole shard.
// The reader drops that data when it recovers a snapshot,
// so it needs one even if its filtered manifest matches this shard's.
```

The last two lines replaced "Only a snapshot makes the reader drop that data, even if
its filtered manifest matches this shard's", which the user found too hard to read.
The reader is the actor, so it is the subject.

### Match the Code

Open module documentation with the module's purpose and central abstraction.
Assume readers know the surrounding domain basics; explain local invariants
and unusual behavior.

Scale detail to how surprising the behavior is.
Synchronization, recovery, retries, partial writes, and duplicated work need
more explanation than ordinary control flow.

Describe behavior at the abstraction level visible in the file.
Do not refer to a deeply nested implementation step when a direct description
of the visible operation is clearer.

Use established project terms exactly.
Do not infer a narrower or more specific name from implementation details.

Prefer concrete component names and roles over relative labels such as
"real", "existing", "legacy", or "shadow", unless the label is an established term.

Match grammatical number to the code path.
Use singular when each invocation involves one handler or operation,
and plural only for multiple actors or the subsystem as a whole.

### Check the Meaning

Verify documentation against execution order and failure behavior,
especially around retries, recovery, persistence, and partial application.

Check whether another layer already guarantees the behavior before claiming
that the documented code must do it.

Before writing a reason into a plan or a comment, read the code that backs it:
`Drop` impls before claiming a leak, every call site before claiming an API is redundant.
A plan once added a rollback step to avoid leaking optimizer tasks and open files,
but `LocalShard`'s `Drop` impl already stops them, so the whole step was unnecessary.

Avoid absolute claims unless the implementation guarantees them.

Preserve every necessary premise when condensing an explanation.

When reviewing wording, separate semantic problems from grammar and style.
Report meaning errors explicitly instead of silently treating them as prose cleanup.

## Log and Error Messages

Write each message so it makes sense in a log, without the code next to it.
Start with what happened, then add identifiers as trailing `key=value` fields.

- `Unexpected entry type: {ty:?}` became
  `Unexpected consensus entry type {ty:?} index={entry_index}`
- `Applying consensus entry index={entry_index} took {elapsed:?}, blocking the consensus
  thread` became `Consensus thread blocked for {elapsed:?} while applying consensus entry
  index={entry_index}`
- `Applying {unapplied} committed consensus entries left unapplied` made sense only next to
  the comment above it. It became `Applying {unapplied} consensus entries, starting at
  index={first_unapplied}, that were committed but not applied before Qdrant or the
  consensus thread stopped`

## Checking the User's Edits

The user often edits comments and docs by hand, then asks to "check my edits",
"reword my last edit" or "reflow".

Find the edits with `git diff`. If the user staged their own work before,
`git diff --cached` holds it; ask when it is unclear which changes are theirs.
Review only the changed text and the sentences around it that the change affects.

Fix wording, grammar and line breaks directly, as unstaged edits,
and keep the user's structure and vocabulary.
For a problem with meaning, such as a wrong claim, a missing step or a term used
differently than in the code, explain it and propose a fix instead of rewriting silently.
Then list what changed, briefly.

Judge a phrase at the level of the comment, not the literal code.
"Re-apply the operation if it's not" is accurate when the method returns `false`
and the planner then plans the operation again.
Don't object that the method itself applies nothing.

Mention an optional fix, such as a missing article, once.
Don't repeat it in every later check the user asks for.

Break lines as in "Break Lines at Clauses". The user may keep a line one column over
on purpose; leave it once they say so.
When the user asks to match another comment ("word it like the other callers"),
reuse that comment's structure and terms.
