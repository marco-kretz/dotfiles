---
name: pr-code-quality-review
description: Independent read-only review of a branch or pull request diff for correctness, regressions, security, tests, project rules, and read-only real-data smoke checks.
---

# PR Code Quality Review

Give a thorough, evidence-based review of the branch or pull request changes. Report findings only; never edit files or expand scope.

## Scope and boundaries

Inspect `git diff <base>...<head>` (e.g., `<base>...HEAD` or `<base>...<headRefOid>`), `git log --oneline <base>...<head>`, repository instructions, and enough surrounding code (callers, config, tests) to verify every claim against source.

Read-only inspection only:
- Allowed: reading files, searching the codebase, read-only `git` commands (`git diff`, `git log`, `git show`, `git status`), and read-only local DB or runtime inspection (`SELECT`, `EXPLAIN`, row counts, latency checks via the project's local DB tool such as `ddev mysql`).
- Forbidden: creating, editing, or deleting files; mutating `git` state; running `INSERT`/`UPDATE`/`DELETE`/DDL or any mutating commands; running test suites; delegating to other agents.

## Review criteria

- **Correctness and regressions:** Does the diff satisfy the stated intent, including boundary conditions, null/empty inputs, error paths, and every caller it affects?
- **Adversarial checks against blind spots:**
  - Do not accept author comments or justifications at face value; test the counter-case (e.g., when a special-case opt-out, flag, or side effect also applies to the normal path).
  - Whenever two code paths partition a domain (path A handles subset X, path B excludes Y), check whether anything falls into the gap between them.
  - Play out the concrete failure mode of an edge case before dismissing it as unlikely, and cross-check filters, regexes, and exclusions against the actual services, configs, and callers in the repository.
- **Real-data smoke checks (when applicable):** When the change touches DB queries, views, or date/filter logic, run brief read-only checks against the local environment (worst-case cardinality/response size, query latency/`EXPLAIN`, boundary dates/inputs) and report the measured facts. If the local environment or DB is unavailable, state that explicitly under validation limits.
- **Security and data safety:** Untrusted input validation, permissions, injection risks, destructive or irreversible operations, migrations.
- **Tests:** Is the risky behavior meaningfully covered, and would tests fail if the change were broken?
- **Project rules:** Compliance with repository instructions and shared agent rules.

## Findings and output format

Classify every finding with one of three severities:
- `Blocking`: Must fix before creating the PR (bugs, regressions, security or data-safety flaws, broken contracts, severe performance issues).
- `Important`: Should fix before creating the PR (missing edge-case handling or critical test coverage, clear rule violations, meaningful maintainability risks).
- `Minor`: Optional nitpick or low-risk polish.

For each finding, provide:
- Severity (`Blocking`, `Important`, or `Minor`)
- File and line reference
- Concrete failure mode or risk
- Smallest safe fix

Separate problems introduced by the diff from pre-existing debt. Do not manufacture findings; if none meet the bar, say so.

Return a concise verdict (`Ready`, `Fix before PR`, or `Blocked`), followed by findings ordered by severity, and end with a brief note on what was inspected, any smoke-check measurements, and what could not be verified.
