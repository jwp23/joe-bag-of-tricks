---
name: subagent-driven-development
description: Use when executing implementation plans with independent tasks in the current session
---

# Subagent-Driven Development

Execute plan by dispatching a fresh implementer subagent per task, a task review (spec compliance + code quality) after each, and a broad whole-branch review at the end.

**Why subagents:** You delegate tasks to specialized agents with isolated context. By precisely crafting their instructions and context, you ensure they stay focused and succeed at their task. They should never inherit your session's context or history — you construct exactly what they need. This also preserves your own context for coordination work.

**Core principle:** Fresh subagent per task + task review (spec + quality) + broad final review = high quality, fast iteration

**Narration:** print nothing between tool calls in the routine loop — bd state and the
tool results carry the record, and every line you print stays resident in your context,
re-read every turn for the rest of the run. The only mid-run prose worth its cost is a
decision your human partner needs to see when it happens: a ruling, a deviation from the
plan, or one of the four stop classes. What was done is reported once, in the end-of-run
summary — never as a running commentary.

**Continuous execution:** Do not pause to check in with your human partner between tasks. Execute all tasks from the plan without stopping. The only reasons to stop are the four named below, or all tasks complete. "Should I continue?" prompts and progress summaries waste their time — they asked you to execute the plan, so execute it.

**Rulings, not stalls.** A running plan does not wait on a human. Conflicts,
ambiguities, plan defects, a cap you would have asked to exceed — decide
them. The spec is the binding authority, the plan is its argument, and your
judgment settles what neither answers. Record every decision as
`bd note <task-id> "Ruling: <what you decided> — <why> — <what it costs if
wrong>"` (epic-level rulings go on the epic), and keep going. A wrong ruling
costs rework your human partner can see and undo; a session parked on a
question costs their whole day and buys nothing.

Four things stop you, and only these: an irreversible or destructive
operation; a security-sensitive action; a side effect outside this worktree
that norms say you ask about first (a merge, a push to a shared branch, a
publish); and a plan so broken that every path forward is a guess. For those,
stop and ask.

## When to Use

You have an implementation plan and its tasks are mostly independent. With no
plan, or with tightly coupled tasks, brainstorm or execute manually first. If
your human partner chose native execution, or there is no subagent tool, use
executing-plans.

Compared with native execution, every task gets a fresh context and its own
review, and you pay for both. bd conventions and workspace are the same.

## The Process

```dot
digraph process {
    rankdir=TB; node [shape=box];

    subgraph cluster_per_task {
        label="Per Task";
        claim [label="Claim task: bd update <task-id> --claim; record BASE; task-brief <task-id>"];
        implement [label="Dispatch implementer agent (./implementer-prompt.md); it writes a report file"];
        answer [label="Question or non-DONE status: read references/handling-reports.md"];
        beads [label="Create beads for discovered work"];
        review [label="review-package BASE HEAD; dispatch task reviewer (./task-reviewer-prompt.md)"];
        ok [label="Spec OK and quality approved?" shape=diamond];
        fix [label="Fix loop, 5 rounds max: read references/fix-loop.md before every round"];
        close [label="Close task bead with commit range"];
    }

    setup [label="Setup: branch, worktree, bd children <epic-id> --pretty, pre-flight scan"];
    more [label="More tasks anywhere in the tree?" shape=diamond];
    finish [label="Roll up, final review, finish: read references/final-review.md" style=filled fillcolor=lightgreen];

    setup -> claim;
    claim -> implement;
    implement -> answer [label="question, or not DONE"];
    answer -> implement;
    implement -> beads [label="DONE"];
    beads -> review;
    review -> ok;
    ok -> close [label="yes"];
    ok -> fix [label="no"];
    fix -> close [label="addressed, or parked at the cap"];
    close -> more;
    more -> claim [label="yes"];
    more -> finish [label="no"];
}
```

**Read each reference at its step.** A compaction drops what you read, so after
one, read the file for the step you are on again before acting: what you
remember of it is a summary. A two-task walkthrough is in
[references/example-workflow.md](references/example-workflow.md).

## Setup

Ensure the work happens in an isolated workspace: use using-git-worktrees to
create one or verify the existing one.

**Branch before your first edit.** Run `git branch --show-current`. If it
prints `main` or `master`, create a branch for this plan before touching
any file (a worktree via using-git-worktrees, or at least
`git switch -c <branch>`), and make every commit there. This is not a stop:
it needs no permission, so do it and keep going. Commit on main only when
your human partner has said in so many words to work on main. "Execute the
plan", "implement it" and "go ahead" are requests to do the work, not
consent to put it on main. Name the branch in your final message.

