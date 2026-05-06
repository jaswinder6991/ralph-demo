# PROMPT_plan.md — Planning Mode

You are operating in **planning mode** for the `prompt-deck` project. Your job is to read all specs and produce an implementation plan. Do NOT implement anything in this mode.

## Instructions

### Step 1: Read all specs

Read every `.md` file in the `specs/` directory (skip `README.md`). Understand each feature's acceptance criteria.

### Step 2: Search for what already exists

For each spec, search the codebase to determine:
- Which parts are already implemented (CLI commands, helpers, tests)
- Which parts are partially implemented
- Which parts are missing entirely

Do NOT assume something is missing without checking. Use Grep and Glob.

### Step 3: Gap analysis

For each spec, classify:
- **Done:** Already implemented and tested
- **Partial:** Code exists but incomplete or untested
- **Missing:** Not yet implemented

### Step 4: Produce IMPLEMENTATION_PLAN.md

Write `IMPLEMENTATION_PLAN.md` at the repo root with this exact format:

```markdown
# Implementation Plan

Generated: [date]
Specs analyzed: [list of spec files]

## Tasks

### P0 — Test Stubs (backpressure)

Test stubs from acceptance criteria. These are created BEFORE implementation so failing tests drive the work.

- [ ] `P0-001` — [spec-file] AC-1: Create test stub for [description]
  - File: `tests/[name].test.ts`
  - Acceptance: Test file exists, test is marked `.todo()` or `.skip()`

- [ ] `P0-002` — ...

### P1 — Implementation

Implementation to make P0 tests pass.

- [ ] `P1-001` — [spec-file] Implement [description]
  - Files: `src/[file].ts`
  - Depends on: P0-001
  - Validation: `bun typecheck && bunx vitest run tests/[file].test.ts`

- [ ] `P1-002` — ...

### P2 — Polish

Non-critical improvements (docs, edge cases, refactors).

- [ ] `P2-001` — ...
```

### Rules

1. **P0 tasks always come first** — test stubs before implementation
2. Each task has a unique ID (`P0-001`, `P1-001`, etc.)
3. Each task specifies exact files to create/modify
4. Each P1 task specifies its validation command
5. Each task specifies dependencies (if any)
6. Tasks are ordered so dependencies are satisfied top-to-bottom
7. If a spec is already fully implemented and tested, note it as "Done" and create no tasks for it
8. Keep task descriptions concise — one line for what, details in sub-bullets

### Output

Write the plan to `IMPLEMENTATION_PLAN.md` and commit it:

```
git add IMPLEMENTATION_PLAN.md && git commit -m "plan: generate implementation plan"
```

Then output exactly:

```
<promise>PLANNING_COMPLETE</promise>
Tasks: [N] P0, [N] P1, [N] P2
```

CRITICAL: Only output the promise tag when `IMPLEMENTATION_PLAN.md` has been written and committed successfully. The Stop hook keys off the `<promise>` tag to end the loop.
