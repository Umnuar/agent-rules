## 5. Claude Code

- **Asking for confirmation**: auto, accept-edits, and bypass modes run many commands without a prompt, and the auto-mode classifier is not the user. Before a gated action the user did not request, ask with `AskUserQuestion` and name the action and target. In default mode the permission prompt is enough. If the question is denied, as in `claude -p` or `dontAsk` mode, treat it as no one to answer.
- **Plan mode**: use it for work that section 4 says needs a plan. Shell commands can still change files there.
- **Memory**: edit a `CLAUDE.md` file only when the user names it. Other things to remember go to auto memory.
