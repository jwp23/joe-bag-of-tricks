# How-It-Works Document: a Comparable Profile, Not a Comparison

## Decision

`docs/how-it-works.md` documents the plugin's agents, loops, and reviews. It supports comparison
with other workflows through a fixed table of dimensions with a blank column. It does not fill in
that column for any named workflow.

It is separate from `docs/workflow-guide.md`, which covers what the person types.

## Rationale

- A profile goes stale only when this plugin changes, and that change can carry the update in the
  same PR. A filled-in comparison also goes stale whenever another project changes, which nothing
  here would notice.
- Rejected: columns for named workflows such as upstream superpowers. They would be useful
  immediately, but need research and continuing upkeep.
- Cost: the reader does the work of filling in the other column.
- The update instructions live in the document. `CLAUDE.md` and the authoring and upstream-sync
  rules point to them, because those load when the workflow is being changed.
