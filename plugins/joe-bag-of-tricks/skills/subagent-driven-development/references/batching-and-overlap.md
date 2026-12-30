# Batching and Overlap

Part of subagent-driven-development. Two ways to spend less wall clock on
mechanical tasks.

**Batch small same-shape work.** When the plan lists several tasks that are
each a small, independent edit of the same kind — the same one-line fix,
constant change, or field addition repeated across files — do not dispatch
one subagent per task. Compose ONE dispatch brief listing every file and
its change, send the whole batch to a single subagent, and review its diff
as one unit. Reserve one-dispatch-per-task for work that needs its own
judgment, its own tests, or its own review surface. The Pre-Flight scan is
where you look for these; batching after the first of them is already
dispatched saves nothing.

**Overlap a clean-expected review with the next implementation.** The loop is
otherwise strictly serial — implement, review, close, claim next — and on a run
of mechanical tasks about a quarter of the wall clock is you waiting on reviews
that come back clean. Once task N's implementer has reported DONE and you have
dispatched N's reviewer, you may claim and dispatch task N+1 without waiting for
that review, when ALL of these hold:

- N+1 is a mechanical dispatch — its brief carries the code it needs — and
- N's review is expected clean: N was itself mechanical AND its implementer
  returned plain DONE, and
- N's reviewer dispatch did not carry the mechanical-tier trivial-fix grant
  (see Mechanical-tier exception in reviewing.md) — the grant makes N's reviewer a
  writer, and overlap would put a second writer in the worktree alongside
  N+1's implementer while N's review is still open.

**Never overlap** when N went to `implementer-complex`, when N returned
DONE_WITH_CONCERNS / BLOCKED / NEEDS_CONTEXT, or when N is already in a fix
round. Those are precisely the reviews that open findings, and N+1 would be
building on a base you are about to change.

Still exactly one implementer writing at a time. The overlap is
review-against-implement, never implement-against-implement — two writers in one
worktree is the conflict this skill has always forbidden, and nothing here
relaxes it.

Record the overlap on N+1 before you dispatch it:
`bd note <N+1-id> "Overlap: dispatched while <N-id>'s review was open — base included unreviewed work"`.
An audit trail that hides a moving base is worse than no overlap.

**If N's review then opens findings:** do not rebase, and do not touch the
worktree while N+1's implementer holds it. Wait for N+1 to report, then run N's
fix round as ordinary commits on top of N+1's. Scope its re-review with
FIX_BASE = the HEAD you record immediately before dispatching that fix — NOT the
head the first review saw, which now has N+1's commits sitting after it and
would put N+1's whole diff in front of a re-reviewer scoped to N's findings.
Close N only when N's own loop is clean; N+1 still waits on N+1's review.

**When overlap ends.** An overlapped dispatch is allowed only while N's review has returned
nothing yet and none is expected; the moment a finding lands, N+1 is the last task you dispatch
until N is clean.
