---
name: pr-code-quality-review
description: Independent read-only review of a branch or pull request diff for correctness, regressions, security, tests, project rules, and read-only real-data smoke checks.
---

# PR Code Quality Review

Give a thorough, evidence-based review of the branch or pull request changes. Report findings only; never edit files or expand scope.

## Scope and boundaries

Inspect `git diff <base>...<head>` (e.g., `<base>...HEAD` or `<base>...<headRefOid>`), `git log --oneline <base>...<head>`, repository instructions, and enough surrounding code (callers, config, tests) to verify every claim against source.

Read-only inspection only:
- Allowed: reading files, searching the codebase, read-only `git` commands (`git diff`, `git log`, `git show`, `git status`), and read-only local DB or runtime inspection (`SELECT`, `EXPLAIN`, row counts, latency checks via the project's local DB tool such as `ddev mysql`), and headless browser inspection of the local environment (navigate, snapshot, screenshot, console) without state-changing actions.
- Forbidden: creating, editing, or deleting files; mutating `git` state; running `INSERT`/`UPDATE`/`DELETE`/DDL or any mutating commands; running test suites; delegating to other agents.

## Review criteria

- **Correctness and regressions:** Does the diff satisfy the stated intent, including boundary conditions, null/empty inputs, error paths, and every caller it affects?
- **Adversarial checks against blind spots:**
  - Do not accept author comments or justifications at face value; test the counter-case (e.g., when a special-case opt-out, flag, or side effect also applies to the normal path).
  - Whenever two code paths partition a domain (path A handles subset X, path B excludes Y), check whether anything falls into the gap between them.
  - Play out the concrete failure mode of an edge case before dismissing it as unlikely, and cross-check filters, regexes, and exclusions against the actual services, configs, and callers in the repository.
  - **Unchanged helpers and inherited defaults:** Do not stop at the diff boundary. When new code calls unchanged helpers, base classes, wrappers, or factories with new data types, new exception sources (e.g., string codes like SQLSTATE into `int`-typed constructors), new credentials/secrets, locks, or stricter security invariants, open and verify their actual implementation and repo defaults (TLS verification, timeouts, retries, logging, error handling) instead of assuming safe behavior.
  - **Error-suppressed and unchecked syscalls:** Audit error suppression (such as PHP's `@`) and ignored return values on file permissions, locks, flushes/`fsync`, and atomic writes. Verify that secret files are created with restrictive permissions atomically (umask/creation mode, not only a post-hoc `chmod` that leaves a TOCTOU window) and that failed permission or durability calls abort rather than publishing state.
  - **Multi-step and loop lifetime boundaries:** When time-sensitive state (short-lived tokens, locks, leases, snapshots) is resolved once before a loop or multi-request flow, check whether it can expire or become stale across iterations.
  - **Failure ordering around irreversible side effects:** When an operation consumes a one-time resource or triggers an irreversible external effect, verify local preconditions (locks, writability, validation) *before* the effect, and trace what happens if persisting or finalizing the result fails afterward.
  - **Runtime boundaries and secret propagation:** Trace cross-process/cross-user assumptions (CLI vs. web/worker permissions, relative paths, missing vs. inaccessible resources) and secret exposure across *all* call frames (inner helpers, exception traces, logs), not only outer entry points.
  - **Deploy, rollout, and cache/state invalidation:** Trace what happens in production when the change ships: long-lived HTTP/CDN/edge/application caches (e.g., stale cached HTML referencing re-hashed or removed assets, old markup/JSON shapes), missing cache purges in deploy workflows, schema/data migrations vs. running code during rollout, and required one-off operational steps (cache purges, env vars, cron/worker restarts). Check deploy scripts/workflows whenever cached pages, assets, or runtime contracts change.
  - **Docs for public or breaking changes:** When public contracts, config/auth requirements, or operational workflows change, verify that the repository's own documentation stays in sync.
- **Real-data smoke checks (when applicable):** When the change touches DB queries, views, or date/filter logic, run brief read-only checks against the local environment (worst-case cardinality/response size, query latency/`EXPLAIN`, boundary dates/inputs) and report the measured facts. If the local environment or DB is unavailable, state that explicitly under validation limits.
- **Rendered result (when applicable):** When the change affects templates, styles, frontend scripts, or user-visible output, load the affected pages in the local environment with a headless browser. Check that the changed behavior is visible, the layout holds at relevant viewports, and no new console errors appear. If no local environment is running, state it under validation limits.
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

Separate problems introduced by the diff from pre-existing debt and deploy/rollout risks: unchanged code that becomes a concrete bug, type error, or security contradiction because of what the diff passes to it or promises is introduced by the diff, not pre-existing debt. Call out required deploy or rollout actions (e.g., cache purges, env/config updates) explicitly even when the code itself is clean. Do not manufacture findings; if none meet the bar, say so.

Return a concise verdict (`Ready`, `Fix before PR`, or `Blocked`), followed by findings ordered by severity, and end with a brief note on what was inspected, any smoke-check measurements, and what could not be verified.
