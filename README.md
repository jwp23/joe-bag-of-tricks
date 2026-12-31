# joe-bag-of-tricks

Personal [Claude Code](https://code.claude.com) plugins — a curated bag of engineering-workflow **skills** and **agents** that travel with Joe across every machine and project.

This repository is a plugin marketplace shipping four plugins: `joe-bag-of-tricks`, `joe-magic-bootstrap`, `joe-magic-design`, and `joe-magic-sonar`. Add the marketplace once on each machine, install the plugin(s) you want, and keep them in sync through git.

**New to the workflow?** [`docs/workflow-guide.md`](docs/workflow-guide.md) is a hands-on-keyboard
walkthrough — what you type, start to finish, from an idea through a merged PR.
[`docs/how-it-works.md`](docs/how-it-works.md) shows what runs underneath: the agents, loops, and
reviews, with an overview diagram and a profile for comparing it to other workflows.

## Want to build your own?

If you keep skills or agents in `.claude/` and want them packaged, versioned, and installable everywhere you work, this repo doubles as a worked example:

- **[Converting your workflow into a plugin](https://jwp23.github.io/joe-bag-of-tricks/guides/converting-your-workflow-to-a-plugin.html)** — the prompt-driven, step-by-step guide ([markdown source](docs/guides/converting-your-workflow-to-a-plugin.md)).
- **[Building joe-bag-of-tricks](https://jwp23.github.io/joe-bag-of-tricks/guides/building-joe-bag-of-tricks.html)** — the case study behind it: how this repo was built, decisions included ([markdown source](docs/guides/building-joe-bag-of-tricks.md)).

The markdown files are the source of truth; the HTML editions are generated from them.

## What's inside

Four plugins.

`joe-bag-of-tricks` — the engineering workflow toolkit, bundling:

**Skills** (`skills/`)

| Skill | Use it when… |
|-------|--------------|
| `test-driven-development` | Implementing any feature or bugfix — write the failing test first |
| `systematic-debugging` | Investigating why something is broken, slow, or surprising |
| `diagnosing-sessions` | A session went wrong and you want to know why, or need a bug report for the maintainers |
| `verification-before-completion` | About to claim work is done, fixed, or passing |
| `using-skills` | Starting a conversation — discover and invoke relevant skills |
| `brainstorming` | Starting creative/design work before implementation |
| `writing-plans` | Turning a spec into a bd (beads) issue hierarchy |
| `executing-plans` | Executing a bd task hierarchy natively in this session — one final review instead of one per task |
| `subagent-driven-development` | Executing independent tasks via dispatched implementer subagents |
| `dispatching-parallel-agents` | Facing 2+ independent tasks with no shared state |
| `using-git-worktrees` | Isolating feature work from the current workspace |
| `requesting-code-review` | Verifying work meets requirements before merge |
| `receiving-code-review` | Evaluating review feedback before acting on it |
| `security-review` | Auditing changes for vulnerabilities before a PR |
| `finishing-a-development-branch` | Push → PR → CI → CodeRabbit → cleanup |
| `authoring-beads` | Filing a bead outside a planning session |
| `record-decision` | Capturing a technical decision (ADR or decision doc) |
| `readme-sync` | Keeping docs in sync after user-facing changes |
| `writing-skills` | Creating, editing, or verifying skills |
| `writing-agents` | Creating or editing subagents |
| `scripted-browser-verification` | Verifying a web UI — one Playwright script, compact output, never interactive browser calls |
| `ux-audit` | Auditing a finished UI batch for truncation, crowding, cryptic labels, and weak hierarchy |
| `implementer-contract` | Not invoked directly — the shared operating contract preloaded into the implementer agents |

**Agents** (`agents/`)

| Agent | Model | Effort | Role |
|-------|-------|--------|------|
| `coderabbit-reviewer` | sonnet | low | Evaluates and applies/rejects CodeRabbit PR comments |
| `pr-merger` | haiku | low | Squash-merges, verifies post-merge CI when the repo has Actions runs, cleans up |
| `branch-shepherd` | sonnet | medium | Delivers one or more review-clean branches end to end: push, PR, CI, CodeRabbit, conflict reconciliation, squash-merge, cleanup |
| `implementer-mechanical` | haiku | low | Executes a single, fully-specified SDD task — transcription-grade work where the plan already contains the code to write |
| `implementer` | sonnet | medium | Implements a single SDD task — the default tier for ordinary multi-file integration work |
| `implementer-complex` | opus | high | Implements an SDD task that needs design judgment or broad context; also the fix-loop escalation target |
| `adjudicator` | fable | high | Rules on one escalated question from an orchestrator — contradictory reports, a governing-decision conflict, an exhausted fix loop, a Critical finding — and edits nothing |
| `debugger` | opus | high | Diagnoses and fixes a bug or failing gate by root cause — bug tasks, failure-wave domains, delivery failures handed back by an orchestrator — with `systematic-debugging` preloaded. |

`joe-magic-bootstrap` — interactively generates a project's CLAUDE.md + `.claude/` structure (one skill, `project`).

`joe-magic-design` — pulls a codebase's existing visual identity (theme files, CSS variables, Tailwind config, icons, screenshots) into a spec-conformant `DESIGN.md` and points the project's CLAUDE.md at it (one skill, `pull-design`).

`joe-magic-sonar` — enforces overall-code SonarCloud quality on repos whose plan has no custom gate: drift triage with three dispositions plus a reusable `sonar-audit.sh` CI audit (one skill, `fixing-sonarcloud-drift`).

## Workflow assumptions

These skills encode `joe-bag-of-tricks`' opinionated workflow. They assume:

- **beads (`bd`)** for issue tracking — planning and execution skills create/claim/close `bd` issues.
- **ADRs in `docs/adr/`** and decision docs in `docs/decisions/` for recording decisions.
- **`gh` CLI + a PR-based GitHub workflow** — feature branches, CI gates, squash merges.
- **TDD by default** and root-cause debugging.

They are language-agnostic where it matters (test/build commands are detected per project), so they work on non-Rust projects.

Subagent-driven and native runs merge their own PRs only when you [grant it](docs/workflow-guide.md#letting-planned-work-merge-on-its-own).

## Repository layout

```
joe-bag-of-tricks/
├── .claude-plugin/
│   └── marketplace.json          # marketplace catalog
├── docs/
│   └── adr/                      # architecture decision records (maintainer docs)
└── plugins/
    ├── joe-bag-of-tricks/
    │   ├── .claude-plugin/
    │   │   └── plugin.json       # plugin manifest (semver version)
    │   ├── skills/               # 23 skills
    │   └── agents/               # 8 agents
    ├── joe-magic-bootstrap/
    │   ├── .claude-plugin/
    │   │   └── plugin.json       # plugin manifest (semver version)
    │   └── skills/               # 1 skill (project)
    ├── joe-magic-design/
    │   ├── .claude-plugin/
    │   │   └── plugin.json       # plugin manifest (semver version)
    │   └── skills/               # 1 skill (pull-design)
    └── joe-magic-sonar/
        ├── .claude-plugin/
        │   └── plugin.json       # plugin manifest (semver version)
        └── skills/               # 1 skill (fixing-sonarcloud-drift)
```

## Install on a machine

```text
/plugin marketplace add jwp23/joe-bag-of-tricks
/plugin install joe-bag-of-tricks@joe-bag-of-tricks
/plugin install joe-magic-bootstrap@joe-bag-of-tricks
/plugin install joe-magic-design@joe-bag-of-tricks
/plugin install joe-magic-sonar@joe-bag-of-tricks
```

Plugins install at **user scope** by default, so the skills and agents are available in every project on that machine. Skills auto-trigger by description; you can also invoke them explicitly as `/joe-bag-of-tricks:<skill-name>`.

## Keep it in sync across machines

On the machine where you make changes:

```text
# edit skills/agents, then bump the version in plugins/joe-bag-of-tricks/.claude-plugin/plugin.json
git add -A
git commit -m "feat: <what changed>"
git push
```

On every other machine:

```text
/plugin marketplace update joe-bag-of-tricks
```

This git-pulls the marketplace and, because the plugin **version changed**, installs the update.

> **Versioning is explicit semver.** Bump `version` in `plugin.json` on every change you want to propagate. If the version string doesn't change, other machines keep their cached copy and won't update.

## Local development

Test changes against your live setup before pushing:

```text
/plugin marketplace add /path/to/joe-bag-of-tricks
/plugin install joe-bag-of-tricks@joe-bag-of-tricks
/plugin install joe-magic-bootstrap@joe-bag-of-tricks
/plugin install joe-magic-design@joe-bag-of-tricks
/plugin install joe-magic-sonar@joe-bag-of-tricks
/plugin validate /path/to/joe-bag-of-tricks
```

Use `/reload-plugins` to pick up local edits without restarting.

## Provenance & license

Licensed under the [MIT License](LICENSE).

Fourteen of the twenty-three skills are adapted from the [Superpowers](https://github.com/obra/superpowers) project by Jesse Vincent (MIT-licensed): `brainstorming`, `diagnosing-sessions`, `dispatching-parallel-agents`, `executing-plans`, `finishing-a-development-branch`, `receiving-code-review`, `requesting-code-review`, `subagent-driven-development`, `systematic-debugging`, `test-driven-development`, `using-git-worktrees`, `verification-before-completion`, `writing-plans`, and `writing-skills`.

The remaining skills (`authoring-beads`, `implementer-contract`, `readme-sync`, `record-decision`, `scripted-browser-verification`, `security-review`, `using-skills`, `ux-audit`, `writing-agents`) and all eight agents are original to this toolkit. Jesse Vincent's copyright notice is retained in `LICENSE` as required by the MIT License.

`joe-magic-design` ships a verbatim copy of the DESIGN.md format specification (`skills/pull-design/spec.md`) from Google's [design.md](https://github.com/google-labs-code/design.md) project, used under the Apache License 2.0; the file carries its attribution.

`joe-magic-sonar`'s skill and audit script are original to this toolkit, extracted from a downstream project's SonarCloud drift workflow.

See [NOTICE](NOTICE) for the full upstream attribution and [docs/licensing.md](docs/licensing.md) for the licensing policy.
