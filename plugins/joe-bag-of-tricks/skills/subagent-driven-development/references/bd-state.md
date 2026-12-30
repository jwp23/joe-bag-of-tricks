# Progress State in bd

Part of subagent-driven-development. Read it when you resume a run,
walk the hierarchy, or reduce bd JSON to a summary.

A separate ledger file would duplicate state a
beads-only-tracking project already tracks for free, and bd's globally unique
task IDs mean no two plans can ever collide over the same record.

- Every note and close reason names commits that exist in git even when your
  context no longer remembers creating them.
- `bd children <epic-id> --pretty` is the reload command. It renders the WHOLE tree at every
  depth, closed issues included, and ends with a `Total: N issues` footer.
  `bd children --json` returns ONE level — a controller that walked it once
  took five features for the task layer and never saw their seven task
  children. Use `--json` afterwards for per-issue detail, never to learn the
  tree's shape.
- When you reduce bd JSON into a summary you will read later, keep
  `issue_type`, `status`, and `parent` on every row. The controller above had
  `"issue_type": "feature"` in its raw dump and dropped that field while
  reformatting; nothing afterwards ever contradicted it.
- The `.joe-bag-of-tricks/sdd/` workspace (briefs, reports, review packages)
  is disposable scratch, not the record — losing it (`git clean -fdx`
  included) costs nothing; bd and git are the only durable state.