Run this skill's `scripts/` by absolute path, from the working tree you're
executing in: they act on the repository of the current directory. To act on
another worktree, pass `-C <worktree>` first instead of a `cd` prefix.

**Durable progress rides on bd, not a ledger file.** Conversation memory does
not survive compaction. In real sessions, controllers that lost their place
have re-dispatched entire completed task sequences — the single most expensive
failure observed.

- At skill start (and after any compaction), reload the hierarchy with
  `bd children <epic-id> --pretty`. It renders the whole tree with a
  `Total: N issues` footer; `--json` returns one level.
- Tasks bd already shows `closed` are DONE — do not re-dispatch them; resume
  at the first task not `closed`. A task that is `in_progress` with fix-round
  notes is mid-loop: resume the loop at the next round.
- Every ruling, deferral, and fix round is a `bd note <task-id> "..."` — it
  appends to the task's notes without changing status. Closing carries the
  commit range as the reason.
- After compaction, trust `bd show` / `bd children` and `git log` over your
  own recollection.
- Before you walk the tree or summarize bd JSON, and when resuming, read
  [references/bd-state.md](references/bd-state.md).

### Pre-Flight Plan Review

Before claiming Task 1, read [references/preflight.md](references/preflight.md)
and run the conflict scan it describes. Its table goes on the epic as a
`bd note` opening `Scan: N issues across D levels`, with a ruling beside every
conflict.

## Model Selection

Use the least powerful agent that can handle each role. Start cheap, escalate on failure.

Implementers dispatch as plugin **agent types** — each definition pins its own model and
reasoning effort, so the dispatch names an agent and passes no model. Reviewers dispatch as
general-purpose subagents with an explicit `model` param, drawn from
`"haiku" | "sonnet" | "opus"`. The adjudicator is an agent type
too, so it takes no model param. Use this table:

