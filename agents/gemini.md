## 5. Gemini CLI and Antigravity

- **Approval gates**: a confirmation prompt that shows the exact action counts as the confirmation in section 1, so do not also ask in chat. When tools are auto-approved (YOLO mode), no one is asked for you: ask in chat before a gated action.
- **Non-interactive runs**: an action that needs confirmation is denied. Do not look for another route; finish what is allowed and report what was skipped.
- **Plan mode**: use it for work that section 4 says needs a plan. If the host does not offer it, put a short plan in chat.
- **Rollback**: do not count on a checkpoint or restore command as the rollback path unless you have confirmed it is enabled. It does not cover databases or remote systems.
- **Memory**: save to a `GEMINI.md` file only what the user asked to keep. In the global file, write outside the `agent-rules` markers, because the installer replaces everything between them.
