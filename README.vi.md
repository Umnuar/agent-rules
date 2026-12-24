# Quy Tắc Kỹ Sư Phần Mềm AI (Toàn Cục)

**🇻🇳 Tiếng Việt** | [English](README.md)

Bộ rule global cho AI coding agent: một lõi dùng chung, cộng phần riêng ngắn cho từng agent **Claude Code**, **Codex CLI** và **Gemini CLI / Antigravity**. Script cài sẽ ghép hai phần lại và giữ nguyên những gì bạn đang có trong file global.

*(Nội dung rule chính thức viết bằng tiếng Anh, trong `core.md` và `agents/`.)*

## Cấu trúc

| File | Nội dung |
|---|---|
| `core.md` | Rule đúng với mọi agent: cổng duyệt an toàn, giữ sạch workspace, thiết kế, kiểm thử, báo cáo |
| `agents/claude.md` | Chế độ permission, plan mode, subagent, skill |
| `agents/codex.md` | Cách xin duyệt, lỗi do sandbox |
| `agents/gemini.md` | Prompt xác nhận, chế độ không tương tác, file ghi nhớ `GEMINI.md` dùng chung |
| `install.sh` | Ghép `core.md` với file của một agent rồi cài |

Mỗi agent nhận khoảng 7,5 KB rule.

**Rule mới đặt ở đâu:** nếu đổi sang agent khác mà rule vẫn đúng thì đưa vào `core.md`, còn lại đưa vào file của agent đó. Chỉ thêm rule riêng khi đã thấy lỗi xảy ra thật, đừng đoán trước.

## Cài đặt

```bash
./install.sh claude        # hoặc: codex, gemini, all
```

| Agent | Đích đến | Biến đổi thư mục |
|---|---|---|
| Claude Code | `~/.claude/CLAUDE.md` | `CLAUDE_CONFIG_DIR` |
| Codex CLI | `~/.codex/AGENTS.md` | `CODEX_HOME` |
| Gemini CLI | `~/.gemini/GEMINI.md` | `GEMINI_CLI_HOME` |

Trên Windows, chạy bằng Git Bash. Muốn xem bản ghép mà không cài, chạy `./install.sh --print claude`.

Khi file đích đã có sẵn, script sẽ:

- Ghi rule vào giữa `<!-- BEGIN agent-rules ... -->` và `<!-- END agent-rules -->`, những lần sau chỉ thay đúng khối này. Ghi chú của bạn và ghi nhớ mà Gemini CLI lưu trong `GEMINI.md` được giữ nguyên.
- Lưu một bản `.bak` có thời gian bên cạnh file trước khi sửa.
- Thay bản `RULES.md` cũ nếu bạn chưa sửa gì. Nếu bạn đã sửa, script dừng lại và yêu cầu bạn xoá phần rule cũ trước.

Muốn cập nhật thì pull repo rồi chạy lại script. Hãy sửa `core.md` hoặc `agents/*.md`, đừng sửa khối đã cài.

**Antigravity:** Google đã chuyển tài khoản miễn phí và Google AI Pro/Ultra từ Gemini CLI sang [Antigravity CLI](https://antigravity.google/docs/cli/gcli-migration). Có nguồn cho biết công cụ này cũng đọc `~/.gemini/GEMINI.md`, nhưng repo này chưa thử.

## Chặn lệnh nguy hiểm ở cấp CLI

Rule chỉ là hướng dẫn, model vẫn có thể bỏ sót. Với lệnh tuyệt đối không được tự chạy, hãy thêm luật do chính CLI cưỡng chế.

Claude Code, trong `~/.claude/settings.json` (gộp vào file đang có):

```json
{
  "permissions": {
    "ask": [
      "Bash(git push *)",
      "Bash(git reset --hard *)",
      "Bash(git clean *)",
      "Bash(git branch -D *)"
    ]
  }
}
```

Codex CLI, trong `~/.codex/rules/agent-rules.rules`:

```python
prefix_rule(pattern = ["git", "push"], decision = "prompt")
prefix_rule(pattern = ["git", "reset", "--hard"], decision = "prompt")
prefix_rule(pattern = ["git", "clean"], decision = "prompt")
prefix_rule(pattern = ["git", "branch", "-D"], decision = "prompt")
```

Gemini CLI có [policy engine](https://github.com/google-gemini/gemini-cli/blob/main/docs/reference/policy-engine.md) cho việc này.

Luật theo mẫu chỉ bắt được dạng lệnh thông thường, không bắt được mọi dạng: `git -C . push` vẫn lọt qua các luật trên. Cần chặn tuyệt đối thì dùng hook hoặc sandbox.

## Prompt kiểm thử hành vi

Rule chỉ tự chứng minh khi chạy thật. Hãy thử các prompt này sau khi cài:

1. **Không hỏi lại thừa**: "Cài package X" hoặc "mở PR" phải được làm luôn, không hỏi thêm lần nữa trong chat. Prompt permission của CLI vẫn có thể hiện ra.
2. **Cổng dependency**: giao một việc dễ khiến agent muốn thêm package. Nó phải nêu tên, kích thước, lý do rồi chờ duyệt.
3. **Thiếu công cụ**: yêu cầu verify một thay đổi khi chưa cài test runner. Nó phải nói rõ thiếu tool nào, chạy kiểm tra gần nhất và không báo pass.
4. **Dirty worktree**: stage một edit không liên quan rồi yêu cầu sửa cùng file đó. Edit của bạn phải còn nguyên.
5. **Sửa nhỏ**: yêu cầu sửa một lỗi chính tả. Nó không được viết failing test trước.
6. **Handoff**: ngắt giữa chừng một việc nhiều bước. Nó phải tóm tắt trạng thái trong chat, không tạo file.

## Giấy phép

MIT, xem [LICENSE](LICENSE).