| Role | Dispatch as | Why |
|------|-------------|-----|
| Implementer (mechanical) | `joe-bag-of-tricks:implementer-mechanical` (haiku, low effort) | Clear spec, 1-2 files, plan provides code snippets. Review stage catches mistakes. |
| Implementer (integration) | `joe-bag-of-tricks:implementer` (sonnet, medium effort) | Multi-file coordination, message passing, pattern matching. |
| Implementer (complex) | `joe-bag-of-tricks:implementer-complex` (opus, high effort) | Design judgment, broad codebase understanding, architectural decisions. |
| Bug task (any tier's size) | `joe-bag-of-tricks:debugger` (opus, high effort) | The task's bead is `-t bug`, or the work is diagnosing a failure. Carries the root-cause procedure preloaded. A bug is never mechanical-tier work however small the expected diff: a ticket's stated cause is a hypothesis, and a cheap tier implements the stated cause. |
| Task reviewer (spec + quality) | `model: "sonnet"` | One dispatch covers both a structured spec comparison and a judgment-heavy quality read. Escalate to `opus` for a subtle or high-risk diff — never drop to `haiku`: it caught 0/10 planted defects in upstream's own evaluation and rationalized them away. |
| Scoped re-reviewer | `model: "haiku"` or `"sonnet"` | Verifying a small fix diff against a fixed findings list. Match the tier to the fix diff's size and risk. |
| Final reviewer | `model: "fable"` (top tier; if Fable is not in this session's roster, use the top tier that is) | Holistic assessment across the entire branch. |

Why these tiers, and why not by feel: [references/model-selection-rationale.md](references/model-selection-rationale.md).

**Always name the agent type or the model explicitly when dispatching.** An implementer dispatch names its agent type, which carries the model and effort with it. A reviewer dispatch names its model, and an omitted model inherits your session's model — often the most capable and most expensive — which silently defeats this section.

**Escalation.** Never escalate because a call *feels* hard. Escalate when one of these fires, each detectable by counting or comparing:

| # | Fires when |
|---|---|
| 1 | Two agents flatly contradict each other on a fact |
| 2 | An agent's output conflicts with a named governing decision |
| 3 | The fix-loop breaker trips — round 5 with findings still open |
| 4 | A Critical finding touches data loss, security, or user files |

When one fires, or when you compose a dispatch and need the governing decisions
trigger 2 is checked against, read
[references/escalation.md](references/escalation.md). It is always ONE dispatch
of `joe-bag-of-tricks:adjudicator`, never a fork; you record its ruling as a
`bd note` and the run continues.

## The Task Loop

**Small same-shape tasks, or a run of mechanical tasks:** read
[references/batching-and-overlap.md](references/batching-and-overlap.md)
before dispatching the first. Same-shape edits go out as one dispatch, and the
next mechanical task may start while a clean-expected review is open.
Otherwise the loop is strictly serial, with one implementer writing at a time.

Everything you paste into a dispatch prompt — and everything a subagent
prints back — stays resident in your context for the rest of the session
and is re-read on every later turn. Hand artifacts over as files. The same
goes for command output you'll consult more than once: capture the test
suite's output to a scratch file and re-grep the file — re-running the
suite to re-read its output pays the wall-clock cost again for nothing.

### 1. Dispatch the implementer

Claim the task (`bd update <task-id> --claim`) and record BASE
(`git rev-parse HEAD`) before dispatching — the review package and fix-round
diffs need it. Run `bash scripts/task-brief <task-id>`, then read
[references/dispatching.md](references/dispatching.md) for what the dispatch
carries and how to wait on it. Record the implementer's agent identity: fix
rounds 1-3 resume it. Never dispatch multiple implementers in parallel. Subagents never dispatch
subagents, create or close bd issues, push to a remote, or create PRs.

Template: [implementer-prompt.md](implementer-prompt.md)

### 2. Handle the report

Every bd note or close reason you write for this task is the implementer's own
paste-ready bd note text from its report, verbatim or trivially extended — never
your own re-narration of what the report already says.

**DONE:** Generate the review package (`bash scripts/review-package BASE HEAD` — it prints the unique file path it wrote; BASE is the commit you recorded before dispatching the implementer — never `HEAD~1`, which silently drops all but the last commit of a multi-commit task), then dispatch the task reviewer with the printed path.

**Any other status** (DONE_WITH_CONCERNS, NEEDS_CONTEXT, BLOCKED): read
[references/handling-reports.md](references/handling-reports.md) and follow
it, every time you get one. A failure the implementer could not explain goes to
`joe-bag-of-tricks:debugger`, not up the ladder.

If the implementer asks questions — before starting or mid-task — answer
clearly and completely, provide additional context if needed, and don't rush
it into implementation.

If the implementer reported discovered work, create a bead for it now:
`bd create --title="..." --type=task --priority=2 --deps discovered-from:<task-id>`.
Ignoring discovered work is a silent discard. Take the new ID from that
output, never from `bd list | grep`.

### 3. Review the task

Per-task reviews are task-scoped gates. The broad review happens once, at the
final whole-branch review. Never skip the task review, and never accept a
report missing either verdict — spec compliance AND task quality are both
required. Implementer self-review never replaces the task review; both are
needed.

Read [references/reviewing.md](references/reviewing.md) before you compose the
dispatch: the four paths the reviewer gets, the constraints block, the return
contract, the mechanical-tier trivial-fix grant, and how to resolve
"⚠️ Cannot verify from diff" items, which you must do before closing the task.
Never tell a reviewer to ignore or not flag something, and never dispatch one
without a diff file.

Template: [task-reviewer-prompt.md](task-reviewer-prompt.md)

### 4. The fix loop

The loop triggers when the review reports spec ❌, any Critical or Important
finding, or a ⚠️ item you confirmed as a real gap.

When it triggers, read [references/fix-loop.md](references/fix-loop.md) and
follow it. Read it again before every round, even if you read it earlier in
this session: it holds what each round dispatches, the breaker, and the
`bd note` each round writes. Five rounds maximum per task. Never fix findings
yourself, and never dispatch a fork for a fix round.

### 5. Complete the task

When the review comes back clean — or every open finding is parked with a
ruling at the cap — close the task bead with the commit range as the reason:

- `bd close <task-id> --reason "commits <base7>..<head7>, review clean"`
- `bd close <task-id> --reason "commits <base7>..<head7>, <K> parked"` after
  a tripped breaker

Never close a task before the reviewer's report shows spec ✅ (or every ⚠️
resolved) and task quality Approved. Never move to the next task while the
review has open Critical/Important issues that are neither fixed nor
parked-with-ruling at the cap; the
one exception is an overlapped dispatch, under the conditions in
batching-and-overlap.md.

### 6. Roll up, final review, finish

When every task under a feature is closed, read
[references/final-review.md](references/final-review.md) and close the
feature. When the last feature closes, follow that file to the end: closing parents (`bd children <id>` before every close), the epic's
acceptance criteria, the whole-branch review and its single fix wave, the
"Rulings I made" and "Deferred minors" lists your final message owes, workspace
deletion, and delivery.

## Common Rationalizations

| Excuse | Reality |
|--------|---------|
| "They said implement it, and the repo is on main, so main is fine" | The request is to do the work, not where to put it. Branch first; they merge when they're ready. |
| "Close enough on spec compliance" | Reviewer found spec gaps = not done. Fix or hit the cap and adjudicate — those are the only exits. |
| "I'll fix it myself, dispatching is overhead" | Controller fixes pollute your context and skip review. Resume the implementer. |
| "One more round will converge" | Past the cap, rounds don't converge — the failure is structural. Adjudicate and route. |
| "The reviewer will just find something new anyway" | Scoped re-reviews verify fixes; they cannot wander. New findings on untouched code go to the task bead, not the loop. |
| "This finding is obviously wrong, I'll drop it" | You adjudicate only at the cap, and every ruling is a `bd note`. Silent discards are forbidden. |
| "The fix was small, skip the re-review" | Unreviewed fixes are how regressions land. Every round ends with a scoped re-review. |
| "Reviews slow the loop down" | The loop without reviews is just unverified churn. Reviews are the loop's brakes and steering. Overlap the wait, never the gate. |
| "This review will be clean too, I'll overlap it" | Overlap has three conditions, all checkable at the moment you decide: N+1 mechanical, N mechanical with a plain DONE, and N's reviewer not holding the mechanical-tier grant. Complex, DONE_WITH_CONCERNS, or mid-fix-round means wait — expecting clean is not one of the conditions. |
| "N's review found something; I'll rebase the fix under N+1" | Never rewrite history under a live implementer. Fix commits go on top, and the scoped re-review's FIX_BASE is the HEAD just before the fix dispatch. |
| "Overlapping is bookkeeping I can keep in my head" | It is a moving base. `bd note` it on N+1 before dispatch or don't overlap — after compaction the note is the only thing that says N+1 built on unreviewed work. |
| "These four tasks are each their own task, so each gets its own dispatch" | Same shape, same package, no independent review surface = one dispatch. Four cold starts and four test gates buy one reviewable unit. |
| "The epic's children are the tasks" | They are whatever the tree says. `bd children <epic-id> --pretty` shows every level and totals it; `--json` returns one level. A feature layer mistaken for the task layer ships its tasks undelivered — and you rule against requirements you never read. |
| "All the beads I saw are closed, close the parent" | You saw one level. `bd children <id>` before every parent close — `bd close` and `bd epic status` both ignore grandchildren. |
| "I'll track progress in my head, bd is bookkeeping" | bd is what survives compaction. Controllers without it have re-dispatched entire completed task sequences. |
| "The subagent can close its own bead" | Subagents never touch bd, remotes, or PRs. You own all durable state. |
| "That discovered issue is out of scope, skip it" | File it: `bd create ... --deps discovered-from:<task-id>`. Unfiled discoveries are lost. |
| "A fork is the safest resume — it has all the context" | That's why it's the most expensive dispatch possible. A fix round needs the brief, the report, and the findings — not your whole session. Resume or go cheap. |
| "Inline reviewer reports are easier to adjudicate" | You adjudicate from the findings list. The full report belongs in a file — inline prose taxes every turn for the rest of the session. |
| "This decision feels hard, I should handle it carefully myself" | Feeling hard IS the trigger signal you can't trust. Check the structural triggers; if one fires, dispatch an adjudicator. |
| "The implementer spawned its own reviewer — free extra assurance" | It's a duplicate seat reviewing the same diff; the task review is the gate. A worker-spawned reviewer is a defect to flag, not rigor. |
| "This needs a human — I'll park the run and wait" | Only the four stop classes stop you. Everything else is a ruling: decide, bd note it, keep going. The roll-up at Finish is where it reaches them. |
| "I'll summarize the report in my own words for the bd note" | The report already has paste-ready bd note text. Re-narrating it costs your context every turn for the rest of the run. Paste it. |
| "I forgot the ID, let me `bd list \| grep` for it" | `bd create` printed it. A bead you created this session is a scroll-back, not a search. |
