# Assembly, Generation, and Delivery (Steps 9–11)

### Step 9 — Assembly & Review

Read `references/output-format.md` and `references/gold-standard-example.md` before drafting. Assemble the complete CLAUDE.md, modeled structurally on the gold-standard example. Use this section order, omitting any section the project doesn't need:

```
# Project Name
[1–2 line description] — @import top-level agent/tooling files (e.g., @AGENTS.md) if present
## Tech Stack            [concise list + versions; link deep detail]
## What This Project Does
## What This Project Does NOT Do
## <project-specific tooling/gotchas>   [commands + quirks Claude can't guess]
## Code Style            [deltas only, from Step 4]
## Testing               [test command + red/green TDD, from Step 5]
## Git Workflow          [from Step 6]
## Dependencies          [lockfile/pinning, from Step 6]
## Pre-commit & CI       [commands, from Step 7]
## Reference Documents   [exact opening line + triggers, from Step 8]
## Project Structure     [point to docs/architecture.md; don't inline the map]
```

**In plugin-repo mode**, the CLAUDE.md targets plugin authoring. Keep the same spine, and add a concise **Plugin Authoring** section carrying only what Claude gets wrong: component dirs at the plugin root (never inside `.claude-plugin/`), `claude --plugin-dir ./<name>` to test locally, `claude plugin validate` before distribution, and a link to `https://code.claude.com/docs/en/plugins` for the manifest schema and namespacing rather than restating them. The "What This Project Does NOT Do" section should state which component types the plugin ships.

**Combined line-count check:** sum CLAUDE.md + every `.claude/rules/*.md` file that has no `paths:` frontmatter (unscoped rules load every session, same as CLAUDE.md). Treat ~200 lines as a trigger to re-verify, not a hard ceiling: if the total exceeds it, re-run the earn-its-place test on every line, not just the obvious offenders. Going over is fine as long as every remaining line earns its place — only trim, move into progressive-disclosure files, or scope with `paths:` frontmatter the lines that don't. Rules with `paths:` frontmatter still deserve the same discipline, but don't count against the always-loaded budget.

Make these cut/move/scope decisions yourself — assume the user doesn't know what to cut or where the line-budget tradeoffs should land, and is relying on you as the domain expert. Don't hand the review back with an open "what should I remove?" question.

Present the assembled CLAUDE.md along with what you cut, moved, or scoped and why, and ask the user to confirm or push back — not to author the trim list themselves. Wait for the user.

### Step 10 — Generate the `.claude/` Structure

After CLAUDE.md is approved, generate the supporting files, presenting each one at a time with a one-line statement of its purpose. **Do not generate a `.claude/commands/` directory** — that pattern has merged into Skills; use skills instead.

1. **`.claude/settings.json`** — permission allowlists for the safe commands identified, plus hook configuration from Step 7.
2. **`.claude/rules/*.md`** — the team-wide rules, authored to the same best practices as CLAUDE.md (imperative, concise, command-over-prose, `IMPORTANT`/`YOU MUST` only where it counts). Adapt the gold-standard rule files (`references/gold-standard-example.md`) to this project. For any rule that only applies to a subset of files (e.g., frontend-only, API-only, infra-only conventions), add `paths:` frontmatter — a YAML list of glob patterns — so it loads only when Claude touches a matching file; leave `paths:` off rules that must apply project-wide. **Skill-tool invocations appear only for skills confirmed to exist in Step 3; otherwise the rule carries plain imperative instructions or the user's chosen alternative.**
3. **`.claude/skills/<name>/SKILL.md`** — only if the project authors skills. If a skill-creator (or similarly-named) skill is loaded in this environment, use it to author the file rather than writing it freehand. Include YAML frontmatter (`name`, `description`; `disable-model-invocation: true` for side-effecting workflows). Keep `SKILL.md` lean; push examples and edge cases into supporting files it loads on demand.
4. **`.claude/agents/<name>.md`** — only if the project uses subagents. Include frontmatter (`name`, `description`, scoped `tools`, optional `model`). Respect the plugin constraint from Step 3.

**In plugin-repo mode**, additionally scaffold the plugin's own structure, presenting each file one at a time:

- **`.claude-plugin/plugin.json`** — the manifest, emitted as a complete file: `name` (the skill namespace), `description`, and `version` (note that omitting `version` makes the git commit SHA the version). Add `author` if the user supplies one. This file is the only thing inside `.claude-plugin/`.
- **Component directories at the plugin root** — `skills/<name>/SKILL.md`, `agents/<name>.md`, `hooks/hooks.json`, `.mcp.json` — generated only for the component types the plugin actually ships, each at the root, never under `.claude-plugin/`.

If the project is packaging a plugin, note which components belong together as one installable unit and which subagents must stay in `.claude/agents/`.

### Step 11 — Final Delivery

Present the complete file set as a summary list (CLAUDE.md, `.claude/settings.json`, `.claude/rules/*.md`, any skills/agents, hook config; in plugin-repo mode also `.claude-plugin/plugin.json` and root-level component dirs). Then tell the user:

"These files go in your project root. Run `claude` in the project directory, then `/context` to confirm CLAUDE.md and your rules loaded, and `/init` to let Claude Code detect anything additional from your codebase. As the project grows, `/doctor` (Claude Code v2.1.206+) applies these same context-engineering best practices automatically and will suggest further trims." In plugin-repo mode, add: "Test the plugin with `claude --plugin-dir ./<plugin-name>`, and run `claude plugin validate` before distributing."
