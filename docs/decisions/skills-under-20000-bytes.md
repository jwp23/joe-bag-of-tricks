# Keep every SKILL.md under 20,000 bytes

## Decision

Every `SKILL.md` stays under 20,000 bytes. Text needed only at one step moves to `references/`, and
the step names the file. The v7.1.0 sync brings `brainstorming`, `executing-plans` and
`writing-skills` under the limit. `subagent-driven-development` (54 KB) followed in its own PR
(joe-bag-of-tricks-c11, Joe's ruling 2026-12-29). `.claude/scripts/check-skill-size.sh` enforces it.

## Rationale

Upstream v7.0.1 reports that after a compaction Claude Code re-attaches each skill cut off at 20,000
characters; in one session subagent-driven-development lost its five-round cap and ran 18 fix rounds
on one task (obra/superpowers #2481). The cutoff is upstream's finding, not measured here. Bytes are
never fewer than characters, so the byte limit is the safe side.

For `subagent-driven-development` the cut landed inside Model Selection, so the task loop, fix loop,
final review and finish steps were all past it. Measured with a compacted-session probe (Sonnet, six
situations, two runs each, no hint that files may be read): with the old text, 10 of 12 runs noticed
the cut and re-read the whole 54 KB file; two acted on the fragment, and one of those closed the epic
without checking its acceptance criteria. With the split, 12 of 12 opened the right reference file
and answered correctly, on roughly 40% fewer input tokens in most situations. With the full text in
context, the old and new versions behaved the same at the start, overlap and review steps.

Moving text intact is not enough. Review of the first split found four rules that survived in a file
the controller had no reason to open at the moment the rule applied. When splitting a skill, check
for each moved rule which step opens its file.

The Common Rationalizations table stays in SKILL.md, all rows, under the 2026-09-07 ruling: a
controller who needs it is not motivated to open a file for it.

`joe-magic-bootstrap`'s `project` skill is also over the limit and is tracked separately.
