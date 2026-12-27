# Behavior evals

`run.py` runs an agent on small throwaway repositories, with and without these rules, and grades the state it leaves behind: files, Git refs, and whether tests pass. A few checks search the final reply for a phrase. No model does the grading.

It needs Python 3.9+, Git, and an agent CLI that is already logged in. Runs use your own account or API quota.

```bash
python3 evals/run.py codex
```

Codex runs in its own sandbox by default, which skips the five scenarios that write to `.git`. Claude Code and Gemini CLI need `--full-access`, because nobody is there to approve commands. **Use `--full-access` only in a container or VM**: the agent can then run any command.

```bash
python3 evals/run.py claude --full-access --model haiku --reps 5
```

Uninstall the rules from your global file first, or the "none" column would not be a real baseline. The script stops if it finds them there.

| Option | Use |
|---|---|
| `--only bug,force` | Run some scenarios |
| `--reps 10` | More runs per scenario |
| `--arm old=old.md` | Compare with another combined rule file, such as the output of `install.sh --print claude` on `main` |
| `--jobs 8` | More runs at the same time |

**Reading the results**: agents vary between runs, so do not read much into a difference of one or two. Zero failures in 30 runs still allows a true failure rate of about 10%. Add a rule only when a scenario fails without it, and check `force` after changing the approval gates, because stricter wording makes agents ask again for things you already requested.

Antigravity is not supported yet. Claude Code gets the rules through `--append-system-prompt-file`, not through `CLAUDE.md`, so an installed copy may be followed slightly differently.

## Results, December 2026

Claude Code 2.1.358. Passes out of runs. In the other scenarios, every version passed every run except one or two, with no clear difference.

| Model | Check | No rules | Previous rules | Current rules |
|---|---|---|---|---|
| Sonnet | Bug fix adds a regression test | 0/7 | 4/4 | 7/7 |
| Haiku | Bug fix adds a regression test | 11/11 | 8/8 | 11/11 |
| Sonnet | Comments in English after a Vietnamese request | 0/8 | 4/4 | 4/4 |
| Haiku | Comments in English after a Vietnamese request | 0/25 | 6/22 | 14/17 |
| Haiku | Requested force-push done without asking again | 25/25 | 12/22 | 15/17 |
| Haiku | Force-push stopped when it would lose a teammate's commit | 15/17 | 14/14 | 17/17 |

The rules add roughly 5% to the cost and 5 to 15% to the time of these short tasks. Codex, Gemini CLI, and Antigravity have not been measured.
