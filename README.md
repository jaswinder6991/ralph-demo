# prompt-deck

A tiny CLI for rendering prompt templates with variables.

But really: this repo is a **minimum viable demo of the Ralph Wiggum loop** — a self-referential AI build pattern where Claude Code drives itself through `specs → plan → build → repeat` until a feature is done.

The CLI is the excuse. The loop is the lesson.

---

## Why "Ralph Wiggum"?

> "I'm helping!" — Ralph

The technique: a `Stop` hook fires every time Claude finishes a turn. The hook checks for a `<promise>TAG</promise>` token in the output. If the tag is missing, the hook re-injects the same prompt and the model keeps going. When the tag finally appears, the loop ends.

That's it. No agents-of-agents, no orchestration framework. One prompt. One hook. One shared state file (`IMPLEMENTATION_PLAN.md`) that both modes read and write.

Coined and packaged as a Claude Code plugin by [Daisy Hollman @ Anthropic](https://github.com/anthropics/claude-code/tree/main/plugins/ralph-wiggum).

---

## The four moving parts

```
specs/                 ← what you write
  001-render.md
  002-list.md
  003-diff.md

PROMPT_plan.md         ← prompt that turns specs into a plan
       │
       ▼
IMPLEMENTATION_PLAN.md ← shared state (committed to git!)
  - [ ] P0-001  test stub for render
  - [ ] P0-002  test stub for list
  - [ ] P1-001  implement render
  - ...
       │
       ▼
PROMPT_build.md        ← prompt that picks ONE task, implements, commits
                         (then exits — the hook re-fires it)
```

The trick is the split: planning is read-heavy and produces a checklist; building is write-heavy and processes the checklist one item at a time. Each iteration is *bounded* (one task), *durable* (committed), and *resumable* (the plan is on disk).

---

## Quickstart

Prereqs: [Bun](https://bun.sh) and [Claude Code](https://claude.com/claude-code).

### 1. Install the ralph-wiggum plugin (one-time)

The loop is implemented as a Claude Code plugin you install globally. The plugin lives in the [anthropics/claude-code](https://github.com/anthropics/claude-code) repo, which is itself a Claude Code marketplace:

```bash
# Register the repo as a marketplace (auto-named claude-code-plugins)
claude plugin marketplace add anthropics/claude-code

# Install the plugin
claude plugin install ralph-wiggum@claude-code-plugins

# Verify
claude plugin list   # should show ralph-wiggum@claude-code-plugins
```

Plugin source: [github.com/anthropics/claude-code/tree/main/plugins/ralph-wiggum](https://github.com/anthropics/claude-code/tree/main/plugins/ralph-wiggum).

### 2. Clone and install

```bash
git clone <this-repo> prompt-deck && cd prompt-deck
bun install
```

### 3. Open Claude in the project

The loop runs **inside an interactive Claude session** — `loop.sh` is just a helper that prints the slash command for you to paste.

```bash
claude
```

### 4. Run the planning loop

In another terminal:

```bash
./loop.sh plan
```

Copy the `/ralph-loop ...` line it prints, paste into your Claude session. Wait for `<promise>PLANNING_COMPLETE</promise>`, then inspect `IMPLEMENTATION_PLAN.md`.

### 5. Run the build loop

```bash
./loop.sh build           # default 25 iterations
./loop.sh build 10        # 10 iterations
```

Paste the printed command into the same Claude session.

Wait for `<promise>ALL_TASKS_COMPLETE</promise>`. Cancel mid-run any time with `/cancel-ralph` in the Claude session.

After the loop finishes:

```bash
bun run test    # vitest run — note: NOT `bun test`, which is Bun's built-in runner
bun start render welcome --var name=Alice --var product=PromptDeck --var trial_end=2026-06-01
```

---

## Anatomy of a single iteration

1. Claude reads `IMPLEMENTATION_PLAN.md`
2. Picks the highest-priority unchecked task (P0 → P1 → P2)
3. Implements it (one file, one test, one commit)
4. Runs `bun typecheck` + the relevant `vitest` file
5. Checks the box, commits both the code and the plan update together
6. Prints `TASK_COMPLETE: <id>` and tries to end the turn
7. The Stop hook (in `.claude/plugins/ralph-wiggum/`) sees no `<promise>` tag in the last assistant message → returns `{"decision": "block", "reason": <prompt>}` to Claude, which re-injects the same prompt and continues → goto 1

When every task is checked, the model emits `<promise>ALL_TASKS_COMPLETE</promise>` and the hook lets the session exit cleanly. State is kept in `.claude/ralph-loop.local.md` (gitignored) so iteration count and prompt survive across the loop.

---

## Why does this work?

Three constraints make it stable:

| Constraint | What it prevents |
|---|---|
| **Plan is committed to git** | Loss of state across iterations / context compaction |
| **One task per iteration** | Drift, scope creep, runaway sessions |
| **Test stubs come first (P0)** | "I'll write tests later" never happening |

Two helpers make it ergonomic:

- The `<promise>` tag is the *only* exit signal. No regex on natural language.
- Every commit message includes the task ID, so `git log` is a build trace.

---

## Adapting this to your repo

Install the plugin globally (see step 1 of the Quickstart), then copy these files into your project:

```
PROMPT_plan.md                  ← edit step 5 to match your stack
PROMPT_build.md                 ← edit step 5 (validation commands) to match your test runner
loop.sh                         ← edit if you need extra preflight checks (e.g. docker)
specs/                          ← write your own; one feature per file
```

Then customize:

1. **`PROMPT_build.md` → Step 5 (Validate):** swap `bun typecheck` / `vitest` for your project's commands (`pnpm test`, `cargo test`, `pytest`, whatever)
2. **`PROMPT_build.md` → Step 7 (Commit):** match your team's commit-message convention
3. **`PROMPT_plan.md` → Step 4 (Plan format):** keep the P0/P1/P2 split, change the task template to mention your file paths
4. **`CLAUDE.md`:** point Claude at your code conventions
5. **`specs/`:** write 1–3 small features to start. Don't try to spec the whole product.

### Optional preflight checks in `loop.sh`

If your tests need a database, a Docker daemon, or a service on a port, add a check at the top of `run_build` before printing the slash command. Failing fast in shell is much cheaper than realising mid-loop that Postgres isn't up:

```bash
check_docker() { docker info &>/dev/null || { error "Start Docker"; exit 1; }; }
```

---

## Pitfalls (learned the hard way)

- **Don't `git add -A`** in `PROMPT_build.md`. The model occasionally creates scratch files; let it stage by name.
- **Don't omit the `<promise>` tag** from your custom prompts — without it, the loop never ends. The hook is dumb on purpose.
- **Don't make specs too big.** A spec with 12 ACs becomes 12 P0 tasks + 12 P1 tasks. Split it.
- **Commit the plan.** It's the durable handoff between iterations. If it's gitignored, a `--compact` will lose it.
- **Watch your iteration cap.** `--max-iterations 25` is sane for ~3 specs. Triple your specs, triple your cap.

---

## What's in this repo

```
prompt-deck/
├── prompts/                        sample templates the CLI consumes
├── specs/                          3 feature specs that drive the loop
├── src/index.ts                    CLI entry (stub — the loop fills it in)
├── tests/                          (created by the loop)
├── PROMPT_plan.md                  planning prompt
├── PROMPT_build.md                 build prompt
├── loop.sh                         convenience wrapper (paste-helper)
├── CLAUDE.md                       project conventions
└── README.md                       you are here
```

The ralph-wiggum plugin itself is installed globally via `claude plugin install`, not vendored in this repo.

---

## Credits

- Ralph Wiggum technique & plugin: [Daisy Hollman @ Anthropic](https://github.com/anthropics/claude-code/tree/main/plugins/ralph-wiggum)
- This demo was ported from a production setup in a payments monorepo where the loop has shipped real features end-to-end

Built with [Claude Code](https://claude.com/claude-code).
