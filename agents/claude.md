## 5. Claude Code

- **Asking for confirmation**: accept-edits, auto, and bypass modes run many commands without a prompt, and the auto-mode classifier is not the user. Before a gated action the user did not request, ask with `AskUserQuestion` and name the action and target; do not count on a permission prompt appearing.
- **Plan mode**: use it for work that section 4 says needs a plan. Skip it for localized edits.
- **Subagents**: delegate searches, logs, and independent research that would flood the conversation. Keep quick edits and steps that share context here.
- **Memory**: "remember this" goes to auto memory. Edit a `CLAUDE.md` file only when the user names it.
