# 002 — List available templates

Show every template in `prompts/` along with the variables it expects.

Example:
```bash
prompt-deck list
```

Output (format may vary, content must not):
```
welcome      vars: name, product, trial_end
code-review  vars: language, focus_areas, diff
```

## Acceptance criteria

- AC-1: `list` prints one line per `.md` file in `prompts/`, with the basename (no extension)
- AC-2: Each line includes the unique `{{variable}}` names found in that template, in the order they first appear
- AC-3: If `prompts/` is empty or missing, print "No templates found" to stdout and exit 0
