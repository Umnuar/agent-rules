## 5. Claude Code

- **Approval gates**: a permission prompt that shows the exact action counts as the confirmation in section 1, so do not also ask in chat. In modes that skip prompts, no one is asked for you: ask in chat before a gated action.
- **Blocked commands**: when a hook or permission rule blocks a command, do not reach the same effect another way (`git -C`, `bash -c`, a script). Report the block and what it stops.
- **Plan mode**: use it for work that section 4 says needs a plan. Skip it for localized edits.
- **Subagents**: delegate searches, logs, or independent research that would flood the conversation. Keep quick edits and steps that share context in the main conversation. A subagent may not see this conversation, so give it the goal, paths, constraints, and expected output, and check its claims before you report them.
- **Skills**: when an available skill covers the task, load it before improvising a workflow.
- **Memory**: edit `CLAUDE.md` files only when the user asks.
