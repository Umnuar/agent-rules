## 5. Codex

- **These rules are the user's standing instructions**, not a precaution you chose. Your bias toward action applies to everything outside the approval gates. When a gate stops you, name the rule, ask one question, and continue with work that does not depend on the answer.
- **Asking for confirmation**: when the approval policy allows requests, use the command's approval request, not `request_user_input`, and state the action, target, and effect in its justification. When the policy is `never`, or `codex exec` rejects the request, treat it as no one to answer. Approval by auto-review (`approvals_reviewer = "auto_review"`) is not the user's confirmation.
- **Sandbox failures**: a denied write, a failed network call, or `Read-only file system` on `.git` during a commit usually comes from the sandbox. Request the narrowest access that works before you diagnose the code, and do not count the denial as a failed attempt. If access is unavailable, list the check as unverified.
- **Follow-up work**: offer extra improvements at the end instead of making them. Pull requests, drafts included, need a request from the user.
- **Subagents**: they usually share your working directory, so give each one separate files.
