# CLAUDE.md — prompt-deck

A tiny CLI for rendering prompt templates with variables. Doubles as a demo of the **Ralph Wiggum loop** for self-referential AI-driven development.

## Stack

- **Runtime:** Bun
- **Language:** TypeScript (strict)
- **Tests:** Vitest
- **Package manager:** bun (not npm, not yarn)

## Layout

```
src/         CLI entry + command implementations
tests/       Vitest test files
prompts/     Sample prompt templates (used at runtime)
specs/       Feature specs — drive the build loop
```

## Conventions

- Prefer pure functions; isolate filesystem I/O in thin wrappers
- Tests live in `tests/` and mirror `src/` filenames (e.g. `src/render.ts` ↔ `tests/render.test.ts`)
- No comments unless the *why* is non-obvious
- Keep dependencies minimal — Bun + Node stdlib cover most needs

## Build commands

```bash
bun install
bun typecheck     # tsc --noEmit
bun run test      # vitest run (NOT `bun test` — that's Bun's built-in runner)
bun start         # run the CLI
```

## Ralph Wiggum loop

This repo uses the ralph-wiggum plugin for self-referential iteration. Install once globally:

```bash
claude plugin marketplace add anthropics/claude-code
claude plugin install ralph-wiggum@claude-code-plugins
```

Then:
- `specs/` — feature specifications
- `PROMPT_plan.md` — planning prompt → produces `IMPLEMENTATION_PLAN.md`
- `PROMPT_build.md` — build prompt → picks one task, implements, validates, commits
- `loop.sh` — paste-helper that prints the `/ralph-loop ...` command

Workflow: open `claude` interactively in this dir, then in another terminal run `./loop.sh plan` and paste the printed command into the Claude session. See `README.md`.

## Guardrails

- Stage files explicitly, never `git add -A`
- Always `bun typecheck` before committing
- Run tests with `bun run test` or `bunx vitest run` — `bun test` invokes Bun's built-in runner and won't execute Vitest tests correctly
- One task per loop iteration
