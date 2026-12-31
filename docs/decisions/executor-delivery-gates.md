# Executor Delivery Gates: Security Review and Merge Authority

## Decision

Both planned-work executors (`subagent-driven-development` and `executing-plans`) deliver by one
shared reference, `subagent-driven-development/references/delivery.md` (2026-12-30).

1. **The executor runs the security review** after the whole-branch review and its fixes, before
   it dispatches `branch-shepherd`. On the `finishing-a-development-branch` route, that skill's
   Step 1.5 is the review, so a branch is reviewed once.
2. **A merge needs a grant** from the human partner or the project's instructions. With one, the
   run dispatches `branch-shepherd` and merges unattended. Without one, it ends at an open PR with
   green CI and asks. A grant can hold changes back for acceptance testing.
   An instruction not to merge beats any grant, and a grant added by the branch being delivered
   does not count.
3. **An unfixed Important finding holds the merge,** not the PR.

## Rationale

- Placing the review in `branch-shepherd` would save an edit, but it has no Agent tool, so the
  review would not be independent, and parallel branches would be reviewed twice. Widening the
  whole-branch reviewer's template would dilute that review for everyone who uses it.
- Unattended merging is valuable on autonomous runs, and some merges still deserve a person trying
  the change first. A grant with exceptions gives both. Merging by default would surprise a user
  of the plugin who never granted it; always asking would end every autonomous run one step short.
- Stopping the whole run on an unfixed Important finding would leave it idle. An open PR costs
  nothing to hold.

## Evidence

Scenario subagents (sonnet) planned the delivery of a finished branch adding API-key auth and file
upload. Before the edit, with a merge grant, 3 of 4 dispatched `branch-shepherd` with no security
review. Without a grant, 4 of 4 ran the review and asked before merging, but only by avoiding the
shepherd the skills told them to dispatch, and all four named the contradiction.

The precedence and branch-added-grant sentences have no failing test: a baseline agent applied
both unprompted and noted that the text did not say so. Joe approved the exception to test-first,
since they guard an irreversible action.

## Not covered

`dispatching-parallel-agents` also dispatches `branch-shepherd` without checking for a grant.
