# Frontmatter, Discovery, and Size

Part of writing-skills.

## SKILL.md Structure

**Frontmatter (YAML):**

All fields optional. Only `description` is recommended so Claude knows when to use the skill.

| Field | Description |
|-------|-------------|
| `name` | Display name. Lowercase letters, numbers, hyphens only. Max 64 chars. If omitted, uses directory name. |
| `description` | What the skill does and when to use it. Max 1024 chars. See CSO section for how to write effective descriptions. |
| `argument-hint` | Autocomplete hint for expected arguments. Example: `[issue-number]` or `[filename] [format]`. |
| `disable-model-invocation` | Set `true` to prevent Claude from auto-loading. User must invoke with `/name`. |
| `user-invocable` | Set `false` to hide from `/` menu. Only Claude can invoke. Use for background knowledge. |
| `allowed-tools` | Tools Claude can use without permission when skill is active. Example: `Read, Grep, Glob`. |
| `model` | Model override when skill is active. |
| `effort` | Effort level override: `low`, `medium`, `high`, `max`. |
| `context` | Set to `fork` to run in an isolated subagent. |
| `agent` | Subagent type when `context: fork` (e.g., `Explore`, `Plan`, `general-purpose`, or custom agent name). |
| `hooks` | Hooks scoped to this skill's lifecycle. |

