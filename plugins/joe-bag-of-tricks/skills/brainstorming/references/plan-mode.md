# Plan Mode Integration

Part of brainstorming.

When you are in plan mode (`EnterPlanMode` / `/plan`) and the user asks to
brainstorm or design, this skill still applies. Plan mode limits your
tools (no Write/Edit), so the workflow adapts:

1. The conversation, playback, and sizing run unchanged — they are
   conversational and work with available tools.
2. A quick task, a change you showed whole, or a small change exits via
   `ExitPlanMode` with the design as the plan.
3. For a project, write a summary to the plan file: intent, goals and
   non-goals, the how-it-gets-made calls, key decisions, and note that
   next steps are the design doc, builder check, and bd epic creation.
4. Call `ExitPlanMode` to present the design for approval.
5. After approval (now outside plan mode with full tools): a small change
   gets its one bd task, carrying the approved design, before you build it.
   For a project, write or
   update the design doc, run the builder check, create the bd hierarchy,
   invoke writing-plans.

**The conversation IS the plan mode output.** File operations happen after
exiting plan mode.
