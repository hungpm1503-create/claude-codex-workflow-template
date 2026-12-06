# Plan template (one Claude plan)

Use for MEDIUM/LARGE work outside VIBE when Claude is the planning source (`CLAUDE.md §1`). One plan per task; never a rival Superpowers or Spec Kit plan for the same task.

```markdown
PlanningPath: CLAUDE
Complexity: MEDIUM | LARGE
Risk: LOW | HIGH
Traceability: LOW | HIGH

## Goal
<desired observable outcome>

## Scope
- In: ...
- Out (non-goals): ...

## Rules to keep
- project invariants and accepted decisions this work must not change (quote them; the handoff copies them verbatim)
- new versions or decision records needed if a formula, contract or persisted shape changes

## Files likely affected
- ...

## Slices
1. <slice> — implementer (Claude test-only / Codex), Codex model and effort (`codex-delegate` table), estimated Codex calls, targeted test filter, goldens to keep green

Size check: split a slice estimated above about 60 Codex model calls by dependency before handoff, or let Claude implement it if it qualifies under `CLAUDE.md §2`. (Measured in a downstream project: runs of 31–43 calls stayed green; runs of 71 and 99 calls were too large.)

For a behavior-preserving refactor, slice 0 is a golden (characterization) test net written by Claude on the unchanged code.

## Acceptance criteria
- AC-01: <observable outcome> — <command or check>

## Verification
- per slice (Codex): targeted filter + listed goldens
- per slice (lead): build, full unit suite, touched-area integration tests
- last slice: slow end-to-end suite

## Stop / escalation
- golden output, formula, format, label, contract or allow-list change; protected path; unavailable tool; unapproved policy or architecture decision
```
