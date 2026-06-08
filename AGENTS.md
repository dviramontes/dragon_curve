# AGENTS.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Project purpose
This project is about drawing the Dragon Curve fractal.

## Repository shape
- This repo is currently a minimal Odin app with one tracked source file: `main.odin`.
- `Makefile` is the canonical task runner for local development.
- `base/`, `core/`, and `examples/` are present locally but ignored by git in this repo (`.gitignore`) and should be treated as language/toolchain references, not project-owned app code.
- `code/`, `base/`, and `example/` are reference/example sources that can be consulted when building Odin programs.

## Common commands
Run all commands from the repository root.

- Build executable:
  - `make build`
  - Direct Odin equivalent: `odin build main.odin -file -out:dragon_curve`
- Run executable:
  - `make run`
- Format source:
  - `make fmt`
  - Current formatter target is `main.odin` (`odinfmt -w main.odin`).
- Clean build artifact:
  - `make clean`

## Test and validation commands
- Run tests for the current file/package:
  - `odin test main.odin -file`
  - Current output is expected to be `No tests to run.` until `@(test)` procedures are added.
- Type-check without building a binary:
  - `odin check main.odin -file`
- Run stricter static checks when needed:
  - `odin check main.odin -file -vet -strict-style`

## High-level architecture
- `main.odin` defines package `dragoncurve` and the program entrypoint `main :: proc()`.
- Runtime behavior is currently centralized in that entrypoint (no internal module boundaries yet).
- The only explicit dependency today is `core:fmt` for output, so future fractal-rendering logic will likely be introduced by:
  - adding dedicated procedures/types in `main.odin` first, or
  - splitting drawing/math concerns into additional Odin files in the same package once complexity grows.
