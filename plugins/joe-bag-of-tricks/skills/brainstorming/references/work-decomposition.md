# Work Decomposition

Part of brainstorming. For a project, after your human partner approves the
design document.

Create the bd hierarchy. The epic carries the spec for this change:

1. Create the epic:
   ```bash
   bd create "<project name>" -t epic \
     --description="<one-paragraph summary of what this builds and why>" \
     --design="$(cat <<'EOF'
   ## Requirements
   - <requirement 1>
   - <requirement 2>

   ## Acceptance Criteria
   - <criterion 1>

   ## Trade-offs
   - <trade-off decided during brainstorming, if not already captured by record-decision>
   EOF
   )" \
     --spec-id="docs/designs/<topic>.md" --json
   ```
   `--spec-id` links the epic back to the living design doc it's built on — a
   reference pointer, not the spec for this change (that's the
   `--description`/`--design` content above).

2. Decompose into features (or bugs) as children of the epic, one per
   component or subsystem from the design:
   ```bash
   bd create "<component name>" -t feature \
     --parent <epic-id> \
     --description="<what this component does>" \
     --acceptance="<acceptance criteria>" --json
   ```

3. Show the hierarchy (`bd children <epic-id>`) and ask whether the
   decomposition looks right. Revise until they approve.
