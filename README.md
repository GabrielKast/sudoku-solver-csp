# sudoku-solver-csp

A generic, event-driven constraint solver written in Elixir, with 9x9 Sudoku as its first model.

- `apps/csp`: the generic engine. It knows nothing about Sudoku.
- `apps/sudoku`: the Sudoku model, described with the engine's words. It depends on `csp`; never the reverse.

Behaviour specs: `openspec/specs/`. Design and plan of the first engine: `openspec/changes/archive/2026-12-13-first-event-architecture/`.

```sh
mix test
```
