---
name: pr-feedback
description: >-
  Use when asked to check, triage, fix, reply to, resolve or hide review comments on a GitHub
  PR, especially CodeRabbit (`coderabbitai`) reviews. Takes an optional PR number or URL
---

# PR Feedback 🐰

The user handles PR review comments in three steps, usually in separate requests:

1. **Triage**: "check `coderabbitai` comments, reasonable or not?"
2. **Fix**: "fix it, commit, don't push, let me review"
3. **Close out**: "push, reply briefly, resolve the thread, hide the review as resolved"

Do only the steps the user asked for.
Triage alone means no code changes. Fixing alone means no push and no replies.

The PR is the one given in the arguments, or else the PR of the current branch.


## Triage

Fetch review threads and review bodies:

```zsh
zsh ~/.agents/skills/pr-feedback/threads.sh [<pr>] [--all]
```

It prints unresolved threads with their comments, and reviews that are not hidden,
with the IDs the other steps need. `--all` adds resolved threads and hidden reviews.
Each comment line shows the REST id, author, time and GraphQL node id.

CodeRabbit puts some findings in the review body instead of a thread:
"Outside diff range comments" and "Nitpick comments" sections.
Read those too. Its replies often start with a long "Analysis chain" block;
the conclusion follows it.

"Fresh" or "recent" comments are the ones created since the last time
the user handled this PR; when unsure, take those after the latest push.

Check each finding against the code at the PR head, not against the comment's description.
Trace the scenario it describes and check whether another layer already prevents it.
Look at the branch's own commits too: the issue may be handled in a later commit,
or be an intentional trade-off described in a commit message or plan file.

Report per finding, briefly:

- What it claims, in one sentence
- Verdict: valid bug, valid but minor, intentional trade-off, or wrong
- Why, with `file:line` references
- The fix you would make, if any, and which commit on the branch it belongs to

The user often follows up with "visualize this"; see the `visualize` skill.


## Fix

Fix only what the user approved.
Land each fix as a fixup into the commit that introduced the issue,
or as a plain commit if the issue predates the branch (see the `git` skill).
Don't autosquash and don't push unless asked. Report the new commits.


## Close Out

Push first, so replies can name commits that exist on GitHub.
Use `git push --force-with-lease` if history was rewritten.

Reply in each thread the user wants answered. Keep replies to one or two sentences:
what changed and in which commit (short hash), or why the code stays as it is.
Write the body to a file so shell quoting can't break it:

```zsh
gh api repos/qdrant/qdrant/pulls/<pr>/comments/<comment-id>/replies \
  -F body=@reply.md --jq .html_url
```

`<comment-id>` is the REST id of the thread's first comment.

Resolve the thread with its `PRRT_…` id:

```zsh
gh api graphql -f query='mutation($id: ID!) {
  resolveReviewThread(input: {threadId: $id}) { thread { isResolved } }
}' -F id=PRRT_…
```

"Hide the review as resolved" means minimizing the review (`PRR_…`) and,
when asked, top-level comments (`PRRC_…` or `IC_…`):

```zsh
gh api graphql -f query='mutation($id: ID!) {
  minimizeComment(input: {subjectId: $id, classifier: RESOLVED}) {
    minimizedComment { isMinimized }
  }
}' -F id=PRR_…
```

For a suggestion the user said to ignore, post no reply.
Resolve or hide it only if the user asked to.

When the change affects what the PR description says, update it with the `qdrant-pr` skill.
