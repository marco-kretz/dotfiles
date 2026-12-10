# Antigravity CLI instructions

@[Shared agent instructions](~/.agents/AGENTS.md)

## Delegation and review

- Use Antigravity CLI's native subagents (`invoke_subagent`).
- Delegate large-file reads and multi-file searches to the built-in `research` subagent when only a bounded conclusion is needed; use targeted reads for small questions.
- For the shared `pull-request` skill (before creating a PR) and `pull-request-review` skill (when reviewing an existing PR):
  1. Define a `readonly-reviewer` subagent via `define_subagent` (if not already defined in this session) with `EnableWriteTools: true`, `EnableSubagentTools: false`, `EnableMCPTools: false`, and a strict read-only system prompt: report findings only; never create, edit, or delete files, never run mutating `git` or DB commands, and never run test suites; read-only inspection commands (`git diff`, `git log`, `git show`, `git status`, read-only DB `SELECT`/`EXPLAIN` checks, headless browser inspection of the local environment without state-changing actions) are allowed.
  2. Launch fresh `readonly-reviewer` subagents in parallel with `Model: "inherit"`:
     - `PR Code Quality Reviewer` (always): instruct it to read `~/.gemini/config/skills/pr-code-quality-review/SKILL.md` first, inspect `git diff <base>...<head>` itself, and run read-only real-data smoke checks when DB queries, views, or date/filter logic are touched.
     - `Simplicity Reviewer` (all non-trivial code changes, or whenever strict review is requested; skip for trivial docs/config/typo diffs): instruct it to read `~/.gemini/config/skills/simplicity-review/SKILL.md` first and inspect `git diff <base>...<head>` itself.
     - Pass both subagents the task/PR intent (not conclusions), base/head, relevant source paths, project rules, and any validation evidence from the parent (plus existing reviews/comments and CI state for `pull-request-review`).
  3. Verify the working tree is untouched (`git status`), then synthesize both reports in the parent: deduplicate overlapping points and let correctness/security override simplification on conflicts. For `pull-request`, fix all in-scope `Blocking` and `Important` findings and skip `Minor` nitpicks unless trivial and zero-risk. For `pull-request-review`, report the synthesized findings to the user without editing files.
  4. For `pull-request`, if fixes were applied, run at most one targeted follow-up review (`PR Code Quality Reviewer`, `readonly-reviewer`, `Model: "inherit"`) scoped strictly to the fix diff, its edge cases, and verification of the addressed round-1 findings. Never exceed 2 review rounds total; after round 2, only `Blocking` regressions trigger another fix (note remaining items in the PR description or ask the user).
- Keep implementation and publication decisions in the parent. Reviewers report findings and may run read-only inspection commands (`git`, read-only DB checks); they do not edit files or run test suites.
- If a reviewer subagent is unavailable or fails to launch, report the blocker rather than silently substituting another harness or an in-session self-review.
- For DDEV projects, do not use `Workspace: "branch"` or `"share"` on `invoke_subagent`; follow the DDEV worktree rules above.
