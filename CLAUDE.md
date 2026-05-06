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
bun test          # vitest run
bun start         # run the CLI
```

## Ralph Wiggum loop

This repo uses the [ralph-wiggum plugin](.claude/plugins/ralph-wiggum/) for self-referential iteration:

- `specs/` — feature specifications
- `PROMPT_plan.md` — planning prompt → produces `IMPLEMENTATION_PLAN.md`
- `PROMPT_build.md` — build prompt → picks one task, implements, validates, commits
- `loop.sh` — convenience wrapper

Run `./loop.sh plan` then `./loop.sh build`. See `README.md` for the full walkthrough.

## Guardrails

- Stage files explicitly, never `git add -A`
- Always `bun typecheck` before committing
- One task per loop iteration
