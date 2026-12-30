# Roll-Up, Final Review, and Finish

Part of subagent-driven-development. Every task under a feature is
closed.

## Roll up the hierarchy

When every task bead under a feature is closed, close the feature
(`bd close <feature-id> --reason "All tasks complete"`); when every feature is
closed, close the epic.

**Run `bd children <id>` before every parent close and refuse while any row
is not `✓`.** It prints the whole subtree, so it catches a grandchild too.
Nothing else does: `bd close` accepts a parent over open children silently
and exits 0 (verified, bd 1.1.2 — `--force`'s "unsatisfied gates" are
formula-step gates, not parent/child), and `bd epic status` /
`bd epic close-eligible` count DIRECT children only — an epic whose one
feature is closed reports "1/1 children closed, Eligible for closure" while
that feature's own task is still open. Closing a parent over an open child
hides unfinished work; four such closes are what let a whole task layer ship
undelivered.

**Before you close the epic, check its acceptance criteria** (the
`--acceptance` field, or the section in `--design`). They are in no task's
brief: run every check they name and compare the result; dispatch a
fix subagent if one fails.

## Final Review

The final whole-branch review gets a package too: run
`bash scripts/review-package MERGE_BASE HEAD` (MERGE_BASE = the commit the branch
started from, e.g. `git merge-base main HEAD`) and include the printed path in
the final review dispatch, so the final reviewer reads one file instead of
re-deriving the branch diff with git commands. Dispatch on `model: "fable"` (top tier; if Fable
is not in this session's roster, use the top tier that is) using
requesting-code-review's
[code-reviewer.md](../../requesting-code-review/code-reviewer.md). Point it at
the deferred-minor and parked notes on the epic's closed tasks so it can
triage which must be fixed before merge.

If the final whole-branch review returns findings, dispatch ONE fix subagent
with the complete findings list — not one fixer per finding. Per-finding
fixers each rebuild context and re-run suites; a real session's final-review
fix wave cost more than all its tasks combined. Then run exactly one scoped
re-review of the fix wave (`bash scripts/review-package FIX_BASE HEAD`,
[re-review-prompt.md](../re-review-prompt.md)). Adjudicate any residual findings
as in the fix loop's breaker (fix-loop.md): park with rulings on the relevant beads, or
rule on the load-bearing ones and record what you decided. Only the four stop
classes in SKILL.md stop you here. There is no second fix wave — residual
load-bearing findings surface to your human partner when finishing-a-development-branch
presents the options.

## Finish

Before you delete anything, collect every ruling from bd — preflight rulings,
parked findings, breaker and adjudicator rulings, all of them: walk the
epic's hierarchy and grep the notes for `Ruling:` (`bd show` each closed
task, or `bd children <epic-id> --json` and read the notes fields) — into
your final message under "Rulings I made", in the order you made them, each
with what it costs if wrong, and every `Minor (deferred)` note under
"Deferred minors". Both lists are exhaustive: if a bd note holds a ruling or
a deferral, its list holds it. **Design/plan-conflict rulings lead the list,
individually flagged** — each with the finding, the plan text it collided
with, and which you ruled governs. Those are the rulings your human partner
most needs to see: they overrode plan text on their behalf, and the summary
is where they understand what shifted and direct changes or rework. A ruling
left only in a bead was a decision made in secret.

When the final whole-branch review is clean and its fixes are merged, delete
the SDD workspace (`rm -rf "$(git rev-parse --show-toplevel)/.joe-bag-of-tricks/sdd"`)
— bd and git history are the record now.

Dispatch the `joe-bag-of-tricks:branch-shepherd` agent with this one branch (its worktree path,
the PR number if one already exists, and the deferred minors and parked findings for the PR
description's "Deferred items") to run finishing-a-development-branch's tail —
push, PR, CI, CodeRabbit, squash-merge, cleanup — unattended, rather than conducting it
yourself step by step. **Dispatch it in the background** and keep working while it runs; it
reports back one outcome line for the branch.

If that line is `BLOCKED: CI failure, reproduces locally: …`, dispatch
`joe-bag-of-tricks:debugger` with the shepherd's diagnosis and the worktree path, then dispatch
the shepherd for the branch again. If it is `BLOCKED: CI failure, does not reproduce locally: …`,
the line names a difference between CI and this machine; take it to your human partner — a
stronger model meets the same wall.

For interactive, step-by-step delivery instead — watching each stage and deciding as you go —
use finishing-a-development-branch directly; its procedure is what branch-shepherd runs on
your behalf.
