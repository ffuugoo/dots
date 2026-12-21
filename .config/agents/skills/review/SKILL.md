---
name: review
description: >-
  Use when the user runs /review or asks for a fresh review of the current change:
  a separate agent, without the conversation's context, reviews the code
  for correctness and simplicity
---

# Review 🕵🏻‍♂️

<!-- WIP: draft, to be refined -->

Get a review from an agent that hasn't seen this conversation,
so that it judges the code, not the reasoning that led to it.


## Brief

Write a short brief for the reviewer:

1. The task: what the change should achieve, in two or three sentences
2. The implementation: the approach in a few sentences, and the main files
3. Where the change is: the branch and its base (`<base>..HEAD`), or the unstaged changes
4. Constraints the code doesn't show, such as compatibility with older peers
   or a decision the user made

If the user gives a focus, add it to the brief.

Leave out the conversation, the approaches that were rejected,
and your own view on which parts are correct or risky.
The reviewer should find problems on its own.


## Reviewer Prompt

Start a general-purpose agent with the brief, and ask it to:

- Read the diff and the code around it, not only the diff
- Look for correctness bugs: wrong logic, missed cases, broken invariants,
  failure and restart paths, concurrency
- Look for simpler code: code that can go, a simpler equivalent, duplication
- Give each finding with `file:line`, a concrete scenario that goes wrong
  or the simpler version, and how sure it is
- Skip formatting and lint issues, because `fmt` and `clippy` catch them
- Change no files


## After the Review

Check each finding against the code before reporting it.
Report the findings you confirmed first,
then the ones you disagree with and why.

Don't fix anything until the user says which findings to fix
(see "Review Modes" in the `dev` skill).
