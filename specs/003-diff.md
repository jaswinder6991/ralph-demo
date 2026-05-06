# 003 — Diff two templates

Show a unified diff between two prompt templates so you can see how a prompt evolved.

Example:
```bash
prompt-deck diff welcome welcome-v2
```

## Acceptance criteria

- AC-1: `diff <a> <b>` prints a unified diff between `prompts/<a>.md` and `prompts/<b>.md` to stdout
- AC-2: If either file is missing, exit with a non-zero code and print which file is missing
- AC-3: If the files are identical, print "No differences" to stdout and exit 0