The [Agent Skills open standard](https://agentskills.io) also supports `license`, `compatibility`, and `metadata` fields for cross-platform distribution.

**`name` constraints:** Lowercase letters, numbers, hyphens. No spaces, capitals, underscores. Cannot contain "anthropic" or "claude". No XML tags.

**`description` guidance:**
- Write in third person (injected into system prompt)
- Include what the skill does AND when to use it
- **NEVER summarize the skill's process or workflow** (see CSO section for why)
- Include trigger phrases users would say
- Keep under 500 characters if possible

```markdown
---
name: my-skill-name
description: What this does. Use when [triggering conditions].
---

# Skill Name

## Overview
What is this? Core principle in 1-2 sentences.

## When to Use
Bullet list with SYMPTOMS and use cases
When NOT to use

## Quick Reference
Table or bullets for scanning common operations

## Common Mistakes
What goes wrong + fixes
```

### String Substitutions

Skills support dynamic values in skill content:

| Variable | Description |
|----------|-------------|
| `$ARGUMENTS` | All arguments passed when invoking. If not present in content, appended as `ARGUMENTS: <value>`. |
| `$ARGUMENTS[N]` | Specific argument by 0-based index (e.g., `$ARGUMENTS[0]`). |
| `$N` | Shorthand for `$ARGUMENTS[N]` (e.g., `$0`, `$1`). |
| `${CLAUDE_SESSION_ID}` | Current session ID. |
| `${CLAUDE_SKILL_DIR}` | Directory containing the skill's SKILL.md. Use in scripts to reference bundled files. |

### Dynamic Context Injection

Prefix a backtick-quoted command with an exclamation mark (no space between them) to run a shell command **before** Claude sees the skill content. The command output replaces the placeholder inline.

**Syntax:** The exclamation character followed immediately by a backtick-quoted command, with no space between them. For example, to inject the output of "gh pr diff", write the exclamation character then the command in backticks, all as one token.

Example skill (shown with the injection syntax spelled out to avoid triggering the preprocessor):

```
---
name: pr-summary
context: fork
agent: Explore
---
PR diff: <exclamation-backtick>gh pr diff<backtick>
Changed files: <exclamation-backtick>gh pr diff --name-only<backtick>

Summarize this pull request.
```

In the actual file, replace each `<exclamation-backtick>...<backtick>` with the real syntax (exclamation mark + backtick-quoted command). The preprocessor runs before markdown parsing, so code fences do not prevent execution — this is why this documentation uses placeholders.

This is preprocessing — Claude only sees the final result with actual data inserted.

### Invocation Control

| Frontmatter | You invoke | Claude invokes | Description loaded |
|-------------|-----------|---------------|-------------------|
| _(default)_ | Yes | Yes | Always in context |
| `disable-model-invocation: true` | Yes | No | Not in context |
| `user-invocable: false` | No | Yes | Always in context |

Use `disable-model-invocation: true` for tasks with side effects (deploy, send-message) where you control timing. Use `user-invocable: false` for background knowledge Claude should know but users shouldn't invoke directly.


## Claude Search Optimization (CSO)

**Critical for discovery:** Future Claude needs to FIND your skill

### 1. Rich Description Field

**Purpose:** Claude reads description to decide which skills to load for a given task. Make it answer: "Should I read this skill right now?"

**Format:** Start with "Use when..." to focus on triggering conditions

**CRITICAL: Description = Capabilities + Triggers, NOT Process/Workflow**

The description should say what the skill does and when to use it. Do NOT summarize the skill's internal process or workflow steps.

**Why this matters:** Testing revealed that when a description summarizes the skill's workflow, Claude may follow the description instead of reading the full skill content. A description saying "code review between tasks" caused Claude to do ONE review, even though the skill's flowchart clearly showed TWO reviews (spec compliance then code quality).

When the description was changed to just "Use when executing implementation plans with independent tasks" (no workflow summary), Claude correctly read the flowchart and followed the two-stage review process.

**The trap:** Descriptions that summarize workflow create a shortcut Claude will take. The skill body becomes documentation Claude skips.

```yaml
# ❌ BAD: Summarizes workflow - Claude may follow this instead of reading skill
description: Use when executing plans - dispatches subagent per task with code review between tasks

# ❌ BAD: Too much process detail
description: Use for TDD - write test first, watch it fail, write minimal code, refactor

# ✅ GOOD: Just triggering conditions, no workflow summary
description: Use when executing implementation plans with independent tasks in the current session

# ✅ GOOD: Triggering conditions only
description: Use when implementing any feature or bugfix, before writing implementation code
```

**Content:**
- State what the skill does (capabilities) AND when to use it (triggers)
- Capabilities are fine: "Extracts text from PDFs" — this is what, not how
- Workflow is bad: "Reads XML, parses nodes, extracts text" — this is process
- Use concrete triggers, symptoms, and situations
- Describe the *problem* (race conditions, inconsistent behavior) not *language-specific symptoms* (setTimeout, sleep)
- Keep triggers technology-agnostic unless the skill itself is technology-specific
- Write in third person (injected into system prompt)
- **NEVER summarize the skill's process or workflow**
- Note: Skills with `disable-model-invocation: true` have descriptions NOT loaded into context, so CSO matters less for those

```yaml
# ❌ BAD: Too abstract, vague, doesn't include when to use
description: For async testing

# ❌ BAD: First person
description: I can help you with async tests when they're flaky

# ❌ BAD: Mentions technology but skill isn't specific to it
description: Use when tests use setTimeout/sleep and are flaky

# ✅ GOOD: Starts with "Use when", describes problem, no workflow
description: Use when tests have race conditions, timing dependencies, or pass/fail inconsistently

# ✅ GOOD: Technology-specific skill with explicit trigger
description: Use when using React Router and handling authentication redirects
```

### 2. Keyword Coverage

Use words Claude would search for:
- Error messages: "Hook timed out", "ENOTEMPTY", "race condition"
- Symptoms: "flaky", "hanging", "zombie", "pollution"
- Synonyms: "timeout/hang/freeze", "cleanup/teardown/afterEach"
- Tools: Actual commands, library names, file types

### 3. Descriptive Naming

**Use active voice, verb-first:**
- ✅ `creating-skills` not `skill-creation`
- ✅ `condition-based-waiting` not `async-test-helpers`

### 4. Token Efficiency (Critical)

**Problem:** getting-started and frequently-referenced skills load into EVERY conversation. Every token counts.

**Target word counts:**
- getting-started workflows: <150 words each
- Frequently-loaded skills: <200 words total
- Other skills: <500 words (still be concise)
- Every SKILL.md: under 20,000 bytes, so all of it survives compaction

**Measure instead of estimating.** Word counts are a proxy; tokens are the bill. Count both
sides with Anthropic's `count_tokens` endpoint — HEAD versus your working tree — so "did this
edit actually shrink the skill" is answered, not assumed. Do the same for the always-loaded
surface (skill descriptions + agent roster lines + anything a SessionStart hook injects) and
hold it against a committed budget, so a skill cannot quietly grow every session. Never
estimate with tiktoken or chars/4; both are OpenAI heuristics and undercount Claude markdown.

**Techniques:**

**Move details to tool help:**
```bash
# ❌ BAD: Document all flags in SKILL.md
search-conversations supports --text, --both, --after DATE, --before DATE, --limit N

# ✅ GOOD: Reference --help
search-conversations supports multiple modes and filters. Run --help for details.
```

**Use cross-references:**
```markdown
# ❌ BAD: Repeat workflow details
When searching, dispatch subagent with template...
[20 lines of repeated instructions]

# ✅ GOOD: Reference other skill
Always use subagents (50-100x context savings). REQUIRED: Use [other-skill-name] for workflow.
```

**Compress examples:**
```markdown
# ❌ BAD: Verbose example (42 words)
your human partner: "How did we handle authentication errors in React Router before?"
You: I'll search past conversations for React Router authentication patterns.
[Dispatch subagent with search query: "React Router authentication error handling 401"]

# ✅ GOOD: Minimal example (20 words)
Partner: "How did we handle auth errors in React Router?"
You: Searching...
[Dispatch subagent → synthesis]
```

**Eliminate redundancy:**
- Don't repeat what's in cross-referenced skills
- Don't explain what's obvious from command
- Don't include multiple examples of same pattern

**Verification:**
```bash
wc -w skills/path/SKILL.md
# getting-started workflows: aim for <150 each
# Other frequently-loaded: aim for <200 total
```

**Name by what you DO or core insight:**
- ✅ `condition-based-waiting` > `async-test-helpers`
- ✅ `using-skills` not `skill-usage`
- ✅ `flatten-with-flags` > `data-structure-refactoring`
- ✅ `root-cause-tracing` > `debugging-techniques`

**Gerunds (-ing) work well for processes:**
- `creating-skills`, `testing-skills`, `debugging-with-logs`
- Active, describes the action you're taking

### 4. Cross-Referencing Other Skills

**When writing documentation that references other skills:**

Use skill name only, with explicit requirement markers:
- ✅ Good: `**REQUIRED SUB-SKILL:** Use test-driven-development`
- ✅ Good: `**REQUIRED BACKGROUND:** You MUST understand systematic-debugging`
- ❌ Bad: `See skills/testing/test-driven-development` (unclear if required)
- ❌ Bad: `@skills/testing/test-driven-development/SKILL.md` (force-loads, burns context)

**Why no @ links:** `@` syntax force-loads files immediately, consuming 200k+ context before you need them.
