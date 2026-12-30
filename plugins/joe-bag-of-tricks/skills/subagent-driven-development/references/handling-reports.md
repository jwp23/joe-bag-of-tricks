# Handling a Report That Isn't DONE

Part of subagent-driven-development. Step 2 of the task loop.

**DONE_WITH_CONCERNS:** The implementer completed the work but flagged doubts. Read the concerns before proceeding. If the concerns are about correctness or scope, address them before review. If they're observations (e.g., "this file is getting large"), note them and proceed to review.

**NEEDS_CONTEXT:** The implementer needs information that wasn't provided. Provide the missing context and re-dispatch — unless the report is a failure the implementer could not explain, which follows the BLOCKED list's item 2 (dispatch `debugger`) instead.

**BLOCKED:** The implementer cannot complete the task. Assess the blocker:
1. If it's a context problem, provide more context and re-dispatch the same agent type
2. If it's a failure the implementer could not explain — a test or command that fails against
   what the brief says — dispatch `joe-bag-of-tricks:debugger` with the brief path, the report
   file, and the failure evidence from the report
3. If the task requires more reasoning, re-dispatch one step up the implementer
   ladder (`implementer-mechanical` → `implementer` → `implementer-complex`)
4. If the task is too large, break it into smaller pieces
5. If the plan itself is wrong, rule on the correction, record it
   (`bd note <task-id> "Ruling: ..."`), and re-dispatch with the ruling
   carried in the dispatch

A BLOCKED from `debugger` has no tier above it. It is a context problem (1), a plan problem
(the last item), or your human partner's call — never a reason to send the task back to an
implementer tier.

**Never** ignore an escalation or force the same agent type to retry without changes. If the implementer said it's stuck, something needs to change.

**Escalation is the safety net:** If `implementer-mechanical` reports BLOCKED, re-dispatch `implementer`. If `implementer` reports BLOCKED, re-dispatch `implementer-complex`. The exception is a BLOCKED or NEEDS_CONTEXT that reports a failure the implementer could not explain: that goes to `debugger`, not up the ladder — the ladder adds reasoning, `debugger` adds the procedure. Never retry the same agent type without changing something (see the BLOCKED list above).
