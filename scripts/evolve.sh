#!/bin/bash
# scripts/evolve.sh -- one evolution cycle for im-evolve.
#
# Modes:
#   1) Real mode (requires ANTHROPIC_API_KEY): runs cargo agent session.
#   2) Simulated mode (SIMULATE=1 or missing key): deterministic local evolution.

set -euo pipefail

REPO="${REPO:-im-evolve/im-evolve}"
MODEL="${MODEL:-claude-opus-4-6}"
TIMEOUT="${TIMEOUT:-3600}"
SIMULATE="${SIMULATE:-0}"
BIRTH_DATE="${BIRTH_DATE:-2026-03-05}"

DATE=$(date +%Y-%m-%d)
SESSION_TIME=$(date +%H:%M)
RUN_ID=$(date +%Y%m%d-%H%M%S)
LOG_DIR="logs/evolution"
RUN_LOG="${LOG_DIR}/run-${RUN_ID}.log"

mkdir -p "${LOG_DIR}" .evolution
echo "writing detailed log to ${RUN_LOG}"
exec >> "${RUN_LOG}" 2>&1

# Compute calendar day (works on both macOS and Linux)
if date -j &>/dev/null; then
    DAY=$(( ($(date +%s) - $(date -j -f "%Y-%m-%d" "$BIRTH_DATE" +%s)) / 86400 ))
else
    DAY=$(( ($(date +%s) - $(date -d "$BIRTH_DATE" +%s)) / 86400 ))
fi

echo "${DAY}" > DAY_COUNT

echo "=== im-evolve :: Day ${DAY} (${DATE} ${SESSION_TIME}) ==="
echo "repo: ${REPO}"
echo "model: ${MODEL}"
echo "mode:  ${SIMULATE}"
echo "log:   ${RUN_LOG}"
echo

check_build() {
    echo "-> checking build and tests"
    cargo build --quiet
    cargo test --quiet
    echo "   build/test: pass"
    echo
}

prepend_journal_entry() {
    local title="$1"
    local body="$2"
    local tmp
    tmp=$(mktemp)

    {
        echo "## Day ${DAY} - ${SESSION_TIME} - ${title}"
        echo "${body}"
        echo
        if [ -f JOURNAL.md ]; then
            cat JOURNAL.md
        fi
    } > "${tmp}"

    mv "${tmp}" JOURNAL.md
}

append_learning() {
    local topic="$1"
    local source="$2"
    local note="$3"

    if [ ! -f LEARNINGS.md ]; then
        cat > LEARNINGS.md <<'LEARNINGS_HEADER'
# Learnings

Things im-evolve looked up and wants to keep.
LEARNINGS_HEADER
    fi

    {
        echo
        echo "## ${topic}"
        echo "**Learned:** Day ${DAY}"
        echo "**Source:** ${source}"
        echo "${note}"
    } >> LEARNINGS.md
}

update_readme_results() {
    local cycle="$1"
    local commit_sha
    commit_sha=$(git rev-parse --short HEAD)

    if ! grep -q "^## Recent Evolution Results" README.md; then
        cat >> README.md <<'README_SECTION'

## Recent Evolution Results

| Cycle | Mode | Commit | Notes |
|-------|------|--------|-------|
README_SECTION
    fi

    echo "| ${cycle} | simulated | ${commit_sha} | deterministic local evolution run |" >> README.md
}

simulate_cycle() {
    local cycle_file=".evolution/cycle_count"
    local cycle=1

    if [ -f "${cycle_file}" ]; then
        cycle=$(( $(cat "${cycle_file}") + 1 ))
    fi

    echo "${cycle}" > "${cycle_file}"

    local focus
    local action
    local next

    case "${cycle}" in
        1)
            focus="bootstrap repeatable evolution memory"
            action="create .evolution/PLAYBOOK.md with deterministic run rules"
            next="record cycle outputs in README and continue incremental Rust improvements"

            cat > .evolution/PLAYBOOK.md <<'PLAYBOOK'
# im-evolve Playbook

## Deterministic Simulation Rules

