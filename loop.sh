#!/usr/bin/env bash
set -euo pipefail

# Ralph Wiggum Loop — convenience helper for prompt-deck
#
# The Ralph Wiggum loop runs INSIDE an interactive Claude Code session.
# This script doesn't launch Claude — it prepares preconditions and prints
# the slash command for you to paste into your `claude` session.
#
# Workflow:
#   cd prompt-deck
#   claude                    # open Claude Code in this directory
#   ./loop.sh plan            # in another terminal — prints the command to paste
#   # paste it into the claude session, then hit enter
#
# When the loop finishes, you'll see <promise>PLANNING_COMPLETE</promise>
# (or ALL_TASKS_COMPLETE for the build phase) and the session returns control.
#
# Usage:
#   ./loop.sh plan                       — print the planning slash command
#   ./loop.sh build [N]                  — print the build slash command (default 25 iterations)

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
PLAN_FILE="$REPO_ROOT/IMPLEMENTATION_PLAN.md"
PROMPT_PLAN="$REPO_ROOT/PROMPT_plan.md"
PROMPT_BUILD="$REPO_ROOT/PROMPT_build.md"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
DIM='\033[2m'
NC='\033[0m'

log()     { echo -e "${BLUE}[loop]${NC} $1"; }
warn()    { echo -e "${YELLOW}[loop]${NC} $1"; }
error()   { echo -e "${RED}[loop]${NC} $1"; }
success() { echo -e "${GREEN}[loop]${NC} $1"; }

print_command() {
    local mode="$1"  # "plan" or "build"
    local prompt_file="$2"
    local promise="$3"
    local iters="$4"

    local prompt_text
    prompt_text="$(cat "$prompt_file")"

    echo
    success "Open Claude in this directory if you haven't:"
    echo -e "  ${DIM}cd $REPO_ROOT && claude${NC}"
    echo
    success "Then paste this into the Claude prompt and hit enter:"
    echo
    echo "/ralph-loop $prompt_text --completion-promise '$promise' --max-iterations $iters"
    echo
    log "When the loop emits <promise>$promise</promise> it will exit."
    log "To cancel mid-run, type /cancel-ralph in the same session."
}

run_plan() {
    local specs_count
    specs_count=$(find "$REPO_ROOT/specs" -maxdepth 1 -name '*.md' ! -name 'README.md' | wc -l | tr -d ' ')
    if [[ "$specs_count" -eq 0 ]]; then
        warn "No spec files found in specs/ (only README.md). Add a spec first."
        exit 1
    fi
    log "Planning mode — $specs_count spec(s) found"
    print_command plan "$PROMPT_PLAN" "PLANNING_COMPLETE" 5
}

run_build() {
    local max_iterations="${1:-25}"
    if [[ ! -f "$PLAN_FILE" ]]; then
        error "No IMPLEMENTATION_PLAN.md found. Run './loop.sh plan' first."
        exit 1
    fi
    log "Build mode — max $max_iterations iterations"
    log "Branch: $(git -C "$REPO_ROOT" branch --show-current 2>/dev/null || echo '(not a git repo)')"
    print_command build "$PROMPT_BUILD" "ALL_TASKS_COMPLETE" "$max_iterations"
}

usage() {
    cat <<EOF
Usage: ./loop.sh <command> [N]

Commands:
  plan              Print the planning slash command (paste into Claude)
  build [N]         Print the build slash command (default: 25 iterations)

This helper does NOT launch Claude. The Ralph Wiggum loop lives inside an
interactive Claude Code session — open one with \`claude\` in this directory,
then paste the command this script prints.
EOF
}

case "${1:-}" in
    plan)            run_plan ;;
    build)           run_build "${2:-25}" ;;
    -h|--help|help)  usage ;;
    *)               error "Unknown command: ${1:-}"; usage; exit 1 ;;
esac
