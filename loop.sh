#!/usr/bin/env bash
set -euo pipefail

# Ralph Wiggum Loop — convenience wrapper for prompt-deck
#
# Drives Claude Code through plan-then-build iterations using the ralph-wiggum
# plugin (Stop hook + <promise> completion tags).
#
# Usage:
#   ./loop.sh plan              — generate IMPLEMENTATION_PLAN.md from specs/
#   ./loop.sh build [N]         — run build loop, default 25 iterations
#   ./loop.sh plan --yolo       — same, but skip ALL permission prompts
#   ./loop.sh build --yolo 10   — same, 10 iterations, no prompts (sandbox only!)

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
PLAN_FILE="$REPO_ROOT/IMPLEMENTATION_PLAN.md"
PROMPT_PLAN="$REPO_ROOT/PROMPT_plan.md"
PROMPT_BUILD="$REPO_ROOT/PROMPT_build.md"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()     { echo -e "${BLUE}[loop]${NC} $1"; }
warn()    { echo -e "${YELLOW}[loop]${NC} $1"; }
error()   { echo -e "${RED}[loop]${NC} $1"; }
success() { echo -e "${GREEN}[loop]${NC} $1"; }

check_claude() {
    if ! command -v claude &>/dev/null; then
        error "'claude' CLI not found. Install Claude Code first: https://claude.com/claude-code"
        exit 1
    fi
}

run_plan() {
    local skip_perms="${1:-false}"
    check_claude

    local specs_count
    specs_count=$(find "$REPO_ROOT/specs" -maxdepth 1 -name '*.md' ! -name 'README.md' | wc -l | tr -d ' ')
    if [[ "$specs_count" -eq 0 ]]; then
        warn "No spec files found in specs/ (only README.md). Add a spec first."
        exit 1
    fi

    log "Planning mode — $specs_count spec(s) found"

    local perms_flag=""
    if [[ "$skip_perms" == "true" ]]; then
        perms_flag="--dangerously-skip-permissions"
        warn "Running with --dangerously-skip-permissions"
    fi

    local prompt_plan
    prompt_plan="$(cat "$PROMPT_PLAN")"
    claude $perms_flag --prompt "/ralph-loop $prompt_plan --completion-promise 'PLANNING_COMPLETE' --max-iterations 5"

    if [[ -f "$PLAN_FILE" ]]; then
        success "Planning complete. See IMPLEMENTATION_PLAN.md"
    else
        error "Planning finished but IMPLEMENTATION_PLAN.md was not created."
        exit 1
    fi
}

run_build() {
    local max_iterations="${1:-25}"
    local skip_perms="${2:-false}"
    check_claude

    if [[ ! -f "$PLAN_FILE" ]]; then
        error "No IMPLEMENTATION_PLAN.md found. Run './loop.sh plan' first."
        exit 1
    fi

    log "Build loop — max $max_iterations iterations"
    log "Branch: $(git -C "$REPO_ROOT" branch --show-current)"

    local perms_flag=""
    if [[ "$skip_perms" == "true" ]]; then
        perms_flag="--dangerously-skip-permissions"
        warn "Running with --dangerously-skip-permissions"
    fi

    local prompt_build
    prompt_build="$(cat "$PROMPT_BUILD")"
    claude $perms_flag --prompt "/ralph-loop $prompt_build --completion-promise 'ALL_TASKS_COMPLETE' --max-iterations $max_iterations"
}

usage() {
    cat <<EOF
Usage: ./loop.sh <command> [options]

Commands:
  plan              Generate IMPLEMENTATION_PLAN.md from specs/
  build [N]         Build loop (default: 25 iterations)

Options:
  --yolo            Skip ALL permission prompts (use in sandboxed environments only!)

Examples:
  ./loop.sh plan                    # Plan, requires permission approval
  ./loop.sh build                   # Build loop, 25 iterations
  ./loop.sh plan --yolo             # Plan, no permission prompts
  ./loop.sh build --yolo 10         # Build, 10 iterations, no prompts
EOF
}

MODE="${1:-}"
shift || true

YOLO=false
MAX_ITER=""
for arg in "$@"; do
    case "$arg" in
        --yolo) YOLO=true ;;
        *)
            if [[ ! "$arg" =~ ^[0-9]+$ ]]; then
                error "Invalid argument: '$arg' (expected a number for max iterations)"
                exit 1
            fi
            MAX_ITER="$arg"
            ;;
    esac
done

case "$MODE" in
    plan)            run_plan "$YOLO" ;;
    build)           run_build "${MAX_ITER:-25}" "$YOLO" ;;
    -h|--help|help)  usage ;;
    *)               error "Unknown command: ${MODE:-}"; usage; exit 1 ;;
esac
