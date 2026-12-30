---
name: writing-skills
description: Use when creating new skills, editing existing skills, or verifying skills work before deployment
---

# Writing Skills

## Overview

**Writing skills IS Test-Driven Development applied to process documentation.**

**Personal skills live in agent-specific directories (`~/.claude/skills` for Claude Code, `~/.agents/skills/` for Codex)** 

You write test cases (pressure scenarios with subagents), watch them fail (baseline behavior), write the skill (documentation), watch tests pass (agents comply), and refactor (close loopholes).

**Core principle:** If you didn't watch an agent fail without the skill, you don't know if the skill teaches the right thing.

**REQUIRED BACKGROUND:** You MUST understand test-driven-development before using this skill. That skill defines the fundamental RED-GREEN-REFACTOR cycle. This skill adapts TDD to documentation.

**Official guidance:** For Anthropic's official skill authoring best practices, see references/anthropic-best-practices.md. For the complete guide covering planning, testing, distribution, and the skill-creator tool, see references/anthropic-skills-guide.md. This skill provides additional TDD-focused methodology that complements the official guidance.

## Which Engine: writing-skills or skill-creator?

**Decide this before you start.** writing-skills and skill-creator are complementary engines, not rivals — but they suit different skills, and picking wrong wastes effort or leaves quality on the table. The deciding question: **what does "good" mean for this skill, and how would you verify it?**

| If the skill is... | "Good" means... | Drive iteration with | Discipline machinery (pressure scenarios, rationalization tables, red flags) |
|---|---|---|---|
| **Discipline / process** — TDD, verification, a workflow with gates | the agent complies with a rule under pressure | **writing-skills** (this skill) | Core — use it all |
| **Generative / artifact** — emits a docx, chart, report, beads tree, code | the output is good, gradable on a spectrum | **skill-creator** — run on real prompts vs. baseline, grade the outputs, iterate; bundle any helper every run re-derives | Mostly N/A — a skill with no rule to violate has nothing to pressure-test; forcing it is theater |
| **Hybrid** — a process that also emits an artifact | both | author structure here, iterate the output with skill-creator | Use for the rule parts only |

**For generative skills, skill-creator's eval loop is the PRIMARY engine, not optional polish to skip.** It gives you what you actually need — look at many generated outputs, grade them, tune — plus script-bundling, description-trigger tuning, and packaging. Don't hand-roll that loop.

**Every skill type still uses this skill's authoring rules:** the Iron Law (baseline first — for a generative skill, "baseline" = what a fresh agent produces *without* the skill, so you can see the quality gap it must close), CSO/description rules, file organization, one-excellent-example, and reuse discipline. Engine choice changes how you *iterate*, not whether you start from a baseline.

## What is a Skill?

A **skill** is a reference guide for proven techniques, patterns, or tools. Skills help future Claude instances find and apply effective approaches.

**Skills are:** Reusable techniques, patterns, tools, reference guides

**Skills are NOT:** Narratives about how you solved a problem once

## TDD Mapping for Skills

| TDD Concept | Skill Creation |
|-------------|----------------|
| **Test case** | Pressure scenario with subagent |
| **Production code** | Skill document (SKILL.md) |
| **Test fails (RED)** | Agent violates rule without skill (baseline) |
| **Test passes (GREEN)** | Agent complies with skill present |
| **Refactor** | Close loopholes while maintaining compliance |
| **Write test first** | Run baseline scenario BEFORE writing skill |
| **Watch it fail** | Document exact rationalizations agent uses |
| **Minimal code** | Write skill addressing those specific violations |
| **Watch it pass** | Verify agent now complies |
| **Refactor cycle** | Find new rationalizations → plug → re-verify |

The entire skill creation process follows RED-GREEN-REFACTOR.

## When to Create a Skill

**Create when:**
- Technique wasn't intuitively obvious to you
- You'd reference this again across projects
- Pattern applies broadly (not project-specific)
- Others would benefit

