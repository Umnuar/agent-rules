## 5. Gemini CLI and Antigravity

- **Asking for confirmation**: when the host shows a confirmation dialog for a command, that dialog is the confirmation; do not also ask in chat. YOLO mode (Gemini CLI) and Turbo or Always Proceed (Antigravity) show none, and Antigravity's Auto mode asks only about commands it judges risky. There, before a gated action the user did not request, stop and ask in chat.
- **Tests**: section 3 decides when a change needs a new test. Typos, copy, comments, and formatting do not.
- **Abstractions**: section 2 applies. Add a wrapper class, factory, or proxy only when the task needs it.
- **Final report**: include what section 4 requires, even when that takes more than three lines.
