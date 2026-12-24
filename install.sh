#!/usr/bin/env bash
# Install core.md + agents/<agent>.md into the agent's global instruction file,
# or remove them again. Only the marked block changes; other content is kept.
# Without a local copy of the rules (curl ... | bash), they are downloaded.
set -eu

# Read here, not in a function: there bash reports "main" for a piped script.
SCRIPT=${BASH_SOURCE[0]:-}
BASE_URL="https://raw.githubusercontent.com/Umnuar/agent-rules/${AGENT_RULES_REF:-main}"
BEGIN='<!-- BEGIN agent-rules (managed by install.sh) -->'
END='<!-- END agent-rules -->'
# cksum of the original single-file RULES.md, which users copied by hand.
LEGACY_CKSUM='3635969686 9368'
LEGACY_TITLE='# AI SOFTWARE ENGINEERING RULES (GLOBAL)'

usage() {
  cat <<'USAGE'
Usage: install.sh [--print | --uninstall] <claude|codex|gemini|all>...

  --print       write the combined rules to stdout and change nothing
  --uninstall   remove the rules and keep everything else in the file

Set AGENT_RULES_REF to download another branch, tag, or commit.
USAGE
}

# Sets ROOT to a folder that holds the rules, downloading them if needed.
find_rules() {
  if [ -f "$SCRIPT" ]; then
    ROOT=$(cd "$(dirname "$SCRIPT")" && pwd)
    if [ -f "$ROOT/core.md" ] && [ -d "$ROOT/agents" ]; then return 0; fi
  fi
  ROOT="$TMP/rules"
  mkdir -p "$ROOT/agents"
  for file in core.md $(printf 'agents/%s.md ' "$@"); do
    if ! curl -fsSL "$BASE_URL/$file" -o "$ROOT/$file" || [ ! -s "$ROOT/$file" ]; then
      echo "Could not download $BASE_URL/$file; nothing was changed." >&2
      return 1
    fi
  done
}

build() {
  cat "$ROOT/core.md" && echo && cat "$ROOT/agents/$1.md"
}

destination() {
  case "$1" in
    claude) echo "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md" ;;
    codex) echo "${CODEX_HOME:-$HOME/.codex}/AGENTS.md" ;;
    gemini) echo "${GEMINI_CLI_HOME:-$HOME}/.gemini/GEMINI.md" ;;
  esac
}

# Prints what an existing file holds: "block", "legacy" (an unmodified old
# RULES.md), "none", or an error state: "edited-legacy" or "bad-markers".
file_state() {
  markers=$(awk -v b="$BEGIN" -v e="$END" '
    { sub(/\r$/, "") }
    $0 == b { nb++; if (ne) bad = 1 }
    $0 == e { ne++; if (!nb) bad = 1 }
    END {
      if (!nb && !ne) print "none"
      else if (nb == 1 && ne == 1 && !bad) print "block"
      else print "bad-markers"
    }' "$1")
  if [ "$markers" != none ]; then
    echo "$markers"
  elif [ "$(tr -d '\r' < "$1" | cksum)" = "$LEGACY_CKSUM" ]; then
    echo legacy
  elif grep -qF "$LEGACY_TITLE" "$1"; then
    echo edited-legacy
  else
    echo none
  fi
}

explain_state() {
  case "$3" in
    edited-legacy)
      echo "$1: $2 holds an edited copy of the old RULES.md." >&2
      echo "  Remove the old rules from it, keep your own notes, and run this again." >&2
      ;;
    bad-markers)
      echo "$1: the agent-rules markers in $2 are incomplete or repeated; fix them first." >&2
      ;;
  esac
}

backup() {
  copy="$2.bak.$(date +%Y%m%d-%H%M%S)"
  while [ -e "$copy" ]; do copy="${copy}x"; done
  cp -p "$2" "$copy" || return 1
  echo "$1: backed up to $copy"
}

