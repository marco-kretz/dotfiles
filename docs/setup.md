# Setup

## Basics

```bash
sudo pacman -S stow
cp antigravity/.gemini/antigravity-cli/settings.json.example antigravity/.gemini/antigravity-cli/settings.json   # git-ignored, machine-local
cp claude-code/.claude/settings.json.example claude-code/.claude/settings.json   # git-ignored, machine-local
stow --no-folding -t ~ agents antigravity claude-code playwright
```

If existing files conflict, back them up and compare them first; do not use a blind `stow --adopt`.

## Agent rules and skills

Shared rules live in `agents/.agents/AGENTS.md` and shared skills in `agents/.agents/skills/` (stowed to `~/.agents/`).

- **Claude Code** imports `~/.agents/AGENTS.md` from `~/.claude/CLAUDE.md`.
- **Antigravity CLI** (`antigravity` package) includes `~/.agents/AGENTS.md` from `~/.gemini/config/AGENTS.md`.
- Both read shared skills through symlinks in `~/.claude/skills/` and `~/.gemini/config/skills/`:

```bash
./link-agent-skills.sh --dry-run --prune
./link-agent-skills.sh --prune
```

The linker keeps existing files and foreign symlinks; `--prune` only removes its own broken links.
Because `stow --no-folding` keeps `~/.agents/skills/` as a real directory, private skills from another stow directory can be stowed alongside these and picked up by the same linker.
Skills must not embed harness-specific agent names, model IDs or tool APIs; those belong in `CLAUDE.md` or `~/.gemini/config/AGENTS.md`.
The skills are dotfile-owned forks: to adopt an upstream skill, inspect it in a temp directory and copy it in
instead of installing over the symlinks.

`openai-image` needs an API key, kept outside the repo:

```bash
install -m 600 /dev/null ~/.config/openai.env
printf 'export OPENAI_API_KEY=sk-...\n' > ~/.config/openai.env
```

Tests for the linker and skill format:

```bash
PYTHONDONTWRITEBYTECODE=1 python -m unittest discover -s tests
```

## Playwright CLI

`playwright-cli` comes from mise; the stowed config runs headless Playwright Chromium (`playwright-cli install-browser chromium`) with an isolated
in-memory profile. Claude Code points `PLAYWRIGHT_MCP_CONFIG` at it, because the CLI otherwise only reads
`.playwright/cli.config.json` from the current directory. `playwright-cli -s=<session> config-print` shows the resolved config.

```bash
playwright-cli -s=my-task open https://your-project.ddev.site
playwright-cli -s=my-task find "relevant label"
playwright-cli -s=my-task close
```