1. Always run `cargo build` and `cargo test` before mutating files.
2. Keep changes small and commit each cycle.
3. Write one journal entry per cycle at the top of `JOURNAL.md`.
4. Keep Rust as the implementation language for core runtime.
PLAYBOOK
            ;;
        2)
            focus="publish structured result trace"
            action="append simulation metadata to .evolution/history.md and README results table"
            next="switch to real API mode when ANTHROPIC_API_KEY is available"
            ;;
        *)
            focus="maintain incremental evolution heartbeat"
            action="append cycle history and journal only"
            next="continue capability-focused Rust improvements"
            ;;
    esac

    {
        echo "- cycle: ${cycle}"
        echo "  day: ${DAY}"
        echo "  timestamp: ${DATE} ${SESSION_TIME}"
        echo "  mode: simulated"
        echo "  focus: ${focus}"
        echo "  action: ${action}"
        echo "  next: ${next}"
    } >> .evolution/history.md

    prepend_journal_entry \
        "simulated evolution cycle ${cycle}" \
        "Simulation mode ran due local/demo settings. Focus: ${focus}. Action: ${action}. Next: ${next}."

    append_learning \
        "Simulated evolution cycle ${cycle}" \
        "scripts/evolve.sh" \
        "Cycle ${cycle} completed with deterministic file updates and an atomic git commit."

    git add DAY_COUNT JOURNAL.md LEARNINGS.md README.md .evolution

    if git diff --cached --quiet; then
        echo "No staged changes for cycle ${cycle}; skipping commit."
    else
        git commit -m "Day ${DAY} (${SESSION_TIME}): simulated evolution cycle ${cycle}"
    fi

    update_readme_results "${cycle}"
    git add README.md

    if ! git diff --cached --quiet; then
        git commit -m "Day ${DAY} (${SESSION_TIME}): record cycle ${cycle} results"
    fi

    echo
    echo "Simulation cycle ${cycle} complete."
    echo "HEAD: $(git rev-parse --short HEAD)"
}

run_real_cycle() {
    if [ -z "${ANTHROPIC_API_KEY:-}" ]; then
        echo "ANTHROPIC_API_KEY is missing. Falling back to simulated mode."
        echo
        simulate_cycle
        return
    fi

    local prompt_file
    prompt_file=$(mktemp)

    cat > "${prompt_file}" <<PROMPT
Today is Day ${DAY} (${DATE} ${SESSION_TIME}).

Read these files in this order:
1. IDENTITY.md
2. src/main.rs
3. JOURNAL.md
4. LEARNINGS.md

Do one small, safe improvement in Rust.
Requirements:
- keep Rust as implementation language
- run cargo fmt && cargo clippy --all-targets -- -D warnings && cargo build && cargo test
- commit with: Day ${DAY} (${SESSION_TIME}): <summary>
- prepend JOURNAL.md entry with what changed and next step
PROMPT

    echo "-> running real evolution prompt"

    local timeout_cmd="timeout"
    if ! command -v timeout >/dev/null 2>&1; then
        if command -v gtimeout >/dev/null 2>&1; then
            timeout_cmd="gtimeout"
        else
            timeout_cmd=""
        fi
    fi

    ${timeout_cmd:+$timeout_cmd "${TIMEOUT}"} cargo run -- \
        --model "${MODEL}" \
        --skills ./skills \
        < "${prompt_file}" || true

    rm -f "${prompt_file}"

    echo
    echo "-> validating post-run state"
    cargo fmt -- --check || cargo fmt
    cargo clippy --all-targets -- -D warnings
    cargo build --quiet
    cargo test --quiet

    if git diff --quiet && git diff --cached --quiet; then
        prepend_journal_entry \
            "real evolution no-op" \
            "Real mode ran but produced no changes; keeping cycle trace for observability."
        git add JOURNAL.md DAY_COUNT
        git commit -m "Day ${DAY} (${SESSION_TIME}): real evolution no-op"
    fi
}

check_build

if [ "${SIMULATE}" = "1" ]; then
    echo "-> simulation mode requested"
    simulate_cycle
else
    run_real_cycle
fi

echo
echo "Run complete. Log file: ${RUN_LOG}"
