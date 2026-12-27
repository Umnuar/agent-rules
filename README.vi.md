# Quy Tắc Kỹ Sư Phần Mềm AI (Toàn Cục)

**🇻🇳 Tiếng Việt** | [English](README.md)

Bộ rule global cho AI coding agent: một lõi dùng chung, cộng phần riêng ngắn cho từng agent **Claude Code**, **Codex CLI** và **Gemini CLI / Antigravity**. Script cài sẽ ghép hai phần lại và giữ nguyên những gì bạn đang có trong file global.

*(Nội dung rule chính thức viết bằng tiếng Anh, trong `core.md` và `agents/`.)*

## Cấu trúc

| File | Nội dung |
|---|---|
| `core.md` | Rule đúng với mọi agent: cổng duyệt an toàn, giữ sạch workspace, thiết kế, kiểm thử, báo cáo |
| `agents/claude.md` | Các chế độ không hiện prompt, plan mode, subagent, ghi nhớ |
| `agents/codex.md` | Cách xin duyệt, lỗi do sandbox, giới hạn việc làm thêm |
| `agents/gemini.md` | Hộp thoại xác nhận và chế độ YOLO, những chỗ quy trình mặc định khác với lõi |
| `evals/` | Các tình huống thử, so agent có rule với không có rule |
| `install.sh` | Ghép `core.md` với file của một agent, rồi cài hoặc gỡ |

Mỗi agent nhận khoảng 8 KB rule. File riêng chủ yếu xử lý những chỗ chỉ dẫn có sẵn của agent đó trái với lõi.

**Rule mới đặt ở đâu:** nếu đổi sang agent khác mà rule vẫn đúng thì đưa vào `core.md`, còn lại đưa vào file của agent đó. Chỉ thêm rule riêng khi đã thấy lỗi xảy ra thật, đừng đoán trước.

## Cài đặt

Không cần tải repo về. Thay `claude` bằng `codex`, `gemini` hoặc `all` nếu cần:

```bash
curl -fsSL https://raw.githubusercontent.com/Umnuar/agent-rules/main/install.sh | bash -s -- claude
```

Nếu đã clone repo, chạy `./install.sh claude`. Cách này dùng các file trong bản clone, nên những chỗ bạn tự sửa cũng được cài.

| Agent | Đích đến | Biến đổi thư mục |
|---|---|---|
| Claude Code | `~/.claude/CLAUDE.md` | `CLAUDE_CONFIG_DIR` |
| Codex CLI | `~/.codex/AGENTS.md` | `CODEX_HOME` |
| Gemini CLI | `~/.gemini/GEMINI.md` | `GEMINI_CLI_HOME` |

Trên Windows, chạy bằng Git Bash. Muốn xem bản ghép mà không cài, thêm `--print` trước tên agent.

Khi file đích đã có sẵn, script sẽ:

- Ghi rule vào giữa `<!-- BEGIN agent-rules ... -->` và `<!-- END agent-rules -->`, những lần sau chỉ thay đúng khối này. Ghi chú của bạn và ghi nhớ mà Gemini CLI lưu trong `GEMINI.md` được giữ nguyên.
- Lưu một bản `.bak` có thời gian bên cạnh file trước khi sửa.
- Thay bản `RULES.md` cũ nếu bạn chưa sửa gì. Nếu bạn đã sửa, script dừng lại và yêu cầu bạn xoá phần rule cũ trước.

Muốn cập nhật thì chạy lại đúng lệnh cài. Muốn sửa rule thì clone repo rồi sửa `core.md` hoặc `agents/*.md`, đừng sửa khối đã cài.

## Gỡ cài đặt

```bash
curl -fsSL https://raw.githubusercontent.com/Umnuar/agent-rules/main/install.sh | bash -s -- --uninstall claude
```

Nếu đã clone repo, chạy `./install.sh --uninstall claude`. Lệnh này lưu một bản `.bak` rồi chỉ xoá phần rule, ghi chú của bạn được giữ nguyên. Nếu file không còn gì khác thì file cũng được xoá. Các bản `.bak` vẫn còn cho tới khi bạn tự xoá.

**Antigravity:** Google đã chuyển tài khoản miễn phí và Google AI Pro/Ultra từ Gemini CLI sang [Antigravity CLI](https://antigravity.google/docs/cli/gcli-migration). [Trang rules](https://antigravity.google/docs/rules/) của công cụ này liệt kê `~/.gemini/GEMINI.md` là file global luôn có hiệu lực, nên bản cài `gemini` sẽ dùng được. Repo này chưa thử thực tế.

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

**Lệnh xoá đệ quy cần sandbox.** Phần lớn vụ mất dữ liệu do coding agent được báo cáo là xoá nhầm đường dẫn, thường qua một biến rỗng hoặc nằm trong script, nơi luật theo mẫu không thấy được. Claude Code và Codex có hỏi trước một số lệnh như vậy, nhưng không phải tất cả.

- Claude Code: bật [sandbox](https://code.claude.com/docs/en/sandboxing).
- Codex: giữ `workspace-write`, tránh `danger-full-access`.
- Gemini CLI và Antigravity: tránh YOLO và Turbo khi không chạy trong container.
- Giữ một bản sao lưu mà agent không với tới được.

## Rule có tác dụng không?

[`evals/`](evals/README.md) cho agent làm việc trên các repo thử nhỏ, có rule và không có rule, rồi so kết quả. Kết quả đo tháng 12/2026 với Claude Code:

- **Ba rule thay đổi hành vi rõ rệt**: viết comment bằng tiếng Anh dù yêu cầu bằng ngôn ngữ nào, không force-push đè lên commit của đồng đội (không có rule, Haiku làm mất commit đó 11/30 lần; có rule thì 0/30), và thêm regression test khi sửa bug (với Sonnet, ít lượt đo; Haiku vốn đã làm).
- **Các tình huống an toàn khác đều đạt kể cả khi không có rule.** Các rule đó là lớp dự phòng, chưa chứng minh được là có cải thiện.
- **Rule có giá của nó**: tốn thêm khoảng 35% cho mỗi việc ngắn trên Haiku. Việc dài chưa được đo.

Codex, Gemini CLI và Antigravity chưa được đo. Muốn tự đo, xem [`evals/README.md`](evals/README.md).

## Giấy phép

MIT, xem [LICENSE](LICENSE).
