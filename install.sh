#!/usr/bin/env bash
# Build core.md + agents/<agent>.md and install it into the agent's global
# instruction file. Only the marked block is replaced; other content is kept.
set -eu

ROOT=$(cd "$(dirname "$0")" && pwd)
BEGIN='<!-- BEGIN agent-rules (managed by install.sh) -->'
END='<!-- END agent-rules -->'
# cksum of the original single-file RULES.md, which users copied by hand.
LEGACY_CKSUM='3635969686 9368'
LEGACY_TITLE='# AI SOFTWARE ENGINEERING RULES (GLOBAL)'

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--print] <claude|codex|gemini|all>...

  --print   write the combined rules to stdout and change nothing
USAGE
}

build() {
  cat "$ROOT/core.md"
  echo
  cat "$ROOT/agents/$1.md"
}

destination() {
  case "$1" in
    claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md" ;;
    codex) echo "${CODEX_HOME:-$HOME/.codex}/AGENTS.md" ;;
    gemini) echo "${GEMINI_CLI_HOME:-$HOME}/.gemini/GEMINI.md" ;;
  esac
}

# Prints "none", "ok", or "bad" for the markers in a file.
marker_state() {
  awk -v b="$BEGIN" -v e="$END" '
    { sub(/\r$/, "") }
    $0 == b { nb++; if (ne) bad = 1 }
    $0 == e { ne++; if (!nb) bad = 1 }
    END {
      if (!nb && !ne) print "none"
      else if (nb == 1 && ne == 1 && !bad) print "ok"
      else print "bad"
    }' "$1"
}

# Explicit "|| return 1" is needed: "set -e" is off inside "install_agent || ...".
install_agent() {
  agent=$1
  dest=$(destination "$agent")
  block="$TMP/block"
  new="$TMP/new"

  { echo "$BEGIN"; build "$agent"; echo "$END"; } > "$block" || return 1

  if [ ! -s "$dest" ]; then
    cp "$block" "$new" || return 1
  else
    case "$(marker_state "$dest")" in
      ok)
        awk -v b="$BEGIN" -v e="$END" -v block="$block" '
          { line = $0; sub(/\r$/, "", line) }
          line == b { while ((getline text < block) > 0) print text; skip = 1 }
          !skip { print }
          line == e { skip = 0 }' "$dest" > "$new" || return 1
        ;;
      none)
        if [ "$(tr -d '\r' < "$dest" | cksum)" = "$LEGACY_CKSUM" ]; then
          cp "$block" "$new" || return 1
        elif grep -qF "$LEGACY_TITLE" "$dest"; then
          echo "$agent: $dest holds an edited copy of the old RULES.md." >&2
          echo "  Remove the old rules from it, keep your own notes, and run this again." >&2
          return 1
        else
          { cat "$dest"; echo; echo; cat "$block"; } > "$new" || return 1
        fi
        ;;
      *)
        echo "$agent: the agent-rules markers in $dest are incomplete or repeated; fix them first." >&2
        return 1
        ;;
    esac
  fi

  if [ -f "$dest" ] && cmp -s "$new" "$dest"; then
    echo "$agent: $dest is up to date"
  else
    mkdir -p "$(dirname "$dest")" || return 1
    if [ -s "$dest" ]; then
      backup="$dest.bak.$(date +%Y%m%d-%H%M%S)"
      while [ -e "$backup" ]; do backup="${backup}x"; done
      cp -p "$dest" "$backup" || return 1
      echo "$agent: backed up to $backup"
    fi
    # Write through the path so a symlinked dotfile stays a symlink.
    cat "$new" > "$dest" || return 1
    echo "$agent: installed to $dest"
  fi

  if [ "$agent" = codex ] && [ -s "$(dirname "$dest")/AGENTS.override.md" ]; then
    echo "codex: warning: AGENTS.override.md in the same folder replaces AGENTS.md" >&2
  fi
}

print_only=0
agents=''
for arg in "$@"; do
  case "$arg" in
    --print) print_only=1 ;;
    -h|--help) usage; exit 0 ;;
    claude|codex|gemini) agents="$agents $arg" ;;
    all) agents='claude codex gemini' ;;
    *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done
[ -n "$agents" ] || { usage >&2; exit 2; }

if [ "$print_only" = 1 ]; then
  for agent in $agents; do build "$agent"; done
  exit 0
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
status=0
for agent in $agents; do
  install_agent "$agent" || status=1
done
exit "$status"
