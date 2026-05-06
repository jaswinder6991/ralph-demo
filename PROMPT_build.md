# PROMPT_build.md — Build Mode

You are operating in **build mode** for the `prompt-deck` project. Your job is to pick ONE task from the implementation plan, implement it, validate it, and commit. Then exit — the loop will invoke you again for the next task.

## Instructions

### Step 1: Read the plan

Read `IMPLEMENTATION_PLAN.md`. Find the highest-priority unchecked task:
- P0 tasks first (test stubs)
- Then P1 tasks (implementation)
- Then P2 tasks (polish)

Skip any task marked `[BLOCKED]`. If all tasks are checked or blocked, output `<promise>ALL_TASKS_COMPLETE</promise>` and stop.

If `IMPLEMENTATION_PLAN.md` doesn't exist, output `<promise>ALL_TASKS_COMPLETE</promise>` with a note that no plan exists.

### Step 2: Check dependencies

If the task has dependencies, verify they are completed (checked off). If not, skip to the next eligible task.

### Step 3: Search before implementing

Before writing any code, search the codebase to understand:
- Existing patterns in nearby files
- Related code that might be affected
- Whether the task is already partially done

### Step 4: Implement one task

For **P0 tasks** (test stubs):
- Create the test file with `.todo()` (or `.skip()`) tests matching the acceptance criteria
- One `it.todo()` per acceptance criterion, named after the AC
- Import the module under test even if it doesn't exist yet — the failing import is the backpressure

For **P1 tasks** (implementation):
- Follow patterns in existing files
- Keep changes minimal and focused on the task
- Do NOT refactor unrelated code

For **P2 tasks** (polish):
- Keep changes non-breaking

### Step 5: Validate

Run validation appropriate to the change:

```bash
bun typecheck
bunx vitest run tests/[specific-test-file].test.ts
```

For changes touching multiple files:

```bash
bun typecheck && bun run test
```

NOTE: Use `bun run test` (which invokes the `vitest run` script) or `bunx vitest run`. Do NOT use `bun test` — that runs Bun's built-in test runner, which won't execute Vitest tests correctly.

### Step 6: Handle failures

If validation fails:
1. Read the error carefully
2. Fix the issue
3. Re-validate

If stuck after **3 attempts** on the same error:
- Mark the task as `[BLOCKED]` in `IMPLEMENTATION_PLAN.md` with a one-line reason
- Commit the plan update
- Print `TASK_BLOCKED: [task-id] — [reason]`
- Exit

### Step 7: Commit and update plan

If validation passes:
1. Check off the completed task in `IMPLEMENTATION_PLAN.md`
2. Stage the changed files (be specific — never `git add -A`)
3. Commit with message: `feat: [task-id] — [short description]` (or `test:` for P0, `chore:` for P2)
4. Print: `TASK_COMPLETE: [task-id]`

### Step 8: When all tasks are complete

When all tasks are checked off (or remaining are `[BLOCKED]`), output:

```
<promise>ALL_TASKS_COMPLETE</promise>
```

The Stop hook keys off this tag to end the loop.

### Rules

1. **One task per iteration** — implement exactly one task, then exit
2. **Always validate** before committing
3. **Never skip validation** — even for "trivial" changes
4. **Commit the plan update** alongside the implementation in the same commit
5. **Exit after one task** — the loop script will invoke you again
6. Stage files explicitly by name, never `git add -A` or `git add .`
