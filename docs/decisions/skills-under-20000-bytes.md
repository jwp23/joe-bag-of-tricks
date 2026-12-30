# Keep every SKILL.md under 20,000 bytes

## Decision

Every `SKILL.md` stays under 20,000 bytes. Text needed only at one step moves to `references/`, and
the step names the file. The v7.1.0 sync brings `brainstorming`, `executing-plans` and
`writing-skills` under the limit. `subagent-driven-development` (about 54 KB) follows in its own PR
(joe-bag-of-tricks-c11, Joe's ruling 2026-12-29).

## Rationale

Upstream v7.0.1 reports that after a compaction Claude Code re-attaches each skill cut off at 20,000
characters; in one session subagent-driven-development lost its five-round cap and ran 18 fix rounds
on one task (obra/superpowers #2481). The cutoff is upstream's finding, not measured here. Bytes are
never fewer than characters, so the byte limit is the safe side.

No gate enforces this yet: SDD would fail it. Add one when the split lands.
