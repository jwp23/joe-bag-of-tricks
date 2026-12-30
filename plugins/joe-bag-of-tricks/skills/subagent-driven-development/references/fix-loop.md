# The Fix Loop

Part of subagent-driven-development. Step 4 of the task loop: the review reported
spec ❌, a Critical or Important finding, or a ⚠️ item you confirmed as a real
gap.

Before the loop starts, three routes leave it immediately:

- Record Minor findings on the task bead as you go
  (`bd note <task-id> "Minor (deferred): <one-liner>"`), and point the final
  whole-branch review at the closed tasks under the epic (`bd show <task-id>`)
  so it can triage which must be fixed before merge. A roll-up nobody reads is
  a silent discard. Minor findings never enter the loop.
- A mechanical-tier reviewer's self-fixed trivial item (see reviewing.md)
  leaves the loop immediately too — it arrives already fixed and committed,
  not as an open finding, so there is nothing left for a fix dispatch to do.
  Record it on the task bead the same way as a Minor
  (`bd note <task-id> "Self-fixed (trivial): <one-liner>"`).
- A finding labeled plan-mandated — or any finding that conflicts with what
  the task's design requires — is yours to rule on: weigh the finding
  against the task text, decide with the spec as the binding authority (via
  the adjudicator dispatch when a structural trigger fires — see
  escalation.md), and record the ruling as a `bd note` before you act on it. Do
  not dismiss the finding because the plan mandates it, and do not dispatch
  a fix that contradicts the plan without a recorded ruling.

**If the next task was already dispatched over this review** (its bead carries
an `Overlap:` note), read the "If N's review then opens findings" part of
[batching-and-overlap.md](batching-and-overlap.md) before round 1: you wait for
that implementer to report before any fix, and FIX_BASE is different.

Everything else enters the loop. A fix round is one fix dispatch plus one
scoped re-review. Five rounds maximum per task:

**Rounds 1-3 — resume the original implementer.** Send it the open findings
verbatim. Its context is intact: it knows the task, the code, and its own
choices. If you cannot send another message to the live subagent, dispatch a
fresh implementer carrying the brief path, the report-file path, and the
findings — the report file is the persistent memory either way.

**Never dispatch a fork for a fix round.** A fork inherits the controller's
entire session context and runs on the controller's model — the most
expensive possible dispatch for what is usually the smallest diff of the
task, for what a resumed implementer or a fresh cheap-tier dispatch does at a
small fraction of the cost. Resume the implementer; when that's impossible, a fresh implementer with the brief
and report paths is the fallback — never a fork.

**Rounds 4-5 — dispatch a fresh implementer one step up the agent ladder**, with the brief path, the report-file path, the open
findings, and this framing: "A prior implementer attempted this task
[N] times; you own it now. Read the report file for what was tried." A loop
that survives three resumes usually means the implementer cannot see its
own problem — fresh eyes and a capability bump in one move.

**The ladder:** re-dispatch one step up the implementer
ladder (`implementer-mechanical` → `implementer` → `implementer-complex`) from
the agent that got stuck. The ladder tops out at `implementer-complex`.

**Every round, either way:** the implementer fixes, re-runs the tests
covering the amended code, appends its fix report to the same report file,
and returns the short contract. Before re-dispatching the reviewer, confirm
the fix report contains the covering tests, the command run, and the
output; dispatch the re-review once all three are present. Name the
covering test files in the fix message — a one-line fix does not need the
whole suite.

**The re-review is scoped.** Run `bash scripts/review-package FIX_BASE HEAD`
where FIX_BASE is the head the previous review saw, and dispatch
[re-review-prompt.md](../re-review-prompt.md) with the findings list, the
brief, the report file, the printed diff path, and the original review-file
path (the re-reviewer appends its round to that same file). The re-reviewer
verdicts each finding ADDRESSED or NOT ADDRESSED, flags new breakage in the
fix diff only, and notes out-of-scope observations — returning only those
three sets of one-liners plus the round verdict and the review file path
(its template's Return Contract section). New Critical/Important breakage
in the fix diff joins the open findings list. Out-of-scope observations go
to the task bead as deferred minors — they never extend the loop.

**After each round,** append to the task bead:
`bd note <task-id> "Fix round <R>/5: <X> addressed, <Y> open — <finding one-liners>; commits <a7>..<b7>"`

Never fix findings yourself in the controller session — your context stays
clean for coordination, and controller fixes skip review.

**The breaker.** When round 5's re-review still leaves findings open, stop
dispatching fixes. Trigger 3 has fired: dispatch the adjudicator once with
every open finding as one question packet (see [escalation.md](escalation.md)). You route each
ruling it returns — you hold the plan and the cross-task context it lacks:

- **The reviewer is wrong, or the point is contestable:** park it —
  `bd note <task-id> "Parked: <finding> — Ruling: <why the code stands>"`.
  The final review sees both sides.
- **Real, but nothing downstream builds on it:** park it the same way, with
  a ruling that says it's real and deferred.
- **Real and load-bearing** — a later task builds on it, or it reveals a
  plan defect: rule on the smallest change that unblocks the dependent work,
  record it (`bd note <task-id> "Ruling: <finding> — <what you decided and
  why>"`), and carry it into the next task's dispatch. Parking a structural
  failure silently lets every dependent task build on it. Stop only when the
  defect leaves every path forward a guess.

Escalate only at the cap. Escalating earlier to end a loop is
pre-judging with a different name. Every ruling is a `bd note` — a
silent discard is forbidden.
