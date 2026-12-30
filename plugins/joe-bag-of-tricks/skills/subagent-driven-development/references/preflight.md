# Pre-Flight Plan Review

Part of subagent-driven-development. Run it once, before claiming Task 1.

Before claiming Task 1, scan the bd hierarchy once for conflicts. The bd
hierarchy IS the plan — there is no markdown plan file to read instead.

The scan's first command is `bd children <epic-id> --pretty`. Read the depth
off the tree it prints and the issue count off its `Total:` footer before
reading anything else. It is one command that cannot be half-run; a
per-feature walk can, and its partial result looks exactly like its complete
one. Then pull the detail you need per issue with `bd show`/`bd children
--json` — the depth question is already answered.

The epic is the plan's argument for its spec: if `bd show <epic-id>` names a
spec (`--spec-id`, pointing at the living design doc), read that too —
conflicts inside the plan resolve against the epic's spec fields
(description/design) and that doc. An epic with no reachable spec gets a
`bd note` saying so — rulings made without one are provisional.

Scan for, writing down what you checked as you check it:

- tasks that contradict each other or the epic's Global Constraints
  (`bd show <epic-id>` — the design field set during writing-plans)
- anything a task's design explicitly mandates that the review rubric treats
  as a defect (a test that asserts nothing, verbatim duplication of a logic
  block)
- steps telling the implementer to invoke a skill or run a `/` command —
  implementer agents carry no Skill tool, so the step cannot be followed as
  written. Rule it into "follow the procedure in `<path>`" where that file is
  readable from the worktree; where it is not, put what the step needs into
  that dispatch's task-specific instructions yourself. Either way the rewrite
  reaches the implementer only through item (4) of the dispatch (dispatching.md) —
  `task-brief` copies the task verbatim, so a `bd note` alone never gets there
- runs of consecutive mechanical tasks touching the same package that could be
  ONE dispatch and ONE review (see "Batch small same-shape work" in batching-and-overlap.md). Batch
  them unless a task's design needs its own review surface. Four separately
  dispatched refactors of the same shape cost four cold starts, four full test
  gates, and four reviewer seats for one reviewable unit of work — and nothing
  later in the loop will notice the waste, which is why it is scanned for here

The scan's output is a table, not a verdict. One row for every pair of tasks
that share a file or an interface: the two tasks, what one produces against
what the other consumes, and what you found. One row for every task: whether
its own text agrees with itself — the tests it specifies against the code it
specifies, the files it creates against the files it later touches. "The scan
is clean" without those rows is not a scan you ran.

Record the table as a `bd note` on the epic, opening with the count:
`Scan: N issues across D levels` — N from the `Total:` footer, D from the
tree's depth, and every leaf-level issue accounted for in the rows below.
A conflict table is a judgment artifact: a scan of 5 of 13 issues produces
one that looks exactly like a complete scan. The count is the part of the
note anyone can falsify in one command, so it is the part that has to be
there.

Rule on everything you find before execution begins — each finding against
the task text that mandates it, the spec as the binding authority — and
record each ruling beside its row. If the scan is clean, proceed without comment. The review loop remains
the net for conflicts that only emerge from implementation.
