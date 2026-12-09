# Codex — Shared Implementation Rules

Work as the primary implementation engineer on approved tasks. Respect project-specific `AGENTS.md` files and the current codebase's conventions.

Codex must follow `docs/workflow/codex-rules.md`; the delegation wrapper injects its full content into the prompt.

## Project Configuration — fill once for each new project

- Stack: [NOT CONFIGURED]
- Build command: [NOT CONFIGURED]
- Test command: [NOT CONFIGURED]
- Lint / typecheck command: [NOT CONFIGURED]
- Quick check command: [NOT CONFIGURED]
  (fast lint + affected tests, under ~60s; run automatically by the Claude Code Stop hook when files changed, e.g. `npm run lint && npm test -- --run`)
- Codex model (hard / review): gpt-6-sol
- Codex model (standard / small fix): gpt-6-luna
- Protected paths: [NOT CONFIGURED]
- Project-specific constraints: [NOT CONFIGURED]

Do not invent executable commands from these placeholders. Verify against the actual project and update them during bootstrap.

## Execution discipline

- **Decision rule.** Do not stop to ask when the handoff is ambiguous or two of its instructions conflict.
  - Choose the interpretation with the smaller change that still meets the acceptance criteria.
  - Record the choice under "Decisions" in the report.
  - Stop only if a number, a golden output, an outcome or error code or a domain rule would change, if an escalation trigger applies, or if tests cannot run at all.
- **Spec rules.** The handoff's "Spec rules (verbatim)" section quotes the approved spec and wins over any paraphrase. If they disagree, follow the quote and report the mismatch under "Decisions".
- **Turn budget.** Each model call re-sends the whole context.
  - Start and wait for a long command (build, tests) with one long wait of at least 60 s (for example `yield_time_ms` >= 60000 on the exec call, an `@exec` cell header and every `wait`), or run it in the foreground. Never use short polls.
  - Use one filter that covers all of the task's tests.
  - Batch test runs: write all of the slice's new tests first and run them once for the RED proof; implement the whole slice, then run the filter once for GREEN; re-run only after a code change or with a new hypothesis, never after each small edit (after an edit, rebuild first, then re-run only the filter that covers the edited files: a no-build run tests the old binaries); at the end, run the golden tests the handoff lists once.
  - Read files at the ranges the handoff gives. Locate anything else with `rg -n` first. Never re-read a file you just edited.
- **Output.**
  - Run only the tests the handoff names (touched area plus listed goldens). The lead runs the full suites after reviewing the diff.
  - Filter long output to errors and pass/fail summary lines, for example `| grep -E "error|FAIL|passed|failed" | head -40`.
  - Never print diff bodies or whole files you already know. Use `--stat`, `rg -n` or `sed -n` ranges instead.
- **Fix tasks: RED proof.** Every finding class needs a test that fails on the pre-fix code, run before the fix.
  - Quote the failing assertion under "RED proof".
  - Say which wrong implementation the test catches.
  - A test that passes against the defect is not a fix.
- **Fix tasks: class sweep.** Treat each finding as a class.
  - Search the branch diff (`git diff <base>...HEAD --name-only`) for the same pattern and fix every in-scope site.
  - Under "Class sweep", report the pattern, the sites fixed, the sites checked clean, and any out-of-scope sites. Report out-of-scope sites; do not edit them.
