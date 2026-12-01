# Antigravity CLI instructions

@[Shared agent instructions](~/.agents/AGENTS.md)

## Delegation and review

- Use Antigravity CLI's native subagents (`invoke_subagent`).
- Delegate large-file reads and multi-file searches to the built-in `research` subagent when only a bounded conclusion is needed; use targeted reads for small questions.
- For the shared `pull-request` skill, before creating a PR:
  1. When the change touches DB queries, views, or date/filter logic, run a brief real-data smoke check in the local environment first (worst-case cardinality/response size, query latency, boundary dates/inputs) and pass the measured facts as validation evidence.
  2. Always launch two fresh read-only `research` subagents in parallel with `Model: "inherit"`: `PR Code Quality Reviewer` (correctness, edge cases, security, tests, project rules) and `MKR Code Quality Reviewer` (applying `mkr-code-quality-review`). Pass base/head, diff path, source paths, project rules, and validation + smoke-check evidence.
  3. Fix all in-scope Blocking and Important findings; skip minor/cosmetic nitpicks unless trivial and zero-risk.
  4. If fixes were applied, run at most one targeted follow-up review (`PR Code Quality Reviewer`, `Model: "inherit"`) scoped strictly to the fix diff and its edge cases. Never exceed 2 review rounds total; after round 2, only Blocking regressions trigger another fix—note remaining items in the PR description or ask the user.
- Keep implementation and publication decisions in the parent. Reviewers report findings; they do not edit or run test suites.
- If the reviewer subagent is unavailable or fails to launch, report the blocker rather than silently substituting another harness or an in-session self-review.
- For DDEV projects, do not use `Workspace: "branch"` or `"share"` on `invoke_subagent`; follow the DDEV worktree rules above.
