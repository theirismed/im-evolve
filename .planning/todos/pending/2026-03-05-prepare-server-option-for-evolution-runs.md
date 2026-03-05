---
created: 2026-03-05T19:24:33.301Z
title: Prepare server option for evolution runs
area: general
files: []
---

## Problem

The `im-evolve` setup may need a server environment (network/API access, longer-running process budget, or CI-like runtime) to execute real autonomous evolution cycles reliably. This should not block current planning work, but we need a clear reminder to request server access as soon as runtime constraints appear.

## Solution

If local execution is blocked during implementation or demo runs, immediately ask the user for a server target and required access details. Then run the evolution setup there and capture two full-cycle logs/results (commits, journal updates, and script output) for verification.
