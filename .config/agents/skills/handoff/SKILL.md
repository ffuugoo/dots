---
name: handoff
description: >-
  Use when asked to write a prompt, task or report for another agent or model: an
  investigation or repro prompt, a summary to hand to a stronger model or an orchestrator
  agent, or a prompt for Qdrant's internal agent or an Overlord agent
---

# Handoff 🤝

The user splits work between agents: fresh local sessions, Qdrant's internal agent,
Overlord agents and stronger models. They ask for a prompt or report that the other agent
can act on alone.

The other agent has none of this conversation. Write so it doesn't need it:
no "as discussed", no names this session invented, no references to earlier messages.
Define each term at first use or use the project's own terms.


## Know the Reader

Ask the user which agent it is for, if the request doesn't say.

- **Local session** (Claude Code or Codex in the same repo): has the repo, the planning
  directories in `AI/` and `~/Developer/qdrant-cluster-manager`. Point it at files instead of
  copying them. Give paths relative to the repo root
- **Qdrant's internal agent**: reads most Qdrant repositories, including cloud and testing
  setup, and can run tests. It sees code, not production data,
  so don't ask it about customer workloads or observed traffic
- **Overlord agent**: works in a thread on a review or project task, can check out several
  repositories, run tests and benchmarks. For long or multi-machine runs, tell it to read
  `qdrant/end-to-end-large-benches` first and suggest whether to run on the Overlord runner
  or on Hetzner machines, and which ones. See [overlord.md](../qdrant-dev/overlord.md)
- **A stronger model or the user's orchestrator agent**: gets a report and the files it
  references, and usually turns them into a plan document


## Prompt Shape

1. One line with the task: "Investigate …", "Reproduce …", "Measure …"
2. Context files to read first, and repositories to use
3. The state to start from: versions, branches, revisions.
   Ask the agent to record the revisions it inspected
4. The problem, stated concretely: the failing sequence, the symptom, what is known
5. Numbered questions or steps. Name the cases to cover,
   such as "all peers reset" and "only some peers reset"
6. Limits: "This is an investigation; don't change production clusters or implement a fix",
   "don't push", what to ignore
7. The deliverable: what to report, how detailed, and the file to write it to

Leave out what the reader would find in a minute on its own.
Keep what took this session effort to establish: the failing sequence, ruled-out causes,
code locations, and decisions already made with the user.

For a multi-part task, such as "investigate the setup, then measure", write one prompt per
part, and say what the first part must produce for the second.


## Report Shape

A report for another agent starts with the conclusion:
what the problem is, how likely it is in practice, and what was decided.
Then the evidence with `file:line` references and revisions,
then open questions. Leave out the order this session found things in.


## Where It Goes

Print short prompts in chat inside a fenced block, so the user can copy them with `/copy`.
Write long prompts and reports to the planning directory, as `AI/<topic>/<topic>-prompt.md`
or `AI/<topic>/<topic>-report.md` (see the `tend` skill), and give the path.
