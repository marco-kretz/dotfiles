# Antigravity CLI instructions

@[Shared agent instructions](~/.agents/AGENTS.md)

## Delegation and review

- Use Antigravity CLI's native subagents (`invoke_subagent`).
- Delegate large-file reads and multi-file searches to the built-in `research` subagent when only a bounded conclusion is needed; use targeted reads for small questions.
- For the shared `pull-request` skill, launch a fresh read-only `research` subagent (role: `PR Code Quality Reviewer`) before creating a PR. Pass the actual base/head, diff text or readable diff path, relevant source paths, project rules, and validation evidence.
- When strict code-quality review (`mkr-code-quality-review`) is requested, launch a second read-only `research` subagent (role: `MKR Code Quality Reviewer`) in parallel with the same inputs and instruct it to apply the `mkr-code-quality-review` skill.
- Keep implementation and publication decisions in the parent. Reviewers report findings; they do not edit or run test suites.
- If the reviewer subagent is unavailable or fails to launch, report the blocker rather than silently substituting another harness or an in-session self-review.
- For DDEV projects, do not use `Workspace: "branch"` or `"share"` on `invoke_subagent`; follow the DDEV worktree rules above.
