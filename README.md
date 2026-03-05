# im-evolve

`im-evolve` is a Rust coding agent that can recursively evolve itself.

It follows a similar architecture to `yoyo-evolve`:
- Rust CLI runtime (`src/`)
- Evolution orchestrator script (`scripts/evolve.sh`)
- Skills-driven behavior (`skills/`)
- Scheduled GitHub Actions evolution (`.github/workflows/evolve.yml`)

## Quick Start

```bash
cargo run
```

## Evolution Modes

### 1. Simulated evolution (local/demo)

Use this when you want deterministic cycles without external API dependencies.

```bash
SIMULATE=1 ./scripts/evolve.sh
```

### 2. Real evolution (API-backed)

```bash
ANTHROPIC_API_KEY=sk-ant-... ./scripts/evolve.sh
```

If `ANTHROPIC_API_KEY` is missing, `scripts/evolve.sh` automatically falls back to simulation mode.

## Run Two Local Cycles

```bash
SIMULATE=1 ./scripts/evolve.sh
SIMULATE=1 ./scripts/evolve.sh
```

Artifacts you can inspect after runs:
- `JOURNAL.md` (new entries prepended)
- `.evolution/history.md` (cycle metadata)
- `logs/evolution/` (full run logs)
- `git log --oneline` (cycle commits)

## GitHub Actions

- `CI`: build/test/clippy/fmt on push and PR
- `Evolution`: scheduled evolution every 8 hours and manual dispatch

Workflow files:
- `.github/workflows/ci.yml`
- `.github/workflows/evolve.yml`

## Recent Evolution Results

| Cycle | Mode | Commit | Notes |
|-------|------|--------|-------|
| 1 | simulated | 1cf6eee | deterministic local evolution run |
| 2 | simulated | baaccea | deterministic local evolution run |
