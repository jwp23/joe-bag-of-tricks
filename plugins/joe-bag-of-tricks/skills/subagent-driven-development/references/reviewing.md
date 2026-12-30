# Reviewing the Task

Part of subagent-driven-development. Step 3 of the task loop.

- Hand the reviewer its diff as a file: run this skill's
  `bash scripts/review-package BASE HEAD` and pass the reviewer the file path
  it prints (or, without bash: `git log`, `git diff --stat`,
  and `git diff -U10` for the range, redirected to one uniquely named
  file). The output never enters your own context, and the reviewer sees
  the commit list, stat summary, and full diff with context in one Read
  call. Use the BASE you recorded before dispatching the implementer —
  never `HEAD~1`, which silently truncates multi-commit tasks. Never
  dispatch a task reviewer without a diff file.
- **Reviewer inputs:** the task reviewer gets four paths — the same brief
  file, the report file, the review package, and the review-file path it
  writes its own report to — plus the global constraints that bind the
  task.
- **Reviewer return contract:** the reviewer writes its FULL report to a
  file (brief `…-brief.md` → review `…-review.md`) and returns only the two
  verdicts plus Critical/Important findings as one-liners (≤15 lines) —
  the template's Return Contract section spells out exactly what stays out
  (Strengths, Minor findings, the Assessment reasoning). Reviewer prose
  returned inline is permanently resident in the controller's context and
  re-read every turn after — across a multi-task epic that is thousands of
  tokens of pure bloat. The findings list must still be complete enough to
  run the fix loop without opening the file.
- The global-constraints block you hand the reviewer is its attention
  lens. Copy the binding requirements verbatim from the epic's Global
  Constraints (`bd show <epic-id>` — the design field set during
  writing-plans) or the spec: exact values, exact formats, and the stated
  relationships between components ("same layout as X", "matches Y"). The
  reviewer's template already carries the process rules (YAGNI, test
  hygiene, review method) — the constraints block is for what THIS
  project's spec demands. Name the governing-decision paths in that block
  and ask for any conflict with them: the reviewer is what performs
  trigger 2's comparison.
- Do not add open-ended directives like "check all uses" or "run race tests
  if useful" without a concrete, task-specific reason
- Do not ask a reviewer to re-run tests the implementer already ran on the
  same code — the implementer's report carries the test evidence
- Do not pre-judge findings for the reviewer — never instruct a reviewer to
  ignore or not flag a specific issue. If you believe a finding would be a
  false positive, let the reviewer raise it and adjudicate it in the review
  loop. If the prompt you are writing contains "do not flag," "don't treat X
  as a defect," "at most Minor," or "the plan chose" — stop: you are
  pre-judging, usually to spare yourself a review loop.
- **Mechanical-tier exception (trivial fixes only):** when the task's
  implementer was `implementer-mechanical`, say so in the dispatch and grant
  the reviewer permission to fix a trivial wording, comment, or doc-accuracy
  issue directly on the branch — commit it separately and report it under a
  "Self-Fixed (Trivial)" heading, not as a Critical/Important/Minor finding.
  Scope it to wording and doc-accuracy only: anything touching logic, tests,
  or structure is still a finding for the normal fix loop, even on this
  tier. Standard and complex tasks keep the reviewer strictly read-only —
  this exception never extends past mechanical. The shared reviewer
  templates still say "read-only... do not mutate... in any way" — since
  you are not editing that template, state explicitly in the dispatch that
  this permission supersedes that line for this task only, scoped to the
  trivial fix just described, so the reviewer isn't left holding two
  contradictory instructions. Grant it here regardless of whether you've
  decided to overlap N+1 yet — that decision may not exist at this point in
  the run. The gate is enforced on the other side: Overlap's own third
  precondition (batching-and-overlap.md) checks this grant at the moment overlap is actually
  decided, and blocks it outright when N's reviewer carries it. Because the
  terse Return Contract in task-reviewer-prompt.md
  enumerates the final message exhaustively and has no room for a
  self-fixed item, also tell the reviewer in the dispatch to name the
  self-fixed item as a one-liner in its terse return, not only under the
  "Self-Fixed (Trivial)" heading in the review file — otherwise the extra
  commit and the item both go unseen by you until you open the file.

The task reviewer may report "⚠️ Cannot verify from diff" items — requirements
that live in unchanged code or span tasks. These do not block the rest of the
review, but you must resolve each one yourself before closing the task: you
hold the plan and cross-task context the reviewer lacks. If you confirm an
item is a real gap, treat it as a failed spec review — it enters the fix loop
with the other findings.

Template: [task-reviewer-prompt.md](../task-reviewer-prompt.md)
