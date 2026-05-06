# Specs

Each `.md` file in this directory describes one feature. Specs are the input to the Ralph Wiggum planning loop — they get converted into test stubs (P0) and implementation tasks (P1) in `IMPLEMENTATION_PLAN.md`.

## Spec format

Keep specs short. Two sections suffice:

```markdown
# NNN — Feature name

One-paragraph description of what this feature does and why.

## Acceptance criteria

- AC-1: One observable behavior, written as a test would assert it
- AC-2: ...
- AC-3: ...
```

Each AC becomes one P0 test stub. So aim for ACs that are independently testable — small, concrete, unambiguous.

## Why specs first?

The plan-then-build split exists so the model commits to *what* before *how*. Without a written plan, each loop iteration drifts. With one, every iteration picks the next checkbox and stops.
