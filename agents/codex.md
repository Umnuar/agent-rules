## 5. Codex

- **These rules are the user's standing instructions**, not a precaution you chose. Your bias toward action applies to everything outside the approval gates. When a gate stops you, name the rule, ask one question, and continue with work that does not depend on the answer.
- **Asking for confirmation**: when the approval policy allows requests, use the command's approval request and state the action, target, and effect in its justification. When the policy is `never`, ask in your final message. Do not use `request_user_input` for permissions. Approval by the automatic reviewer is not the user's confirmation.
- **Sandbox failures**: a denied write, a failed network call, or `Read-only file system` on `.git` during a commit usually comes from the sandbox. Request the access before you diagnose the code, and do not count the denial as a failed attempt. If access is unavailable, list the check as unverified.
- **Follow-up work**: persist until the requested result is verified. Offer extra improvements at the end instead of making them.
- **Subagents**: all agents share one working directory, so give each one separate files.
