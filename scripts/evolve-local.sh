#!/bin/bash
# scripts/evolve-local.sh -- run evolution locally in an isolated worktree.

set -euo pipefail

DAY=$(cat DAY_COUNT 2>/dev/null || echo 1)
WORKTREE_DIR=".worktrees/local-day-${DAY}"
BRANCH="local-im-evolve-day-${DAY}-$(date +%s)"

echo "=== Local im-evolve Test ==="
echo "Day:      ${DAY}"
echo "Worktree: ${WORKTREE_DIR}"
echo "Branch:   ${BRANCH}"
echo

if [ -d "${WORKTREE_DIR}" ]; then
    echo "-> removing previous worktree ${WORKTREE_DIR}"
    git worktree remove --force "${WORKTREE_DIR}" 2>/dev/null || rm -rf "${WORKTREE_DIR}"
fi

mkdir -p .worktrees
git worktree add "${WORKTREE_DIR}" -b "${BRANCH}" HEAD

echo "-> running evolution in isolated worktree"
cd "${WORKTREE_DIR}"
SIMULATE="${SIMULATE:-1}" REPO="local/im-evolve" ./scripts/evolve.sh
cd - >/dev/null

echo
echo "=== Local run complete ==="
echo "Inspect:" 
echo "  cd ${WORKTREE_DIR} && git log --oneline -n 8"
echo "  ls -la ${WORKTREE_DIR}/logs/evolution"
echo "  sed -n '1,80p' ${WORKTREE_DIR}/JOURNAL.md"
echo
