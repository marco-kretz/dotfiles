#!/usr/bin/env bash
input=$(cat)

cwd=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .workspace.project_dir // .cwd // ""')
dir=""
if [ -n "$cwd" ]; then
  dir=$(basename "$cwd")
fi

# Git branch: prefer Antigravity's vcs.branch, fall back to git
branch=$(printf '%s' "$input" | jq -r '.vcs.branch // ""')
if [ -z "$branch" ] && [ -n "$cwd" ] && git --no-optional-locks -C "$cwd" rev-parse --git-dir > /dev/null 2>&1; then
  branch=$(git --no-optional-locks -C "$cwd" symbolic-ref --short HEAD 2>/dev/null \
           || git --no-optional-locks -C "$cwd" rev-parse --short HEAD 2>/dev/null)
fi

format_tokens() {
  local tokens="$1"
  if [ -z "$tokens" ] || ! [[ "$tokens" =~ ^[0-9]+$ ]]; then
    printf -- "--"
    return
  fi

  LC_NUMERIC=C awk -v tokens="$tokens" 'BEGIN {
    if (tokens >= 1000) {
      printf "%.1fk", tokens / 1000
    } else {
      printf "%d", tokens
    }
  }'
}

used=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // empty')
token_count=$(printf '%s' "$input" | jq -r '
  (
    (if .context_window.current_usage != null then
       ((.context_window.current_usage.input_tokens // 0)
        + (.context_window.current_usage.cache_creation_input_tokens // 0)
        + (.context_window.current_usage.cache_read_input_tokens // 0))
       | if . > 0 then . else null end
     else null end)
    // .context_window.current_token_count
    // .context_window.used_tokens
    // .context_window.token_count
    // (if (.context_window.used_percentage != null) and ((.context_window.context_window_size // 0) > 0) then
          ((.context_window.used_percentage * .context_window.context_window_size / 100) | round)
        else null end)
  ) // empty
')

token_display=$(format_tokens "$token_count")
if [ -n "$used" ]; then
  context_usage=$(LC_NUMERIC=C printf "%s (%.0f%%)" "$token_display" "$used")
else
  context_usage="${token_display} (--)"
fi

location="${dir:-"--"}"
branch_display="$branch"

model=$(printf '%s' "$input" | jq -r '.model.display_name // ""')
effort=$(printf '%s' "$input" | jq -r '.model.effort // .effort.level // ""')
if [ -n "$effort" ]; then
  model_display="${model:-"--"} @ $effort"
else
  model_display="${model:-"--"}"
fi

# Truecolor from the Akari palette (~/.config/noctalia/palettes/Akari.json)
hex() { printf '\e[38;2;%d;%d;%dm' "0x${1:1:2}" "0x${1:3:2}" "0x${1:5:2}"; }
dim=$(hex '#a79c8c'); blue=$(hex '#91bff2'); green=$(hex '#85d9c3'); magenta=$(hex '#ff6b75')
yellow=$(hex '#efd08a'); red=$(hex '#ff9585'); reset=$'\e[0m'
sep=" ${dim}|${reset} "
usage_color=$green
if [ -n "$used" ]; then
  used_int="${used%%.*}"
  used_int="${used_int:-0}"
  [ "$used_int" -ge 50 ] && usage_color=$yellow
  [ "$used_int" -ge 80 ] && usage_color=$red
fi

# Nerd Font glyphs: folder, git branch, brain (model), gauge (context)
out="${blue}\uf07b ${location}${reset}"
[ -n "$branch_display" ] && out+="${sep}${green}\ue725 ${branch_display}${reset}"
out+="${sep}${magenta}\U000f09d1 ${model_display}${reset}${sep}${usage_color}\uf0e4 ${context_usage}${reset}"
printf "%b" "$out"
