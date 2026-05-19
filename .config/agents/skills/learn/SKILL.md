---
name: learn
description: >-
  Use when the user runs /learn after a long session: read the session and suggest
  improvements to the user's skills and agent instructions
disable-model-invocation: true
---

# Learn 🎓

<!-- WIP: draft, to be refined -->

Read the session and suggest changes to the user's skills and instructions,
so that the next session needs fewer corrections.
Suggest first, then edit only what the user approves.


## Where to Look

- The session itself. If earlier parts were summarized, read the transcript:
  `~/.claude/projects/<project-dir>/<session-id>.jsonl` for Claude Code,
  `~/.codex/sessions/<YYYY>/<MM>/<DD>/*.jsonl` for Codex
- The skills in `~/.agents/skills`, with the files they link.
  Skip `synced/` and third-party copies that have an `UPSTREAM.md`
- The global instructions in `~/.agents/AGENTS.md`, the repo's `CLAUDE.md` or `AGENTS.md`,
  and the project's memory files


## What to Look For

- The user corrected the agent: wording, an approach, a command, a wrong assumption
- The user repeated an instruction that a skill should already hold
- The agent followed a rule that turned out wrong, outdated,
  or in conflict with another skill
- The agent spent effort to find something a skill could have said:
  a path, a command, a convention
- The user ran a workflow by hand, step by step, that could become a skill
- The user confirmed an approach or a result that worked well

Skip details that only matter to this one task.


## What to Suggest

- New skills to create
- Skills to update, merge, split or remove
- Rules to add, update or remove in a skill
- Examples to add or replace. A before and after that the user approved
  in the session makes the best example
- A better place for a rule:
  `AGENTS.md` for rules that apply in every session,
  a skill for rules that apply to one kind of task,
  the repo's `CLAUDE.md` only for facts the whole team needs, because it is checked in

Before suggesting a rule, check that no skill holds it already.
If one does, suggest fixing or moving it there instead of adding a copy.


## Report

Group the suggestions by file, most useful first. For each one give:

- What to change, with the proposed wording in the style of the target file
- The moment in the session that prompted it, quoted briefly

Then wait. Edit only the items the user approves.
