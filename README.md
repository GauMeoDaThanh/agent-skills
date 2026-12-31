# agent-skills

Kho lưu trữ cá nhân các **Agent Skills** chuẩn `SKILL.md` dùng chung cho **Antigravity**, **Claude Code**, và **OpenAI Codex** trên cả **Windows** và **Linux/macOS**.

## Danh sách skills

| Skill | Mô tả |
|---|---|
| [`buying-research`](skills/buying-research/SKILL.md) | Nghiên cứu mua sắm đối chiếu phản hồi thực tế từ **voz.vn** và **Reddit** theo ngân sách + giá VN, kèm ảnh thật sản phẩm, bảng so sánh ưu/nhược điểm và chốt **Best P/P** (luôn trả lời bằng tiếng Việt). |

## Đường dẫn cài đặt mặc định

| Agent | Global | Project (`-Project` / `--project`) |
|---|---|---|
| **Antigravity** | `~/.gemini/config/skills/` | `<project>/.agents/skills/` |
| **Claude Code** | `~/.claude/skills/` | `<project>/.claude/skills/` |
| **OpenAI Codex** | `$CODEX_HOME/skills/` (hoặc `~/.agents/skills/`) | `<project>/.agents/skills/` |

*(Lưu ý: khi cài theo project với cả Antigravity + Codex, script tự gộp trùng vì dùng chung `.agents/skills/`.)*

## Cách cài đặt

### Windows (PowerShell)

*(Nếu PowerShell báo chặn script, chạy bằng `powershell -ExecutionPolicy Bypass -File .\install.ps1 ...`)*

```powershell
# Xem danh sách skill
.\install.ps1 -List

# Cài tất cả skill cho Antigravity
.\install.ps1 -Antigravity

# Cài 1 skill cụ thể cho Claude Code + Codex (ghi đè nếu đã có)
.\install.ps1 -Claude -Codex -Skill buying-research -Force

# Cài cho cả 3 agent dạng symlink/junction (tự đồng bộ khi git pull)
.\install.ps1 -All -Mode link -Force

# Chạy thử không ghi file
.\install.ps1 -All -DryRun

# Cài cục bộ vào 1 repo/project
.\install.ps1 -Claude -Antigravity -Project C:\path\to\project
```

### Linux / macOS (Bash)

```bash
chmod +x ./install.sh

# Xem danh sách skill
./install.sh --list

# Cài tất cả skill cho Antigravity
./install.sh --antigravity

# Cài 1 skill cụ thể cho Claude Code + Codex (ghi đè nếu đã có)
./install.sh --claude --codex --skill buying-research --force

# Cài cho cả 3 agent dạng symlink (tự đồng bộ khi git pull)
./install.sh --all --mode link --force

# Chạy thử không ghi file
./install.sh --all --dry-run

# Cài cục bộ vào 1 repo/project
./install.sh --claude --antigravity --project /path/to/project
```

## Thêm skill mới

1. Tạo thư mục `skills/<ten-skill>/` chứa file `SKILL.md` (có YAML frontmatter `name` và `description`).
2. Chạy lại script với flag agent tương ứng (`-Force` / `--force` nếu cập nhật skill đã cài).
