# agent-skills

Personal repository of reusable **Agent Skills** (`SKILL.md`) for **Antigravity**, **Claude Code**, and **OpenAI Codex**, with cross-platform installers for **Windows** and **Linux/macOS**.

## Available Skills

| Skill | Description |
|---|---|
| [`buying-research`](skills/buying-research/SKILL.md) | Researches product purchases by cross-checking real user feedback from **voz.vn** and **Reddit** against your budget and Vietnam street pricing. Includes real product images, pros/cons, and a justified **Best P/P** recommendation (replies in Vietnamese). |

## Default Install Paths

| Agent | Global | Project (`-Project` / `--project`) |
|---|---|---|
| **Antigravity** | `~/.gemini/config/skills/` | `<project>/.agents/skills/` |
| **Claude Code** | `~/.claude/skills/` | `<project>/.claude/skills/` |
| **OpenAI Codex** | `$CODEX_HOME/skills/` (or `~/.agents/skills/`) | `<project>/.agents/skills/` |

*(When installing project-locally for both Antigravity and Codex, the scripts automatically deduplicate the shared `.agents/skills/` directory.)*

## Usage

### Windows (PowerShell)

*(If PowerShell blocks script execution, run with `powershell -ExecutionPolicy Bypass -File .\install.ps1 ...`.)*

```powershell
# List available skills
.\install.ps1 -List

# Install all skills for Antigravity
.\install.ps1 -Antigravity

# Install a specific skill for Claude Code and Codex (overwrite if present)
.\install.ps1 -Claude -Codex -Skill buying-research -Force

# Install for all three agents using links (junction/symlink)
.\install.ps1 -All -Mode link -Force

# Preview actions without modifying files
.\install.ps1 -All -DryRun

# Install project-locally into a repository
.\install.ps1 -Claude -Antigravity -Project C:\path\to\project
```

### Linux / macOS (Bash)

```bash
chmod +x ./install.sh

# List available skills
./install.sh --list

# Install all skills for Antigravity
./install.sh --antigravity

# Install a specific skill for Claude Code and Codex (overwrite if present)
./install.sh --claude --codex --skill buying-research --force

# Install for all three agents using symlinks
./install.sh --all --mode link --force

# Preview actions without modifying files
./install.sh --all --dry-run

# Install project-locally into a repository
./install.sh --claude --antigravity --project /path/to/project
```

## Options Reference

| Windows | Linux/macOS | Purpose |
|---|---|---|
| `-Antigravity` | `--antigravity` | Target Antigravity |
| `-Claude` | `--claude` | Target Claude Code |
| `-Codex` | `--codex` | Target OpenAI Codex |
| `-All` | `--all` | Target all three agents |
| `-Skill <name>` | `--skill <name>` | Install only the named skill (defaults to all) |
| `-Mode copy\|link` | `--mode copy\|link` | Copy files (default) or link/junction to this repo |
| `-Project <dir>` | `--project <dir>` | Install into `<dir>` instead of global home paths |
| `-Force` | `--force` | Overwrite existing skill directories |
| `-DryRun` | `--dry-run` | Print planned actions without writing files |
| `-List` | `--list` | List available skills and exit |

## Adding a New Skill

1. Create `skills/<skill-name>/SKILL.md` with YAML frontmatter (`name` and `description`).
2. Re-run the installer with your target flags (pass `-Force` / `--force` when updating an existing copy).
