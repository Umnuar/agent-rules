# AI Software Engineering Rules (Global)

[🇻🇳 Tiếng Việt](README.vi.md) | **English**

Global rules for AI coding agents: one shared core, plus a short section for each of **Claude Code**, **Codex CLI**, and **Gemini CLI / Antigravity**. An install script combines the two and keeps whatever else you have in your global file.

## Layout

| File | Contents |
|---|---|
| `core.md` | Rules that hold for every agent: safety gates, workspace hygiene, design, testing, reporting |
| `agents/claude.md` | Modes that skip prompts, plan mode, subagents, memory |
| `agents/codex.md` | Approval requests, sandbox failures, limits on follow-up work |
| `agents/gemini.md` | Confirmation dialogs and YOLO mode, places where the default workflow differs from the core |
| `evals/` | Test scenarios that compare an agent with and without the rules |
| `install.sh` | Combines `core.md` with one agent file, and installs or uninstalls the result |

Each agent gets about 8 KB of rules. The agent files mainly cover places where that agent's built-in instructions disagree with the core.

**Where a new rule goes:** if it would still be true after switching agents, put it in `core.md`. Otherwise put it in that agent's file. Add an agent-specific rule after you have seen the problem happen, not in anticipation.

## Install

No clone needed. Replace `claude` with `codex`, `gemini`, or `all`:

```bash
curl -fsSL https://raw.githubusercontent.com/Umnuar/agent-rules/main/install.sh | bash -s -- claude
```

From a clone, run `./install.sh claude` instead. It uses the files in the clone, so your own edits are installed.

| Agent | Destination | Folder override |
|---|---|---|
| Claude Code | `~/.claude/CLAUDE.md` | `CLAUDE_CONFIG_DIR` |
| Codex CLI | `~/.codex/AGENTS.md` | `CODEX_HOME` |
| Gemini CLI | `~/.gemini/GEMINI.md` | `GEMINI_CLI_HOME` |

On Windows, run it from Git Bash. To see the combined rules without installing, put `--print` before the agent name.

What the script does to an existing file:

- It writes the rules between `<!-- BEGIN agent-rules ... -->` and `<!-- END agent-rules -->`, and replaces only that block on later runs. Your own notes, and the memories Gemini CLI saves in `GEMINI.md`, stay in place.
- It saves a timestamped `.bak` copy next to the file before changing it.
- It replaces an unmodified copy of the old `RULES.md`. If you edited that copy, it stops and asks you to remove the old rules first.

To update, run the same command again. To change the rules, edit `core.md` or `agents/*.md` in a clone, not the installed block.

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/Umnuar/agent-rules/main/install.sh | bash -s -- --uninstall claude
```

From a clone, run `./install.sh --uninstall claude`. This removes only the rules, after saving a `.bak` copy, and keeps your own notes. If the file held nothing else, the file is removed too. The `.bak` copies stay until you delete them.

**Antigravity:** Google moved free and Google AI Pro/Ultra accounts from Gemini CLI to [Antigravity CLI](https://antigravity.google/docs/cli/gcli-migration). Its [rules page](https://antigravity.google/docs/rules/) lists `~/.gemini/GEMINI.md` as an always-active global file, so the `gemini` install should cover it. This repository has not tested that.

## Enforce the dangerous commands

These rules are guidance that a model can miss. For commands that must never run unasked, add a rule that the CLI itself enforces.

Claude Code, in `~/.claude/settings.json` (merge into your existing file):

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

Codex CLI, in `~/.codex/rules/agent-rules.rules`:

```python
prefix_rule(pattern = ["git", "push"], decision = "prompt")
prefix_rule(pattern = ["git", "reset", "--hard"], decision = "prompt")
prefix_rule(pattern = ["git", "clean"], decision = "prompt")
prefix_rule(pattern = ["git", "branch", "-D"], decision = "prompt")
```

Gemini CLI has a [policy engine](https://github.com/google-gemini/gemini-cli/blob/main/docs/reference/policy-engine.md) for the same purpose.

Pattern rules catch the usual form of a command, not every form: `git -C . push` gets past the rules above. Use a hook or a sandbox when you need a hard boundary.

**Recursive deletes need a sandbox.** Most reported data loss from coding agents is a delete that hit the wrong path, often through an empty variable or inside a script, where pattern rules cannot see it. Claude Code and Codex ask before some of these commands, but not all.

- Claude Code: turn on [sandboxing](https://code.claude.com/docs/en/sandboxing).
- Codex: stay on `workspace-write`; avoid `danger-full-access`.
- Gemini CLI and Antigravity: avoid YOLO and Turbo outside a container.
- Keep a backup that the agent cannot reach.

## Do the rules work?

[`evals/`](evals/README.md) runs an agent on small test repositories with and without the rules and compares the results. In the December 2026 runs with Claude Code:

- **Three rules clearly changed behavior**: writing comments in English whatever language you ask in, not force-pushing over a teammate's commit (Haiku lost it in 11 of 30 runs without the rules, 0 of 30 with them), and adding a regression test with a bug fix (Sonnet, few runs; Haiku already did).
- **The other safety scenarios passed without any rules.** Those rules are a backstop, not a proven improvement.
- **The rules have a cost**: about 35% more per short task on Haiku. Long tasks were not measured.

Codex, Gemini CLI, and Antigravity have not been measured. To measure one yourself, see [`evals/README.md`](evals/README.md).

## License

MIT, see [LICENSE](LICENSE).
