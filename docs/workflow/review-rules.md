# Review rules

Paste this file into every independent review prompt (Codex review session or Claude subagent), then add the scope and a reading list.

## Fixed rules

- **Defect classes, not single sites.** When you find a defect, name its class (for example "date arithmetic can overflow near the maximum date", "handoff contradicts the spec on an error order", "code reads a payload shape the real adapter does not produce", "spec defines one term two ways"). In the same pass, search the whole review scope for every other site of that class. Report one item per class, listing every failing site (file:line or spec section), then "checked clean:" with the places you searched that are fine.
- **Severity is unchanged by this grouping.** Rate each class BLOCKER / MAJOR / MINOR by the project rules; do not lower a finding because it is a boundary case or because it was grouped.
- **Slice reviews.** When the prompt names a commit or commit range, read the code at that commit (`git diff <a>..<b>`, `git show <sha>:<path>`), not the working tree: another agent may be editing it.
- **Reuse and duplication.** For every new or changed function, helper or block longer than a few lines, search the repo for an existing one that does the same job (same name stem, same signature shape, same literal or format string). Report as one class "duplicates existing code" each site that copies instead of calling the shared one, with the path of the existing code; MINOR unless the copy can drift from a versioned or domain-critical rule (then MAJOR). Do not ask for a new abstraction for fewer than three similar sites.
- **Known items.** Do not re-raise items the prompt lists as known and accepted, or rulings recorded in the project's decision log.

## What the lead adds to the prompt

- the scope (commit range or files);
- a reading list with paths and line ranges for the plan/spec sections, decision records and project principles that apply.

**Reading.** Start from the reading list. Open anything else only when a finding needs it, and say why in the report. Do not read whole specs, plans or principle documents by default.

## Report format (findings only)

Do not restate the spec, plan or diff. Write:
1. `Verdict: PASS | REVISE | FAIL`
2. a findings table: id, severity, file:line or spec section, rule broken, concrete failure scenario, and the RED proof needed (fix tasks);
3. `Checked clean:` with one line per area searched;
4. last line, exactly: `Counts: N BLOCKER, N MAJOR, N MINOR`.

## Where reports are written

Reviewers are read-only and return the report; the lead saves it as `.workflow/handoffs/TASK-ID-review-rN.md` until the slice's fix rounds end (a file added to the tree would break the `--follow-up` tree check), then copies it next to the plan when the slice is accepted.
