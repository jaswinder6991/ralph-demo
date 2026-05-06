# 001 — Render a prompt template

Substitute `{{variable}}` placeholders in a markdown template with values supplied on the CLI.

Example:
```bash
prompt-deck render welcome --var name=Alice --var product=PromptDeck --var trial_end=2026-06-01
```

Should output the rendered template to stdout.

## Acceptance criteria

- AC-1: `render <name>` reads `prompts/<name>.md` and substitutes every `{{key}}` with the matching `--var key=value`
- AC-2: If a referenced variable is missing from `--var`, exit with a non-zero code and print the missing key(s) to stderr
- AC-3: If `prompts/<name>.md` does not exist, exit with a non-zero code and print a clear error to stderr
