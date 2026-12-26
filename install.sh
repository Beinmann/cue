#!/usr/bin/env bash
# Install vocabulary.md into an agent's global (or a project's) instructions file.
# ai-vocabulary.md (keywords read on demand) is copied next to the target, and
# sidecar files in keywords/ to a keywords/ dir there.
# For claude/codex/gemini the path of this clone is written to cue-source next
# to the target (used by reload-me).
# Idempotent: the block between the markers is replaced on re-run.
#
#   ./install.sh claude            -> ~/.claude/CLAUDE.md
#   ./install.sh codex             -> ~/.codex/AGENTS.md
#   ./install.sh gemini            -> ~/.gemini/GEMINI.md
#   ./install.sh file <path>       -> any file you name
#   ./install.sh project [dir]     -> <dir>/AGENTS.md (default: current dir)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
src="$here/vocabulary.md"
begin='<!-- vocabulary:begin (managed by install.sh of the cue tool, edit vocabulary.md instead) -->'
end='<!-- vocabulary:end -->'

case "${1:-}" in
  claude)  target="$HOME/.claude/CLAUDE.md" ;;
  codex)   target="$HOME/.codex/AGENTS.md" ;;
  gemini)  target="$HOME/.gemini/GEMINI.md" ;;
  file)    target="${2:?usage: install.sh file <path>}" ;;
  project) target="${2:-.}/AGENTS.md" ;;
  *) sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac

mkdir -p "$(dirname "$target")"
touch "$target"

tmp="$(mktemp)"
# Drop any existing managed block, then append the fresh one.
# Match on the marker prefix so blocks written with an older wording are replaced too.
awk -v b="${begin%% (*}" -v e="$end" '
  index($0, b) == 1 {skip=1; next}
  $0 == e {skip=0; next}
  !skip {print}
' "$target" > "$tmp"
# Trim trailing blank lines before appending.
sed -i -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$tmp"
{
  [ -s "$tmp" ] && printf '\n'
  cat "$tmp"
  [ -s "$tmp" ] && printf '\n'
  printf '%s\n' "$begin"
  cat "$src"
  printf '%s\n' "$end"
} > "$target"
rm -f "$tmp"

# Keywords that vocabulary.md only lists by name, read on demand.
cp "$here/ai-vocabulary.md" "$(dirname "$target")/"

# Sidecar files: keywords whose full definition lives in keywords/*.md are
# copied next to the target file, where vocabulary.md refers to them.
if [ -d "$here/keywords" ]; then
  mkdir -p "$(dirname "$target")/keywords"
  cp "$here"/keywords/*.md "$(dirname "$target")/keywords/"
fi
# Lets reload-me find this clone from any project. Global targets only: a
# project directory must not get a machine-specific path.
case "$1" in
  claude|codex|gemini) printf '%s\n' "$here" > "$(dirname "$target")/cue-source" ;;
esac
echo "installed vocabulary into $target"