**Don't create for:**
- One-off solutions
- Standard practices well-documented elsewhere
- Project-specific conventions (put in CLAUDE.md)
- Mechanical constraints (if it's enforceable with regex/validation, automate it—save documentation for judgment calls)

## Skill Types

### Technique
Concrete method with steps to follow (condition-based-waiting, root-cause-tracing)

### Pattern
Way of thinking about problems (flatten-with-flags, test-invariants)

### Reference
API docs, syntax guides, tool documentation (office docs)

## Directory Structure


```
skills/
  skill-name/
    SKILL.md              # Main reference (required)
    supporting-file.*     # Only if needed
```

**Flat namespace** - all skills in one searchable namespace

**Separate files for:**
1. **Heavy reference** (100+ lines) - API docs, comprehensive syntax
2. **Reusable tools** - Scripts, utilities, templates

**Keep inline:**
- Principles and concepts
- Code patterns (< 50 lines)
- Everything else

## Writing SKILL.md

A skill's `description` says what the skill does and when to use it:
capabilities, triggering conditions, symptoms. It never summarizes the
skill's workflow, because an agent that reads a workflow summary follows it
instead of reading the skill.

**Keep every SKILL.md under 20,000 bytes.** After a compaction, Claude Code
re-attaches each skill cut off at 20,000 characters, and whatever sits past
that point is gone for the rest of the session. Move step-specific detail into
`references/` and name the file at the step that needs it.

When you write or change a skill's frontmatter, name or description, or need
to cut its size, read [references/discovery.md](references/discovery.md): the
SKILL.md template, every frontmatter field, string substitutions, dynamic
context injection, description and keyword guidance, naming, token budgets,
and cross-referencing other skills.

## How-To-Work Lines: State the Cost, Not the Procedure

A line that tells an agent HOW to work names the **cost being avoided** and leaves the method
open. Phrased as a procedure, the same rule is executed as a literal step, and it displaces
whatever better strategy the model already had.

- ❌ Procedure: "Read each file you will edit once, in full, before you edit it."
- ✅ Cost: "What costs you is reading the same file twice, or in slices — not how many files you
  took in at once. Pulling several files in with one command beats one call per file."

**Ask it of every how-to-work line: is this a step the model will perform, or a cost it can route
around? A step is a defect.** Measured, not reasoned — procedural phrasing was the worst of four
arms, worse than shipping no guidance at all: one bullet's phrasing moved a fixture task from 16
tool calls to 24, because the procedure replaced a batched read with one `Read` per file. The
procedure did not add discipline; it removed a better plan.

Protocol constraints are exempt: scope boundaries, prohibitions, status vocabulary, the report
contract. Those constrain an output rather than a method, and they measure as the most robust
part of a contract. Don't goal-shape a prohibition.

## Flowcharts

When you add or change a flowchart in a skill, read
[references/flowcharts.md](references/flowcharts.md) first: when a flowchart
earns its place, the graphviz conventions, and how to render one.

## Code Examples

**One excellent example beats many mediocre ones**

Choose most relevant language:
- Testing techniques → TypeScript/JavaScript
- System debugging → Shell/Python
- Data processing → Python

**Good example:**
- Complete and runnable
- Well-commented explaining WHY
- From real scenario
- Shows pattern clearly
- Ready to adapt (not generic template)

**Don't:**
- Implement in 5+ languages
- Create fill-in-the-blank templates
- Write contrived examples

You're good at porting - one great example is enough.

## File Organization

### Self-Contained Skill
```
defense-in-depth/
  SKILL.md    # Everything inline
```
When: All content fits, no heavy reference needed

### Skill with Reusable Tool
```
condition-based-waiting/
  SKILL.md    # Overview + patterns
  example.ts  # Working helpers to adapt
```
When: Tool is reusable code, not just narrative

### Skill with Heavy Reference
```
pptx/
  SKILL.md       # Overview + workflows
  pptxgenjs.md   # 600 lines API reference
  ooxml.md       # 500 lines XML structure
  scripts/       # Executable tools
```
When: Reference material too large for inline

Invoke bundled scripts through their interpreter in the prose (`bash scripts/tool.sh`, `node scripts/tool.js`), never by bare path: some harness plugin packagers strip executable bits, and a bare `scripts/tool.sh` fails there with `Permission denied`.

## The Iron Law (Same as TDD)

```
NO SKILL WITHOUT A FAILING TEST FIRST
```

This applies to NEW skills AND EDITS to existing skills.

**For generative skills, the "failing test" is the baseline output** — what a fresh agent produces *without* the skill, exposing the quality gap to close (see "Which Engine"). You still start from a baseline; you just grade an artifact instead of checking rule-compliance.

Write skill before testing? Delete it. Start over.
Edit skill without testing? Same violation.

**No exceptions:**
- Not for "simple additions"
- Not for "just adding a section"
- Not for "documentation updates"
- Don't keep untested changes as "reference"
- Don't "adapt" while running tests
- Delete means delete

**REQUIRED BACKGROUND:** The test-driven-development skill explains why this matters. Same principles apply to documentation.

## Testing All Skill Types

Different skill types need different test approaches:

### Discipline-Enforcing Skills (rules/requirements)

**Examples:** TDD, verification-before-completion, designing-before-coding

**Test with:**
- Academic questions: Do they understand the rules?
- Pressure scenarios: Do they comply under stress?
- Multiple pressures combined: time + sunk cost + exhaustion
- Identify rationalizations and add explicit counters

**Success criteria:** Agent follows rule under maximum pressure

### Technique Skills (how-to guides)

**Examples:** condition-based-waiting, root-cause-tracing, defensive-programming

**Test with:**
- Application scenarios: Can they apply the technique correctly?
- Variation scenarios: Do they handle edge cases?
- Missing information tests: Do instructions have gaps?

**Success criteria:** Agent successfully applies technique to new scenario

### Pattern Skills (mental models)

**Examples:** reducing-complexity, information-hiding concepts

**Test with:**
- Recognition scenarios: Do they recognize when pattern applies?
- Application scenarios: Can they use the mental model?
- Counter-examples: Do they know when NOT to apply?

**Success criteria:** Agent correctly identifies when/how to apply pattern

### Reference Skills (documentation/APIs)

**Examples:** API documentation, command references, library guides

**Test with:**
- Retrieval scenarios: Can they find the right information?
- Application scenarios: Can they use what they found correctly?
- Gap testing: Are common use cases covered?

**Success criteria:** Agent finds and correctly applies reference information

## Common Rationalizations for Skipping Testing

| Excuse | Reality |
|--------|---------|
| "Skill is obviously clear" | Clear to you ≠ clear to other agents. Test it. |
| "It's just a reference" | References can have gaps, unclear sections. Test retrieval. |
| "Testing is overkill" | Untested skills have issues. Always. 15 min testing saves hours. |
| "I'll test if problems emerge" | Problems = agents can't use skill. Test BEFORE deploying. |
| "Too tedious to test" | Testing is less tedious than debugging bad skill in production. |
| "I'm confident it's good" | Overconfidence guarantees issues. Test anyway. |
| "Academic review is enough" | Reading ≠ using. Test application scenarios. |
| "No time to test" | Deploying untested skill wastes more time fixing it later. |

**All of these mean: Test before deploying. No exceptions.**

## Bulletproofing Against Rationalization

When the baseline failure is a discipline failure, read
[references/bulletproofing.md](references/bulletproofing.md) before you write
the guidance: closing loopholes, the spirit-vs-letter line, the
rationalization table, and the red-flags list.

## RED-GREEN-REFACTOR for Skills

Follow the TDD cycle:

### RED: Write Failing Test (Baseline)

Run pressure scenario with subagent WITHOUT the skill. Document exact behavior:
- What choices did they make?
- What rationalizations did they use (verbatim)?
- Which pressures triggered violations?

This is "watch the test fail" - you must see what agents naturally do before writing the skill.

### GREEN: Write Minimal Skill

Write skill that addresses those specific rationalizations. Don't add extra content for hypothetical cases.

Run same scenarios WITH skill. Agent should now comply.

### REFACTOR: Close Loopholes

Agent found new rationalization? Add explicit counter. Re-test until bulletproof.

**Testing methodology:** See [references/testing-skills-with-subagents.md](references/testing-skills-with-subagents.md) for the complete testing methodology:
- How to write pressure scenarios
- Pressure types (time, sunk cost, authority, exhaustion)
- Plugging holes systematically
- Meta-testing techniques

### Automated Eval Tooling

**Optional for discipline skills, PRIMARY for generative ones** — see "Which Engine" above. For a skill whose quality is gradable output (docx, charts, reports, beads trees), skill-creator's eval loop is the main way you iterate, not an afterthought.

The **skill-creator** skill provides automated eval infrastructure that complements the manual TDD workflow above. Use it after completing the RED/GREEN/REFACTOR cycle for:

- **Eval viewer** — HTML interface for structured human feedback on test outputs
- **Benchmark aggregation** — Quantitative pass rate and timing comparison (with-skill vs. baseline)
- **Description optimization** — Automated train/test loop to improve skill triggering accuracy
- **Packaging** — Bundle skill into distributable `.skill` file

The manual TDD workflow in this skill is self-contained and works without skill-creator. Use skill-creator when you need quantitative benchmarks, want to scale testing beyond manual subagent runs, or are preparing a skill for distribution.

**Installation:** If skill-creator is not available, install the Anthropic example-skills plugin:
```
/plugin install example-skills@anthropic-agent-skills
```

**REQUIRED:** Use skill-creator for the automated eval workflow.

## Anti-Patterns

### ❌ Narrative Example
"In session 2025-10-03, we found empty projectDir caused..."
**Why bad:** Too specific, not reusable

### ❌ Multi-Language Dilution
example-js.js, example-py.py, example-go.go
**Why bad:** Mediocre quality, maintenance burden

### ❌ Code in Flowcharts
```dot
step1 [label="import fs"];
step2 [label="read file"];
```
**Why bad:** Can't copy-paste, hard to read

### ❌ Generic Labels
helper1, helper2, step3, pattern4
**Why bad:** Labels should have semantic meaning

## STOP: Before Moving to Next Skill

**After writing ANY skill, you MUST STOP and complete the deployment process.**

**Do NOT:**
- Create multiple skills in batch without testing each
- Move to next skill before current one is verified
- Skip testing because "batching is more efficient"

**The deployment checklist below is MANDATORY for EACH skill.**

Deploying untested skills = deploying untested code. It's a violation of quality standards.

## Skill Creation Checklist (TDD Adapted)

Track each checklist item below in the project's tracker.

**RED Phase - Write Failing Test:**
- [ ] Create pressure scenarios (3+ combined pressures for discipline skills)
- [ ] Run scenarios WITHOUT skill - document baseline behavior verbatim
- [ ] Identify patterns in rationalizations/failures

**GREEN Phase - Write Minimal Skill:**
- [ ] `name` uses only lowercase letters, digits, and hyphens (no leading, trailing, or doubled hyphens), matches the directory name, and is at most 64 chars
- [ ] YAML frontmatter with name and description (see references/discovery.md for all fields)
- [ ] Description includes what the skill does AND when to use it (max 1024 chars)
- [ ] Choose invocation control: default (both), manual-only, or Claude-only
- [ ] Description written in third person
- [ ] Keywords throughout for search (errors, symptoms, tools)
- [ ] Clear overview with core principle
- [ ] Address specific baseline failures identified in RED
- [ ] Code inline OR link to separate file
- [ ] One excellent example (not multi-language)
- [ ] Run scenarios WITH skill - verify agents now comply

**REFACTOR Phase - Close Loopholes:**
- [ ] Identify NEW rationalizations from testing
- [ ] Add explicit counters (if discipline skill)
- [ ] Build rationalization table from all test iterations
- [ ] Create red flags list
- [ ] Re-test until bulletproof

**Quality Checks:**
- [ ] Every how-to-work line states a cost, not a step (protocol constraints exempt)
- [ ] Small flowchart only if decision non-obvious
- [ ] Quick reference table
- [ ] Common mistakes section
- [ ] No narrative storytelling
- [ ] Supporting files only for tools or heavy reference

**Deployment:**
- [ ] Commit skill to git and push to your fork (if configured)
- [ ] Consider contributing back via PR (if broadly useful)
- [ ] Run skill-creator benchmarks (optional — recommended for widely-shared skills)
- [ ] Optimize description with skill-creator (optional — recommended before distribution)

## Discovery Workflow

How future Claude finds your skill:

1. **Encounters problem** ("tests are flaky")
3. **Finds SKILL** (description matches)
4. **Scans overview** (is this relevant?)
5. **Reads patterns** (quick reference table)
6. **Loads example** (only when implementing)

**Optimize for this flow** - put searchable terms early and often.
