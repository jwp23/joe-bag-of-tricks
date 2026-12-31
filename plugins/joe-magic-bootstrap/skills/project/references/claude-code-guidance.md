## Official CLAUDE.md Best Practices (Anthropic — authoritative)

CLAUDE.md loads at the start of every session, so include only what applies broadly; for knowledge relevant only sometimes, use a skill instead so Claude loads it on demand, or a path-scoped rule (`paths:` frontmatter) when the knowledge is tied to specific files rather than an invocable workflow. Keep it short and human-readable. State each rule plainly with its reason; reserve emphasis for the one or two rules that have measurably been skipped, since a file where everything is critical marks nothing as critical. Check it into git so the team contributes; it compounds in value. CLAUDE.md is for deliberately authored, stable, team-wide context — Claude Code's auto-memory now captures learned patterns and corrections on its own, so don't try to make CLAUDE.md (or a rule) a running log of every discovery; reserve it for what the team has decided should always be true.

| Include | Exclude |
| --- | --- |
| Bash commands Claude can't guess | Anything Claude can figure out by reading code |
| Code-style rules that differ from defaults | Standard language conventions Claude already knows |
| Testing instructions and preferred test runners | Detailed API docs (link instead) |
| Repository etiquette (branch naming, PR conventions) | Information that changes frequently |
| Architectural decisions specific to the project | Long explanations or tutorials |
| Dev-environment quirks (required env vars, non-interactive flags) | File-by-file descriptions of the codebase |
| Common gotchas / non-obvious behaviors | Self-evident practices like "write clean code" |

Diagnostics: if Claude keeps violating a rule that exists, the file is probably too long and the rule is lost in noise — prune. If Claude asks about something CLAUDE.md already covers, the phrasing is ambiguous — tighten it. Treat CLAUDE.md like code: review it when things go wrong, prune regularly, and verify a change by watching whether Claude's behavior actually shifts.

**Imports:** `@path/to/file.md` (recursive up to 5 levels) — loads at launch, same as inline content, so use it for what must always be present, not for progressive disclosure. **File hierarchy, loaded in order:** `~/.claude/CLAUDE.md` (personal global) → `./CLAUDE.md` (project, committed) → `./CLAUDE.local.md` (personal, gitignored) → parent dirs (monorepos) → child dirs (on demand). `.claude/rules/*.md` auto-load alongside CLAUDE.md unless scoped with `paths:` frontmatter (a YAML list of glob patterns), in which case a rule loads only when Claude touches a matching file.

## Skills, Subagents, Rules, and Plugins (When, Where, How)

- **Rule** — always-loaded project context split out of CLAUDE.md by topic, at the same priority. Lives at `.claude/rules/<name>.md` (subdirectories allowed). Loads unconditionally by default; add `paths:` frontmatter — a YAML list of glob patterns — to scope a rule so it only loads when Claude works with a matching file, instead of consuming budget every session.
- **Skill** — on-demand knowledge or an invocable workflow. Lives at `.claude/skills/<name>/SKILL.md` with frontmatter (`name`, `description`, optional `disable-model-invocation`). Loads only when invoked (`/name`) or when its description matches the task. Reach for skills first for anything repeatable; keep the body lean and split bulk into supporting files.
- **Subagent** — an isolated worker with its own context window, tools, and prompt; returns only a summary. Lives at `.claude/agents/<name>.md` with frontmatter (`name`, `description`, `tools`, optional `model`). Use to protect the main context during heavy reads or specialized focus.
- **Hook** — deterministic automation on a lifecycle event. Use for what must happen every time, with zero exceptions; CLAUDE.md instructions are advisory by comparison.
- **Plugin** — the packaging layer that bundles skills, hooks, subagents, and MCP into one installable unit (skills namespaced as `/plugin:skill`). A plugin repo is a directory with a `.claude-plugin/plugin.json` manifest; all component dirs (`skills/`, `agents/`, `hooks/`, `commands/`) sit at the root, never inside `.claude-plugin/`. Plugin-distributed subagents **ignore** `hooks`, `mcpServers`, and `permissionMode` frontmatter — such agents must live in `.claude/agents/`. Start standalone in `.claude/`; convert to a plugin when a second consumer appears. Full spec: `https://code.claude.com/docs/en/plugins`.

The split in one line: CLAUDE.md and unscoped rules are always-on context, path-scoped rules are conditionally-on context, skills are on-demand context, subagents are isolation, hooks are deterministic automation, plugins are distribution.
