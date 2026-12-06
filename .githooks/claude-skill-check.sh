#!/bin/sh
# Claude Code PostToolUse hook (Edit|Write): after a SKILL.md is changed, validate its plugin
# so a broken frontmatter header is caught at the edit, not at commit time.
# Exit 2 sends the errors back to Claude.
path=$(cat | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*:[[:space:]]*"//; s/"$//; s/\\\\/\//g; s/\\/\//g')
case "$path" in
  */plugins/*/*/*/SKILL.md) ;;
  *) exit 0 ;;
esac
plugin=$(printf '%s\n' "$path" | sed 's|\(/plugins/[^/]*\)/.*|\1|')
command -v claude >/dev/null 2>&1 || exit 0
out=$(claude plugin validate "$plugin" 2>&1) && exit 0
printf '%s\n' "SKILL.md check: claude plugin validate failed for $plugin" >&2
printf '%s\n' "$out" | sed '/Plugin directory checks/,$d' | grep -E 'Validating skill|✘|❯' >&2
exit 2
