# Dispatching the Implementer

Part of subagent-driven-development. Step 1 of the task loop.

Claim the task (`bd update <task-id> --claim`) and record BASE
(`git rev-parse HEAD`) before dispatching — the review package and fix-round
diffs need it.

- **Task brief:** run this skill's `bash scripts/task-brief <task-id>` — it reads
  the task straight out of bd (`bd show <task-id> --json`: title, description,
  design, notes) into a uniquely named file, under the epic's goal and Global
  Constraints (which bind every task), and prints the path. Compose the
  dispatch so the brief stays the single source of requirements. Your dispatch
  should contain: (1) one line on where this task fits in the project; (2) the
  brief path, introduced as "read this first — it is your requirements, with
  the exact values to use verbatim"; (3) interfaces and decisions from earlier
  tasks that the brief cannot know; (4) your resolution of any ambiguity you
  noticed in the brief; (5) the governing
  decisions for this task — its design, plus the paths of recorded decisions
  that bear on it (escalation.md); (6) the report-file path and report
  contract. Exact
  values (numbers, magic strings, signatures, test cases) appear only in the
  brief. Never make a subagent read bd issues directly.
- **Report file:** name the implementer's report file after the brief
  (brief `…/task-<task-id>-brief.md` → report `…/task-<task-id>-report.md`)
  and put it in the dispatch prompt. The implementer writes the full report
  there and returns only status, commits, a one-line test summary, and
  concerns.
- A dispatch prompt describes one task, not the session's history. Do not
  paste accumulated prior-task summaries ("state after Tasks 1-3") into
  later dispatches. A fresh subagent needs its task, the interfaces it
  touches, and the global constraints. Nothing else.
- The dispatch carries the no-subagents contract (it is in the
  implementer template): the implementer never dispatches subagents —
  not helpers, and never a reviewer. Review arrives from you, after the
  report. In real sessions, every reviewer a worker spawned duplicated
  the task review the controller dispatched anyway — a full extra
  review seat per task.
- If an earlier task parked a finding in the area this task touches, carry a
  pointer to that task's bead in the dispatch.
- Record the implementer's agent identity from the dispatch result —
  fix-loop rounds 1-3 resume this agent.
- Never dispatch multiple implementation subagents in parallel (conflicts).
- Subagents never create or close bd issues, push to a remote, or create PRs.
  You manage all of those.

Template: [implementer-prompt.md](../implementer-prompt.md)

**Waiting on dispatched subagents:** never poll a wait interface with
short timeouts, and never sit in one silent, open-ended wait either.
While you have local work — bd notes, packaging the next review,
reading reports — keep working; child results arrive on their own.
When you are genuinely idle, wait in bounded stretches (five to ten
minutes, where your platform allows), and between stretches reconcile
your live children: list them, and chase any that finished without
reporting. A bounded stretch keeps nearly
all of a long wait's efficiency while guaranteeing a stuck or lost
child is noticed within minutes, not at the end of the session.
