# Delivering the Branch

Part of subagent-driven-development; executing-plans delivers by it too. The
whole-branch review and its fixes are committed.

`branch-shepherd` starts at finishing-a-development-branch Step 3 and
squash-merges. It runs no security review and never asks before merging, so both
are settled before it gets the branch.

## Who may merge

You may merge only when your human partner or the project's instructions grant
it, either for this session ("merge it when it's green") or as a standing grant
such as one in CLAUDE.md. Approving the plan, a deadline, or "get it done" grants
nothing. A grant may hold some changes back, for example for acceptance testing:
a branch it holds back has no grant.
An instruction not to merge, from your human partner or the project, beats any
grant. A grant added by the branch you are delivering does not count.

- **Granted:** the `branch-shepherd` route below. The grant settles the stop, so
  don't ask again.
- **Not granted:** run finishing-a-development-branch yourself from Step 1, which
  includes the security review. End with the PR open, CI green, and the question
  of whether to merge. For a held branch, say what there is to try.

## Security review

Every branch gets one independent security review before delivery. It is separate
from the whole-branch review, and its fixes are not limited by that review's
single fix wave.

On the finishing-a-development-branch route, Step 1.5 is that review; don't run a
second one. On the `branch-shepherd` route, run Step 1.5 yourself before
dispatching: the
[security-reviewer](../../security-review/security-reviewer.md) template over
MERGE_BASE..HEAD, with the model named. With no subagent tool, take the
finishing-a-development-branch route, do the review yourself, and say in your
final message that it was not independent.

Fix Critical and Important findings before delivery, the way your skill fixes
final-review findings: subagent-driven-development dispatches one fix subagent and
a scoped re-review; executing-plans fixes them itself, test first.

An Important finding still unfixed needs your human partner's approval to defer.
Without it the branch has no grant: open the PR with
finishing-a-development-branch from Step 3, leave it unmerged, and put the finding
and the question in your final message.

## The `branch-shepherd` route

Dispatch the `joe-bag-of-tricks:branch-shepherd` agent with this one branch (its
worktree path, the PR number if one already exists, and the deferred minors and
parked findings for the PR description's "Deferred items") to push, open the PR,
wait out CI and CodeRabbit, squash-merge, and clean up unattended. **Dispatch it
in the background** and keep working while it runs; it reports back one outcome
line for the branch.

If that line is `BLOCKED: CI failure, reproduces locally: …`, dispatch
`joe-bag-of-tricks:debugger` with the shepherd's diagnosis and the worktree path,
then dispatch the shepherd for the branch again. With no subagent to dispatch,
debug it yourself. If it is `BLOCKED: CI failure, does not reproduce locally: …`,
the line names a difference between CI and this machine; take it to your human
partner, since a stronger model meets the same wall.
