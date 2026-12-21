---
name: tend
description: >-
  Use when the user runs /tend or asks to update or clean up planning documents:
  plans, design notes, prompts and reports kept for agents. `/tend` updates the plans
  from this session, `/tend all` reviews every planning file
---

# Tend 🌱

<!-- WIP: draft, to be refined -->

The user keeps planning documents next to the code: designs, progress, open questions,
and prompts and reports for other agents. This skill keeps them current.


## Where the Files Are

Each project keeps them in its own place. Find it from the conversation,
the project's `AGENTS.md` or `CLAUDE.md`, or a project skill
(for Qdrant, the `qdrant-dev` skill). Ask if it is unclear.

Planning files are usually untracked. Don't stage them.

Untracked files exist only in the main worktree.
When working in another worktree, write into the main worktree.
If access to it is blocked, write the file at the same path in the current worktree.
Then give the user the command to copy it back, such as
`cp <worktree>/<path> <main-worktree>/<path>`.


## Files

One directory per topic:

- `plan.md` describes the design, what is done and what remains. It is the living document
- Sibling files hold one subtopic, such as `source-selection.md`
- `<topic>-prompt.md` is a task written for another agent;
  "read and execute `<file>`" means follow it as the task
- `<topic>-report.md` is the result of an investigation, often for another agent to read

Before removing or shrinking a file,
copy it into `<topic>/.backup/<YYYY-MM-DD>-<reason>/`.


## Modes

- `/tend`: update the plans that this session worked on
- `/tend <topic>`: review one topic, as in `/tend all`
- `/tend all`: review every planning file


## Update From the Session

1. Find the plans that cover what this session worked on
2. Record the progress: work that is done, with PR numbers;
   design changes; decisions the user made and why; new open questions and known bugs
3. Move finished work into a short "done" summary, and drop what no longer applies
4. Merge facts from subtopic files and reports that are still useful into `plan.md`

Then report what changed in each file.


## Review All Plans

Audit each topic against the current base branch, one agent per topic, in parallel.
Give each agent the files, the base branch and its revision, and how to find releases.
Ask it to give every item a status: done, partly done, still open, or can't tell.
Back each status with evidence: `file:line`, the commit, the PR,
and the first release that has it.

Then, per topic, suggest:

- Corrections to stale statements: release state, an issue number cited as a PR,
  renamed code, claims the code no longer backs
- What to cut: what code comments or PR descriptions already say,
  and history, such as lists of what each PR or commit changed, or lists of tests
- What to keep: reasons that are in neither the code nor the PR descriptions,
  rejected alternatives, decisions, and open follow-ups
- Files to merge when they cover one feature, and duplicate items to merge.
  A merged plan reads well in this order: the problem, the release state,
  the reasons behind the design, rejected alternatives, open follow-ups
- Older backups in `.backup/` to remove, or to fold into the plan
  when they still hold something useful

When a plan has a decision without a reason,
search past session transcripts for it before calling it an oversight.

Report per topic and wait. The user often approves one topic at a time.
