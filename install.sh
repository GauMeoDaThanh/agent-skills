#!/usr/bin/env bash
set -euo pipefail

# Install reusable AI agent skills into Antigravity, Claude Code, and/or OpenAI Codex on Linux/macOS.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_ROOT="${SCRIPT_DIR}/skills"

TARGET_ANTIGRAVITY=0
TARGET_CLAUDE=0
TARGET_CODEX=0
MODE="copy"
PROJECT_DIR=""
FORCE=0
DRY_RUN=0
LIST_ONLY=0
SELECTED_SKILLS=()

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Target flags (pick one or more):
  --antigravity       Install to ~/.gemini/config/skills (or <project>/.agents/skills)
  --claude            Install to ~/.claude/skills (or <project>/.claude/skills)
  --codex             Install to $CODEX_HOME/skills or ~/.agents/skills (or <project>/.agents/skills)
  --all               Install to Antigravity, Claude Code, and Codex

Options:
  --skill <name>      Install only the named skill (repeatable). Defaults to all skills.
  --mode <copy|link>  copy (default) or symlink into the target directory
  --project <dir>     Install project-locally into <dir> instead of global home paths
  --force             Overwrite existing installed skill directories
  --dry-run           Show planned actions without modifying files
  --list              List available skills and exit
  -h, --help          Show this help message

Examples:
  ./install.sh --antigravity --skill buying-research
  ./install.sh --claude --codex --force
  ./install.sh --all --mode link --dry-run
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --antigravity) TARGET_ANTIGRAVITY=1; shift ;;
    --claude)      TARGET_CLAUDE=1; shift ;;
    --codex)       TARGET_CODEX=1; shift ;;
    --all)         TARGET_ANTIGRAVITY=1; TARGET_CLAUDE=1; TARGET_CODEX=1; shift ;;
    --skill)
      [[ $# -ge 2 ]] || { echo "Error: --skill requires a name." >&2; exit 1; }
      SELECTED_SKILLS+=("$2"); shift 2 ;;
    --mode)
      [[ $# -ge 2 ]] || { echo "Error: --mode requires copy or link." >&2; exit 1; }
      MODE="$2"
      [[ "$MODE" == "copy" || "$MODE" == "link" ]] || { echo "Error: --mode must be 'copy' or 'link'." >&2; exit 1; }
      shift 2 ;;
    --project)
      [[ $# -ge 2 ]] || { echo "Error: --project requires a directory path." >&2; exit 1; }
      PROJECT_DIR="$2"; shift 2 ;;
    --force)   FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --list)    LIST_ONLY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ ! -d "$SKILLS_ROOT" ]]; then
  echo "Error: Skills directory not found: $SKILLS_ROOT" >&2
  exit 1
fi

AVAILABLE_SKILLS=()
while IFS= read -r d; do
  [[ -f "$d/SKILL.md" ]] && AVAILABLE_SKILLS+=("$(basename "$d")")
done < <(find "$SKILLS_ROOT" -mindepth 1 -maxdepth 1 -type d | sort)

if [[ "$LIST_ONLY" -eq 1 ]]; then
  echo "Available skills in ${SKILLS_ROOT}:"
  for s in "${AVAILABLE_SKILLS[@]}"; do
    echo "  - $s"
  done
  exit 0
fi

if [[ "$TARGET_ANTIGRAVITY" -eq 0 && "$TARGET_CLAUDE" -eq 0 && "$TARGET_CODEX" -eq 0 ]]; then
  echo "Error: Specify at least one target flag: --antigravity, --claude, --codex, or --all." >&2
  usage
  exit 1
fi

if [[ "${#SELECTED_SKILLS[@]}" -eq 0 ]]; then
  SELECTED_SKILLS=("${AVAILABLE_SKILLS[@]}")
else
  for name in "${SELECTED_SKILLS[@]}"; do
    if [[ ! -f "${SKILLS_ROOT}/${name}/SKILL.md" ]]; then
      echo "Error: Skill '${name}' not found (or missing SKILL.md) under ${SKILLS_ROOT}." >&2
      exit 1
    fi
  done
fi

if [[ "${#SELECTED_SKILLS[@]}" -eq 0 ]]; then
  echo "Error: No valid skills found under ${SKILLS_ROOT}." >&2
  exit 1
fi

# Collect unique destination roots and labels
TARGET_LABELS=()
TARGET_ROOTS=()

add_target() {
  local label="$1"
  local root="$2"
  local i
  for i in "${!TARGET_ROOTS[@]}"; do
    if [[ "${TARGET_ROOTS[$i]}" == "$root" ]]; then
      TARGET_LABELS[$i]="${TARGET_LABELS[$i]}+${label}"
      return
    fi
  done
  TARGET_LABELS+=("$label")
  TARGET_ROOTS+=("$root")
}

if [[ -n "$PROJECT_DIR" ]]; then
  PROJECT_ROOT="$(cd "$PROJECT_DIR" && pwd)"
  [[ "$TARGET_ANTIGRAVITY" -eq 1 ]] && add_target "Antigravity" "${PROJECT_ROOT}/.agents/skills"
  [[ "$TARGET_CODEX" -eq 1 ]]       && add_target "Codex"       "${PROJECT_ROOT}/.agents/skills"
  [[ "$TARGET_CLAUDE" -eq 1 ]]      && add_target "Claude"      "${PROJECT_ROOT}/.claude/skills"
else
  [[ "$TARGET_ANTIGRAVITY" -eq 1 ]] && add_target "Antigravity" "${HOME}/.gemini/config/skills"
  [[ "$TARGET_CLAUDE" -eq 1 ]]      && add_target "Claude"      "${HOME}/.claude/skills"
  if [[ "$TARGET_CODEX" -eq 1 ]]; then
    if [[ -n "${CODEX_HOME:-}" ]]; then
      add_target "Codex" "${CODEX_HOME}/skills"
    else
      add_target "Codex" "${HOME}/.agents/skills"
    fi
  fi
fi

for i in "${!TARGET_ROOTS[@]}"; do
  label="${TARGET_LABELS[$i]}"
  root="${TARGET_ROOTS[$i]}"
  echo ""
  echo "[$label] -> $root"

  if [[ "$DRY_RUN" -eq 0 ]]; then
    mkdir -p "$root"
  fi

  for name in "${SELECTED_SKILLS[@]}"; do
    src="${SKILLS_ROOT}/${name}"
    dest="${root}/${name}"

    if [[ -e "$dest" || -L "$dest" ]]; then
      if [[ "$FORCE" -eq 0 ]]; then
        echo "  SKIP  $name (already exists; pass --force to overwrite)"
        continue
      fi
      if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  DRY   OVERWRITE ($MODE) $name -> $dest"
        continue
      fi
      rm -rf "$dest"
    elif [[ "$DRY_RUN" -eq 1 ]]; then
      echo "  DRY   INSTALL ($MODE) $name -> $dest"
      continue
    fi

    if [[ "$MODE" == "link" ]]; then
      ln -s "$src" "$dest"
      echo "  LINK  $name -> $src"
    else
      cp -R "$src" "$dest"
      echo "  COPY  $name -> $dest"
    fi
  done
done

echo ""
echo "Done."
