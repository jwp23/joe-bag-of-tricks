# ADR-010: Brainstorming Looks First, Proposes Early, and Lets a Shown Change Skip the Write-Up

## Context

ADR-009 put `brainstorming` on upstream v7.0.0's conversational spine: an opt-out line plus one open
question as the first message. Upstream retuned it three times in response to user reports that the
questions were formulaic (v7.0.1, v7.0.2, v7.1.0; obra/superpowers #2530). The rebuilt first message
reads the project, plays the request back with what was found, and asks only what would change the
build.

Baseline on the fork's v7.0.0 text (three `claude -p` runs, a small CLI repo, a request that stated
its own reason): 3/3 opened with the opt-out line and "walk me through the last time...", and read no
project file.

## Decision

Follow upstream v7.1.0, with the fork's artifacts substituted as in ADR-009 (Joe, 2026-12-29).

1. **Look before asking.** Read the project, including `docs/designs/`, before the first message.
2. **Approaches are chosen in conversation**, in a message of their own, before anything is written.
   record-decision captures the pick.
3. **Three write-up sizes.** A change shown whole in a message is its own design: no bead, no plan.
   A small change is one bd task whose `--design` holds the short design. A project keeps the living
   design doc, the bd epic, and writing-plans.

Upstream sends small changes through a design doc and a plan. The fork does not: ADR-007 keeps
per-change specs in bd, and one task needs no hierarchy.

After the edit, 3/3 runs read the project, restated the request, and proposed a design to approve.

## Trade-offs

**Cost accepted: the first message is longer**, about 200-500 words instead of two sentences, in
exchange for fewer rounds.

**Cost accepted: a change shown whole leaves no bead.** The approval is in the conversation and the
record is the commit.

**Rejected: a bd task for every change.** It adds tracker work to edits smaller than the task text.

> Supersedes ADR-009 in part (the first message, and the small-change row); its spine, artifact
> substitutions, and builder check stand.
