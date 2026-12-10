# Claude Code instructions

@~/.agents/AGENTS.md

## Delegation and review

- Use Claude Code's native subagents.
- Delegate large-file reads and multi-file searches to Explore when only a bounded conclusion is needed; use targeted reads for small questions.
- For the shared `pull-request` skill (before creating a PR) and `pull-request-review` skill (existing PR):
  1. Make sure base and head resolve locally (for a PR, `git fetch origin pull/<n>/head`). Note `git status --porcelain`.
  2. Launch fresh reviewers in parallel: `code-quality-reviewer` always; `simplicity-reviewer` for non-trivial code changes or when strict review is requested (skip for trivial docs/config/typo diffs). Pass intent (not conclusions), base/head SHAs, relevant source paths, project rules, and validation evidence; for `pull-request-review` also existing reviews/comments and CI state. Reviewers inspect the diff, local DDEV data, and the rendered result themselves.
  3. Verify `git status --porcelain` is unchanged, then synthesize: deduplicate, verify doubtful claims, and let correctness/security win over simplification. For `pull-request`, fix in-scope `Blocking` and `Important` findings and skip `Minor` unless trivial and zero-risk. For `pull-request-review`, report without editing.
  4. For `pull-request`, after fixes run at most one follow-up `code-quality-reviewer` scoped to the fix diff and the addressed findings. After that, only `Blocking` regressions trigger another fix; note remaining items or ask.
- Keep implementation and publication decisions in the parent. Reviewers report findings; they do not edit or run test suites.
- If the configured reviewer is unavailable or fails to launch, report the blocker rather than silently substituting another harness or an in-session review.
- For DDEV projects, do not use EnterWorktree; follow the DDEV worktree rules above.
