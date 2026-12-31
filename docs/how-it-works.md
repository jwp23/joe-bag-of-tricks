# How It Works: Agents, Loops, and Reviews

**Read when you want to know what the plugin does after you type something**: which agents run,
on which model, what each loop repeats and when it stops, and who checks whose work. For what
*you* type, see the [workflow guide](workflow-guide.md).

This document describes `joe-bag-of-tricks` as its skills and agents are written. The linked
source files are the authority; where this page and a source disagree, the source is right and
this page needs [an update](#keeping-this-document-current). An agent follows these files as
instructions, so read "does" as "is instructed to do" unless a script enforces it.

## 1. The whole picture

Blue is a decision you make. Yellow is an automatic check that can send work back. Everything else
runs by itself.

**↻ marks a loop.** An orange box holds steps that repeat, and the thick orange arrow goes back to
the start. A ↻ inside a single step means that step has its own loop; [§3](#3-the-loops) opens
each one up.

```mermaid
flowchart TD
    idea([You describe an idea]) --> brainstorm[Brainstorming: read code, ask, offer approaches]
    brainstorm --> size{How big is it?}

    size -->|shown whole| yes[You approve the change]
    size -->|small change| task[You approve the design on one bead]
    size -->|project| doc[Living design doc]

    doc --> builder[Builder check: can a stranger plan from this?]
    builder --> approve[You approve the design, then the epic and features]
    approve --> plan[Writing plans: tasks, tests, signatures]
    plan --> choose[You review the tasks and pick how to execute]

    yes --> direct[Direct: this session builds it test-first]
    task --> direct
    choose -->|native| native
    choose -->|subagent-driven| sdd
    beads([You hand over independent beads]) --> parallel[Parallel: one worktree and implementer per item]

    subgraph nativeloop[" "]
        native[Native: this session builds the task] --> nativetest[Tests must pass]
        nativetest ==>|↻ repeat for each task| native
    end
    subgraph sddloop[" "]
        sdd[Subagent-driven: fresh implementer builds the task] --> taskreview[↻ Task review and fixes, up to 5 rounds]
        taskreview ==>|↻ repeat for each task| sdd
    end

    nativetest -->|all tasks done| final[Whole-branch review]
    taskreview -->|all tasks done| final
    parallel --> branchreview[↻ Task review and fixes, up to 5 rounds per branch]
    branchreview --> security[Security review]
    direct --> dsecurity[Security review]

    dsecurity --> pr[Open PR]
    pr --> prci[↻ CI fixes until green, then CodeRabbit if installed]
    prci --> mergeok[You approve the merge]
    mergeok --> merger[pr-merger]

    final --> psecurity[Security review]
    psecurity --> grant{Merge granted?}
    grant -->|yes| shepherd[branch-shepherd: push and open PRs]
    grant -->|no| pr
    security --> shepherd
    shepherd --> trainci
    subgraph train[" "]
        trainci[↻ CI fixes, up to 3 attempts, CodeRabbit if installed, combined-behaviour check] --> automerge[branch-shepherd merges]
        automerge ==>|↻ repeat for each branch| trainci
    end

    merger --> done([Merged, main checked, worktree removed])
    automerge -->|all branches done| done

    classDef human fill:#cfe2ff,stroke:#1f5fbf,color:#0b2447
    classDef gate fill:#fff0b3,stroke:#a67c00,color:#3d2e00
    class yes,task,approve,choose,mergeok human
    class builder,nativetest,taskreview,final,branchreview,security,dsecurity,psecurity,prci,trainci gate
    classDef loop fill:#fff7ef,stroke:#d9660a,stroke-width:2px,color:#5c2a00
    class nativeloop,sddloop,train loop
    linkStyle 15,17,34 stroke:#d9660a,stroke-width:4px
```

A quick, clear request ("make the icon blue") skips the approval steps and is simply done.

The diagram shows the usual delivery for each path. Direct work can also go to `branch-shepherd`.
Planned work merges unattended only when you or the project's instructions have granted the merge
([how to grant it](workflow-guide.md#letting-planned-work-merge-on-its-own)). An instruction not to
merge beats a grant, a grant added by the branch being delivered doesn't count, and a grant can hold
some changes back for you to acceptance-test. An Important security finding left unfixed also holds
the merge: the PR opens and waits for you to approve deferring it.

### The four execution paths

| Path | Who writes the code | Reviewed during the work | Reviewed at the end | Usual delivery |
|---|---|---|---|---|
| **Direct** (a single bead) | This session | No separate reviewer | Security review; a code review where `requesting-code-review` applies | Step by step; you approve the merge |
| **Native** | This session | No separate reviewer; tests gate each task | Whole-branch review; security review | `branch-shepherd` with a merge grant; otherwise step by step |
| **Subagent-driven** | A fresh agent per task | Task review after every task | Whole-branch review; security review | `branch-shepherd` with a merge grant; otherwise step by step |
| **Parallel** | A fresh agent per branch, 4-5 at once by default | Task review on every branch | Security review | `branch-shepherd`, which merges |

On the direct path, a session already carrying a lot of context hands the bead to a dispatched
implementer instead of building it.

Sources: [brainstorming](../plugins/joe-bag-of-tricks/skills/brainstorming/SKILL.md),
[writing-plans](../plugins/joe-bag-of-tricks/skills/writing-plans/SKILL.md),
[executing-plans](../plugins/joe-bag-of-tricks/skills/executing-plans/SKILL.md),
[subagent-driven-development](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/SKILL.md),
[dispatching-parallel-agents](../plugins/joe-bag-of-tricks/skills/dispatching-parallel-agents/SKILL.md),
[finishing-a-development-branch](../plugins/joe-bag-of-tricks/skills/finishing-a-development-branch/SKILL.md),
[delivery](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/references/delivery.md)

## 2. Who does the work

The **controller** is your session. It dispatches agents, reads their reports, makes rulings, and
owns bd. A dispatched agent starts with a fresh context: it gets a brief, not your conversation.

### Named agents

Each pins its own model and effort in [`agents/`](../plugins/joe-bag-of-tricks/agents/).

| Agent | Model / effort | Gets | Returns | Limits |
|---|---|---|---|---|
| `implementer-mechanical` | haiku / low | Task brief with the code already specified | Status, commits, test result, report file | Doesn't debug; stops at the first unexpected failure |
| `implementer` | sonnet / medium | Task brief | Same | Default tier |
| `implementer-complex` | opus / high | Task brief, or a task others got stuck on | Same | Top of the implementer ladder |
| `debugger` | opus / high | Bug brief or failure evidence | Same | Won't ship a fix for a cause it hasn't established |
| `adjudicator` | fable / high | File paths and one question | A ruling, the reason, and the cost if wrong | Read-only; one answer, then gone |
| `branch-shepherd` | sonnet / medium | Reviewed branches in merge order | One outcome table | Never force-pushes; never skips hooks |
| `coderabbit-reviewer` | sonnet / low | A PR number | Findings applied, deferred, rejected, or escalated | Leaves design-level findings for the caller |
| `pr-merger` | haiku / low | A PR number | Merge commit and CI result | Doesn't fix anything |

The four agents that write code share one
[contract](../plugins/joe-bag-of-tricks/skills/implementer-contract/SKILL.md): stay in scope, commit
locally, review your own diff, and report. They can't push, open PRs, touch bd, or dispatch other
agents.

### Roles filled by a general-purpose agent

These have a prompt template instead of an agent definition. The dispatcher picks the model.

| Role | Model | Reads | Template |
|---|---|---|---|
| Builder check | Not specified | The design doc only | [builder-check-prompt](../plugins/joe-bag-of-tricks/skills/brainstorming/builder-check-prompt.md) |
| Task reviewer | sonnet; opus if risky; never haiku | Brief, implementer's report, task diff | [task-reviewer-prompt](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/task-reviewer-prompt.md) |
| Scoped re-reviewer | haiku or sonnet | Open findings and the fix diff | [re-review-prompt](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/re-review-prompt.md) |
| Whole-branch reviewer | fable, or the best available | Whole-branch diff, requirements, deferred findings | [code-reviewer](../plugins/joe-bag-of-tricks/skills/requesting-code-review/code-reviewer.md) |
| Security reviewer | Not specified | Files changed on the branch | [security-reviewer](../plugins/joe-bag-of-tricks/skills/security-review/security-reviewer.md) |

Planning also sends an `Explore` agent to survey the codebase, so whole files stay out of the
planning context.

## 3. The loops

Each loop has a trigger, a limit, and a defined result when it reaches that limit.

### Test-first loop

- **Runs when:** any feature or fix is written, on every path.
- **Repeats:** write a test, watch it fail, write the least code that passes, watch it pass, clean up.
- **Limit:** none. It repeats per behavior.
- **Source:** [test-driven-development](../plugins/joe-bag-of-tricks/skills/test-driven-development/SKILL.md)

### Debugging loop

- **Runs when:** a bug, a failing test, or surprising behavior appears.
- **Repeats:** find the root cause, compare with working code, test one hypothesis, fix.
- **Limit:** three failed fixes.
- **At the limit:** stop fixing and question the design.
- **Source:** [systematic-debugging](../plugins/joe-bag-of-tricks/skills/systematic-debugging/SKILL.md)

### Builder check

- **Runs when:** a project's design doc is written, before you see it.
- **Does:** a fresh agent lists what it would have to guess to plan the work. The session answers
  what it can and brings you the rest.
- **Limit:** one round of questions.
- **Source:** [builder-check](../plugins/joe-bag-of-tricks/skills/brainstorming/references/builder-check.md)

Writing-plans has no equivalent. The session checks its own plan against the spec, then you review
it ([ADR-003](adr/003-self-review-plan-spec-independent-review-code.md)).

### Task loop

- **Runs when:** subagent-driven work starts a task. Parallel work applies the same review and fix
  steps to each branch.
- **Before the first task:** scan the whole plan for conflicts and rule on each one.
- **Repeats:** claim the bead, write the brief, dispatch an implementer, review the diff, fix, close
  the bead.
- **Order:** one implementer writes in a worktree at a time. A mechanical task may start while the
  previous mechanical task is in review; small edits of the same shape may share one dispatch.
- **Ends when:** the plan has no open tasks. It doesn't pause for you between tasks.
- **Source:** [subagent-driven-development](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/SKILL.md)

### Fix loop

```mermaid
flowchart TD
    review[Task review] -->|clean| close([Close the bead])
    review -->|finding| fix

    subgraph loop[" "]
        fix[Fix the findings<br/>Rounds 1-3: same implementer<br/>Rounds 4-5: fresh implementer, one tier up] --> rereview{Scoped re-review: all fixed?}
        rereview ==>|↻ no: repeat, up to 5 rounds| fix
    end

    rereview -->|yes| close
    rereview -->|no, after round 5| rule[Adjudicator rules once]
    rule --> park[Record it, then park it or carry it into the next task]
    park --> close

    classDef gate fill:#fff0b3,stroke:#a67c00,color:#3d2e00
    class review,rereview gate
    classDef loop fill:#fff7ef,stroke:#d9660a,stroke-width:2px,color:#5c2a00
    class loop loop
    linkStyle 3 stroke:#d9660a,stroke-width:4px
```

- **Runs when:** the task review finds a spec failure, a Critical or Important finding, or a
  confirmed gap. Minor findings are recorded and deferred.
- **Limit:** five rounds per task.
- **At the limit:** the adjudicator rules once, the ruling goes on the bead, and work continues.
- **Source:** [fix-loop](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/references/fix-loop.md)

### Whole-branch review

- **Runs when:** every task in the plan is closed.
- **Subagent-driven:** one agent fixes all findings together, then one scoped re-review.
- **Native:** the session fixes Critical and Important findings itself. A test that fails first
  proves each fix, and there is no re-review.
- **Limit:** one round of fixes. What remains is ruled on and reported.
- **Source:** [final-review](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/references/final-review.md)

### CI loop

- **Runs when:** a PR check fails.
- **Repeats:** find the cause, reproduce it locally, fix, push, wait.
- **Limit with `branch-shepherd`:** three attempts. It stops sooner if the failure doesn't
  reproduce locally or a fix only moves it.
- **At the limit:** the branch is marked BLOCKED and the train moves on. A failure that reproduces
  goes to `debugger`; one that doesn't comes to you.
- **Limit step by step:** none stated. It repeats until the checks pass.
- **Source:** [branch-shepherd](../plugins/joe-bag-of-tricks/agents/branch-shepherd.md)

### Delivery train

- **Runs when:** `branch-shepherd` gets one or more reviewed branches.
- **Does:** pushes every branch first so CI runs in parallel, then finishes and merges them one at
  a time. Before each later merge, it checks that branches which passed alone also work together.
- **CodeRabbit:** detected once per train. Correct findings are applied, or filed as issues when out
  of scope. Wrong ones get a reply. A design-level finding blocks the PR for you.
- **Limit:** six branches per dispatch. Longer trains run as consecutive batches.
- **Source:** [branch-shepherd](../plugins/joe-bag-of-tricks/agents/branch-shepherd.md)

## 4. Which reviews run where

| Check | Independent of the author? | Direct | Native | Subagent-driven | Parallel |
|---|---|---|---|---|---|
| Author's own check | No | Yes | Yes | Yes | Yes |
| Task review: spec and quality | Yes | No | No | Every task | Every branch |
| Whole-branch review | Yes | No¹ | Yes | Yes | No |
| Security review | Yes | Yes | Yes | Yes | Yes, per branch or per batch |
| CI | Yes | Yes | Yes | Yes | Yes |
| CodeRabbit, if installed | Yes | Yes | Yes | Yes | Yes |
| Combined-behaviour check | Yes | No | One branch, so none | One branch, so none | Yes |

¹ `requesting-code-review` asks for a review of a major feature and before a merge to main, using
the same reviewer template. No step in the direct path dispatches it.

What each review can miss:

- **Task review** sees one task's diff, so it can miss problems between tasks. It reads the
  implementer's test evidence and doesn't rerun the suite.
- **Whole-branch review** sees how tasks fit together, but gives each one less attention.
- **Security review** covers eight fixed categories in changed files.
- **Combined-behaviour check** looks for one branch breaking another's rule. It works best when the
  dispatch names those rules.

### Known gaps

- **Parallel work merges without checking for a grant.** `dispatching-parallel-agents` dispatches
  `branch-shepherd`, which merges unattended, whether or not anyone granted the merge.
- **Late commits are not security-reviewed.** CI fixes, CodeRabbit suggestions and conflict
  resolutions that `branch-shepherd` commits after the review merge without a second one.

## 5. Decisions, escalation, and memory

### What stops a run

During planned work, only these four wait for you:

1. An irreversible or destructive operation.
2. A security-sensitive action.
3. A side effect outside the worktree that normally needs your approval, including a merge nobody
   granted.
4. A plan so broken that every path forward is a guess.

For anything else, the controller decides and records a `Ruling:` on the bead with the reason and
the cost if it's wrong. The final message lists every ruling and every deferred finding.

### What calls the adjudicator

The triggers are events that can be counted or compared, because "this feels hard" is a poor signal:

1. Two agents contradict each other on a fact.
2. An agent's output conflicts with a named, recorded decision.
3. The fix loop ends round 5 with open findings. In parallel work, the same check fails twice on one
   branch after a fix aimed at it.
4. A Critical finding touches data loss, security, or user files.

Source: [escalation](../plugins/joe-bag-of-tricks/skills/subagent-driven-development/references/escalation.md)

### Where state lives

| Place | Holds | Survives compaction? |
|---|---|---|
| bd | Spec for the change, tasks, status, rulings, deferred findings | Yes |
| git | Code, commits, living design docs, decision records | Yes |
| `.joe-bag-of-tricks/sdd/` | Briefs, reports, diffs, reviews; deleted at the end | Yes, but disposable |
| Conversation | The controller's working memory | Only as a summary |

Agents exchange file paths rather than full text because anything pasted into the controller is
reread on every later turn. After a compaction, a run resumes from bd and git.

A [session-start hook](../plugins/joe-bag-of-tricks/hooks/hooks.json) loads the skill that tells the
session to check for relevant skills. It runs at startup, after `/clear`, and after a compaction.

## 6. Comparison profile

Copy the table and fill in the last column for another workflow. Record what it is instructed to do
and link the source, as this page does. A blank means "not checked"; write "none" when you looked
and found nothing.

| Dimension | joe-bag-of-tricks | Other workflow |
|---|---|---|
| Unit of work | A bd task with its own tests, sized for one review | |
| Source of truth | The epic and living design doc for intent; bd for progress; git for code | |
| Design before code | Required, with your approval, except for quick clear requests or when you opt out | |
| Your decisions | Approach, design, features, tasks, and execution method; the merge, unless you granted it; deferring an unfixed Important security finding | |
| Work done without you | Planned work runs from task approval to a green PR, or to merge with a grant, apart from four stop conditions | |
| Context isolation | Fresh context per task or branch; direct and native work share the session | |
| Parallelism | One worktree per independent item; one writer per worktree | |
| Model choice | Cheapest tier that fits, by role; escalates on events, not feel | |
| Test discipline | Test first, with the failure observed | |
| Independent review | Per task, per branch, or once at the end, depending on path | |
| Security review | Every path, once per branch or batch | |
| Retry limits | 5 fix rounds; 3 CI attempts; 1 whole-branch fix round; 3 failed debugging fixes | |
| When retries run out | Stronger agent, then a one-time ruling; blocked branches are reported | |
| Disagreements | An adjudicator with fresh context, called by four triggers | |
| Recovery | Resume from bd and git after a compaction or crash | |
| Delivery | PR, CI, squash merge, check of main, cleanup | |
| Audit trail | Rulings and deferred findings on beads and in the final message | |
| Main cost | Fresh contexts: subagent-driven work pays for at least two per task | |
| Requirements | Claude Code, bd, git, and `gh` with GitHub PRs | |

Three questions tell you more than counting agents:

1. **Who can reject the work, and what do they see?** A reviewer that shares the author's context
   shares its blind spots.
2. **What happens when a loop doesn't converge?** Look for a number and a next step.
3. **What do you find out afterward?** Look for a record of decisions made without you.

## Keeping this document current

Update this page in the same PR as any change to how the workflow behaves. Start with the row that
matches the change:

| If you change | Update |
|---|---|
| An agent's model, effort, tools, or limits; or add or remove an agent | §2, and the agent table in [workflow-guide §3](workflow-guide.md#3-effort--model-tiers) |
| A reviewer's model, template, or inputs | §2 and §4 |
| A loop's trigger, steps, limit, or result at the limit | §3, and "Retry limits" in §6 |
| Which reviews a path runs | §1 table and diagram, §4, and §6 |
| A point where you approve something | §1 diagram and "Your decisions" in §6 |
| A stop condition, adjudicator trigger, or where state lives | §5 and §6 |
| A path or phase, added or removed | Every section |
| Something listed under known gaps | Remove or correct the gap, and update §4 and §6 |

Wording changes that leave behavior alone need no update.

Before you commit:

1. Check each changed statement against its source file, not against memory or this page.
2. Search this page and `workflow-guide.md` for the old number, model, or name.
3. Look at both diagrams rendered on the GitHub branch. Draw every loop as described in §1. The first one must still make sense to
   someone who reads nothing else.
4. Keep detail in the source files. This page says what happens and links to how.
