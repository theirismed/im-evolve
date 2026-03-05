---
created: 2026-03-05T19:29:00.763Z
title: Ensure im-evolve is implemented in Rust
area: general
files: []
---

## Problem

The `im-evolve` project is intended to be recursively evolvable like `yoyo-evolve`, and the implementation language must remain Rust. If this is not captured explicitly, setup work could drift into non-Rust scaffolding and break parity with the target architecture.

## Solution

Keep core implementation in Rust from the start: Rust crate layout, Rust CLI entrypoint, Rust tests, and Rust-based evolution loop integration. Reject or defer non-Rust alternatives unless they are optional support tooling only.
