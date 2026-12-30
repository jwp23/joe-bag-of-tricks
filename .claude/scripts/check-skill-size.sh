#!/usr/bin/env bash
# Skill-size gate: fails when any of a plugin's SKILL.md files reaches 20,000 bytes.
#
# After a compaction, Claude Code re-attaches each invoked skill cut off at
# 20,000 characters (obra/superpowers#2481). Anything past the cut is gone from
# the session unless the agent re-reads the file, so text a skill needs at one
# step only belongs in its references/ directory.
#
# Measures bytes, which is stricter than characters for non-ASCII text.
#
# Usage:
#   .claude/scripts/check-skill-size.sh                               # joe-bag-of-tricks
#   .claude/scripts/check-skill-size.sh --plugin-dir <plugin root>
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PLUGIN_DIR="$REPO_ROOT/plugins/joe-bag-of-tricks"
LIMIT=20000

if [[ "${1:-}" == "--plugin-dir" && $# -eq 2 ]]; then
    PLUGIN_DIR="$2"
elif [[ $# -gt 0 ]]; then
    echo "usage: check-skill-size.sh [--plugin-dir <plugin root>]" >&2
    exit 2
fi

checked=0
failed=0
for skill in "$PLUGIN_DIR"/skills/*/SKILL.md; do
    [[ -f "$skill" ]] || continue
    size=$(wc -c <"$skill" | tr -d ' ')
    checked=$((checked + 1))
    if ((size >= LIMIT)); then
        echo "FAIL: ${skill#"$PLUGIN_DIR"/} is $size bytes (limit: under $LIMIT)" >&2
        failed=1
    fi
done

((checked > 0)) || { echo "FAIL: no SKILL.md found under $PLUGIN_DIR/skills" >&2; exit 1; }
if ((failed)); then
    echo "Move text the skill needs at only one step into its references/ directory." >&2
    exit 1
fi
echo "PASS: $checked SKILL.md files, all under $LIMIT bytes."