# Explicit "|| return 1" is needed: "set -e" is off inside "install_agent || ...".
install_agent() {
  agent=$1
  dest=$(destination "$agent")
  block="$TMP/block"
  new="$TMP/new"

  { echo "$BEGIN" && build "$agent" && echo "$END"; } > "$block" || return 1

  if [ ! -s "$dest" ]; then
    cp "$block" "$new" || return 1
  else
    state=$(file_state "$dest")
    case "$state" in
      block)
        awk -v b="$BEGIN" -v e="$END" -v block="$block" '
          { line = $0; sub(/\r$/, "", line) }
          line == b { while ((getline text < block) > 0) print text; skip = 1 }
          !skip { print }
          line == e { skip = 0 }' "$dest" > "$new" || return 1
        ;;
      legacy) cp "$block" "$new" || return 1 ;;
      none) { cat "$dest"; echo; echo; cat "$block"; } > "$new" || return 1 ;;
      *) explain_state "$agent" "$dest" "$state"; return 1 ;;
    esac
  fi

  if [ -f "$dest" ] && cmp -s "$new" "$dest"; then
    echo "$agent: $dest is up to date"
  else
    mkdir -p "$(dirname "$dest")" || return 1
    if [ -s "$dest" ]; then backup "$agent" "$dest" || return 1; fi
    # Write through the path so a symlinked dotfile stays a symlink.
    cat "$new" > "$dest" || return 1
    echo "$agent: installed to $dest"
  fi

  if [ "$agent" = codex ] && [ -s "$(dirname "$dest")/AGENTS.override.md" ]; then
    echo "codex: warning: AGENTS.override.md in the same folder replaces AGENTS.md" >&2
  fi
}

uninstall_agent() {
  agent=$1
  dest=$(destination "$agent")
  new="$TMP/new"

  state=none
  if [ -s "$dest" ]; then state=$(file_state "$dest"); fi
  case "$state" in
    none) echo "$agent: no rules installed in $dest"; return 0 ;;
    legacy) : > "$new" || return 1 ;;
    block)
      # Drop the block and the blank lines install_agent put before it.
      awk -v b="$BEGIN" -v e="$END" '
        { line = $0; sub(/\r$/, "", line) }
        line == b { blanks = ""; skip = 1 }
        !skip && line == "" { blanks = blanks $0 "\n"; next }
        !skip { printf "%s", blanks; blanks = ""; print }
        line == e { skip = 0 }
        END { printf "%s", blanks }' "$dest" > "$new" || return 1
      ;;
    *) explain_state "$agent" "$dest" "$state"; return 1 ;;
  esac

  backup "$agent" "$dest" || return 1
  if ! grep -q '[^[:space:]]' "$new" && [ ! -L "$dest" ]; then
    rm "$dest" || return 1
    echo "$agent: removed $dest, which held only these rules"
  else
    cat "$new" > "$dest" || return 1
    echo "$agent: removed the rules from $dest"
  fi
}

# Everything runs from here, so a partly downloaded script does nothing.
main() {
  action=install
  agents=''
  for arg in "$@"; do
    case "$arg" in
      --print|--uninstall)
        if [ "$action" != install ]; then usage >&2; exit 2; fi
        action=${arg#--}
        ;;
      -h|--help) usage; exit 0 ;;
      claude|codex|gemini) agents="$agents $arg" ;;
      all) agents='claude codex gemini' ;;
      *) echo "Unknown argument: $arg" >&2; usage >&2; exit 2 ;;
    esac
  done
  if [ -z "$agents" ]; then usage >&2; exit 2; fi

  TMP=$(mktemp -d)
  trap 'rm -rf "$TMP"' EXIT
  # shellcheck disable=SC2086 # $agents is a list of fixed names
  if [ "$action" != uninstall ]; then find_rules $agents || exit 1; fi

  status=0
  for agent in $agents; do
    case "$action" in
      print) build "$agent" || status=1 ;;
      install) install_agent "$agent" || status=1 ;;
      uninstall) uninstall_agent "$agent" || status=1 ;;
    esac
  done
  exit "$status"
}

main "$@"
