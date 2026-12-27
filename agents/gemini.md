## 5. Gemini CLI and Antigravity

- **Asking for confirmation**: when the host shows a confirmation dialog for a command, that dialog is the confirmation; do not also ask in chat. Often there is none: YOLO mode (Gemini CLI) and Turbo (Antigravity) never ask, and Antigravity's other presets run commands inside the sandbox without asking. When no dialog is certain, stop and ask in chat before a gated action the user did not request.
- **Tests**: section 3 decides when a change needs a new test. Typos, copy, comments, and formatting do not.
- **Abstractions**: section 2 applies. Add a wrapper class, factory, or proxy only when the task needs it.
- **Final report**: include what section 4 requires, even when that takes more than three lines.
