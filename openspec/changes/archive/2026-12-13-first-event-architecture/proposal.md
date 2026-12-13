# Proposal: first event-driven architecture

## In plain words

When the user solves a Sudoku by hand, a change in one cell ("this cell lost its 7") makes them re-check only the cells and groups affected by that change. We want the solver to work the same way, but with no Sudoku knowledge built in: **cells** are small independent programs that know their own candidates. An **addresser** labels each **order** with the cells it applies to and sends the wave to every cell. Each cell answers once with an **announcement**: whether it changed, and its current state. A **receiver** waits for every answer and rebuilds the grid, and an **interpreter** applies the rules (row, column, block) to that grid to produce the next orders. This repeats in **waves** until no order is produced (calm), the grid becomes invalid, or the puzzle is solved. When nothing changes and the puzzle is not solved, the solver **tries** a digit on a copy of the cells and goes back if that leads to a dead end.

## Why

The first architecture study (`docs/architecture-study.md`) was written in Claude's vocabulary and went too fast. This change records a first architecture built from the user's own words and decisions, taken during an exploration session on 2026-12-11. It was then checked against the CSP literature (`docs/csp-literature-review.md`) and revised with the user on the same day. It is the basis for the next steps: specs, then a first implementation.

## What Changes

- Record a first architecture made of five parts, in the user's vocabulary: **cell**, **addresser**, **receiver**, **interpreter**, and the **tree of attempts**, plus a **history** that runs beside the solver.
  - *Cell*: one unknown of the puzzle. In Sudoku, one square of the grid, e.g. cell 3.4 with candidates {2, 7, 9}.
  - *Candidate*: a value still possible for a cell, e.g. 7.
  - *Order*: a message sent **to** a cell. There are two kinds: "remove {7}" (these candidates are impossible) and "keep only {7}" (these are the only possible candidates). Both take a list of candidates.
  - *Announcement*: a message sent **by** a cell, once per wave: whether it has changed, and its complete state ("changed, candidates {4, 9}", "not changed, solved with 7").
  - *Wave*: one round where the labelled orders go out to every cell, every cell answers, the receiver rebuilds the grid, and the interpreter produces the next orders.
  - *Addresser* (the user's word: "adresseur"): adds to each order the list of cells it applies to. Formerly called "dispatcher". It is a calculation that each branch runs; only the index is shared.
  - *Interpreter*: applies the rules to the grid and returns the next orders, or a verdict (invalid, solved). It is a calculation that each branch runs; only the rules are shared.
  - *Grid*: a picture of all cells' states at the end of a wave, rebuilt by the receiver and not kept. The cells remain the truth.
  - *Branch*: one hypothesis being tested ("cell 5.5 is 7"), on its own copy of the cells, with its own waves.
  - *Tree of attempts*: one process for the whole solve. When the waves reach calm without a solution, it tries a value on a copy of the cells. It keeps a notebook of the branches, stops the ones it drops, and gives the final answer (design D11–D13).
  - *History*: a separate service that records each grid with its branch and wave number. The solver never reads from it.
  - *Rule*: a law linking several cells, kept outside the cells. In Sudoku, "row 3 cannot hold the same digit twice".
  - *Entrance check*: a calculation run once, before anything starts, that rejects a malformed problem (e.g. a rule naming cell 10.3) with the answer "model error" (design D15).
- Record the decisions and the options that were set aside, with reasons (in `design.md`).
- Build a first implementation in Elixir that follows these decisions and the specs, task by task (`tasks.md`). Decided by the user on 2026-12-13: the code belongs to this change, not to a separate one.
- **Correction to existing documents**: the technical brief and `CLAUDE.md` say cells should *not* be separate processes by default. The user decided the opposite: **cells are separate processes**. Updating those documents is out of scope for this change and will be done in a separate step.

## Capabilities

### New Capabilities

Spec files are not written in this change's first step. They will follow once the user validates this proposal and the design.

- `wave-propagation`: how one change spreads through the cells in waves (addresser, cells, receiver, interpreter) until calm, invalid or solved.
- `attempt-search`: how the solver tries a value when waves reach calm without a solution, how it drops a branch that turns invalid, and how the solve ends: solution, no solution, limit reached or interrupted. A malformed problem is rejected earlier, as a model error, by the entrance check.

### Modified Capabilities

None. No specs exist yet.

## Out of scope

- The literature review itself, which lives in `docs/csp-literature-review.md`.
- Fixing the brief and `CLAUDE.md` on "cells are processes" (a separate step).
- Performance, memory use and benchmarks. The user explicitly set memory aside for now.
- Differential tests between two engines (technical brief), since only one engine is built here.
- Other puzzles than Sudoku, although the cells and the addresser must not know Sudoku.

## Impact

- No code exists yet, so nothing breaks.
- Sets the vocabulary used by future specs (`openspec/specs/`) and by the first Elixir implementation.
- [Deduction] Choosing cells as processes and "copy to try" means that each attempt will create a new set of cell processes. This will matter for the implementation plan and for later benchmarks. Dropping a branch means stopping its cells: the tree of attempts stops the branch's receiver, and its cells stop with it (design D11).
