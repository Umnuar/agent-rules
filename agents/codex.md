## 5. Codex

- **Approval gates**: when the approval policy allows requests, ask through the command's approval request and name the action, target, and effect in its justification; do not also ask in chat. When the policy is `never` or access is unrestricted, no one is asked for you: ask in chat before a gated action, and in a non-interactive run skip it and report it.
- **Sandbox failures**: a denied write or a failed network call may come from the sandbox rather than the code. Request the access the command needs before you diagnose the code, and do not count the denial as a failed attempt under section 3.
- **No access available**: if the policy does not allow the request, do not work around the sandbox. Run the checks that work inside it and list the rest as unverified.
- **Smallest access**: request network or a specific path before full escalation, when the host offers that choice. Never suggest a reusable approval for a gated command.
- **Memory**: edit `AGENTS.md` files only when the user asks.
