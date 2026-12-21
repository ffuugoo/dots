---
name: visualize
description: >-
  Use when the user asks to visualize, draw or diagram something: cluster or shard state,
  a protocol, a sequence of operations, a bug scenario or a failure, or how two versions
  behave differently. Also use for artifacts and pages that explain code or a mechanism
---

# Visualize 🎨

Draw in the chat as plain text in a fenced block, unless the user asks for an artifact or
a page. Keep it narrow enough to read in a terminal, about 100 columns.

Pick the form from what the question is about:

- **State**: who holds what. Group by peer first, then shards: `peer 2: shard 0 Active,
  shard 3 Dead`, not shard first
- **Sequence**: what happens over time across nodes. One column per node, time going down,
  arrows for messages and transfers
- **Two versions or two plans**: the same sequence side by side, with the step where they
  split marked
- **Layout of data**: a WAL, a clock map, a range of indices. A bar of cells with markers
  under the positions that matter

Show the concrete case, not a general schema: real peer IDs, ticks, shard IDs and states
from the scenario. Start from the starting state, number each step, and mark the step that
fails, with the reason next to it (`✗ rejected: tick 5 is not in the source WAL`).

Use box-drawing and block characters (`─ │ ┌ ┐ └ ┘ ├ ┤ ▶ █ ░`) and keep the alignment
exact.

Draw only what the question needs. After the drawing, add a few lines that say what
to notice in it. Don't repeat the drawing in prose.

The user often shows these to colleagues. Leave out wording that hints at a mechanism
the code doesn't have: "W1 numbers them under its generation" made readers ask whether
the generation is stored in the WAL. "W1 and W2 are now at version 120" is enough.

Write a rule as steps the reader can follow, not as a definition.
"Find the next generation after the shared one on each replica, if there is one,
and take the lower of their start versions"
instead of "the fork point is where the generation ends".

Example, a sequence with a failure:

```text
        peer 1 (leader)          peer 2                 peer 3
step 1  WAL += A@tick 7
step 2  ✗ crash                  (A never sent)         (A never sent)
step 3  restart
step 4  B@tick 7 ───────────────▶ applies B@tick 7 ─────▶ applies B@tick 7
        A exists only on peer 1: an orphan operation
```


## Artifacts

Artifacts and pages that explain code, a mechanism or design options use a calm style,
not the bold poster palettes that artifact design guidance suggests:

- IBM Plex Sans and Mono, with Plex Sans Condensed for headings
- A light grey page (`#f4f5f8`, dark `#101217`) with white bordered panels, 8–10px radius
- Muted grey secondary text and one accent color, crimson `#d2234a`
- A color for each kind of entity, such as clocks or peers

The model page is "WAL Delta Transfer" (https://claude.ai/artifact/YHHSHo6PNz3mcFk83sqohM).
Bold palettes are fine only for slides meant to impress.
