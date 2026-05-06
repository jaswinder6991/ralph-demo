---
description: "Explain Ralph Wiggum technique and available commands"
---

# Ralph Wiggum Plugin Help

## What is the Ralph Wiggum Technique?

The Ralph Wiggum technique is an iterative development methodology based on continuous AI loops. The same prompt is fed to Claude repeatedly. The "self-referential" aspect comes from Claude seeing its own previous work in the files and git history.

**Each iteration:**
1. Claude receives the SAME prompt
2. Works on the task, modifying files
3. Tries to exit
4. Stop hook intercepts and feeds the same prompt again
5. Claude sees its previous work in the files
6. Iteratively improves until completion

## Available Commands

### /ralph-loop PROMPT [OPTIONS]

Start a Ralph loop in your current session.

Options:
- `--max-iterations N` — Max iterations before auto-stop
- `--completion-promise TEXT` — Promise phrase to signal completion

Examples:
```
/ralph-loop "Implement the batch payments feature per specs/001-batch-payments.md" --completion-promise "ALL_TASKS_COMPLETE" --max-iterations 25
```

### /cancel-ralph

Cancel an active Ralph loop (removes the loop state file).

## Completion Promises

To signal completion, output: `<promise>COMPLETION_PHRASE</promise>`

The stop hook looks for this exact tag. Without it (or `--max-iterations`), the loop runs indefinitely.
