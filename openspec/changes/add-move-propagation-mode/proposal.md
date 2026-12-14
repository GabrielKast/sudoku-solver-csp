# Proposal: a second propagation mode, "move by move"

## In plain words

Today the solver works in **waves**: everything it can deduce from the last change is sent to the cells at once. We want a second way of working, **move by move**: the solver takes one thing that just happened ("L3C4 is 5"), sends only what follows from it ("remove the 5 from L3C4's row, column and block"), looks at the result, and then takes the next thing. The rules of Sudoku do not change, only the order in which their consequences are sent. A small switch picks one mode or the other. Both modes must solve the same 84 grids with the same answers, which shows that the way the solver works can change while everything else keeps working.

## Why

The user wants to show, in the talk and in the code, that **the implementation can change while everything else keeps working, because the rules do not change** (user decision 1). Today one wave mixes many unrelated deductions: wave 2 of `hard.json` places eight cells (L1C1 = 3, L1C5 = 5, L2C4 = 9, …) from eight different causes, and their eliminations only show up in wave 3. In the user's mental model a **move** is "one cause and its consequences": "L1C1 is 3, so remove the 3 from its row, column and block". Move mode makes each wave one such move, so the viewer, which shows one row per wave, shows one row per move, without any change to the trace format.

## What Changes

Vocabulary used below:
- **cause**: something a cell announced that may have consequences. Example: "L1C2 is 8", "L3C2 lost the 5", "L3C5 has only the 3 left".
- **move** (coup): one cause and its consequences, sent to the cells as one wave. Example: the cause "L3C4 is 5" gives the move "remove 5 in row 3, column 4 and block 2, except L3C4".
- **queue of causes**: the list of causes waiting to be turned into moves.

Changes:
- **A queue of causes just before the interpreter** (decision 2). The cells' announcements go into the queue; the interpreter turns causes into orders; the orders leave as one wave; the announcements of that wave go back into the queue. **Calm** becomes "the queue is empty".
- **Two propagation modes on the same queue** (decision 7 and the user's words "two implementations of the solver with different propagation modes"): **wave mode** takes every waiting cause at once (today's behaviour) [Hypothesis, to check]; **move mode** takes one cause per wave.
- **Atomic moves** (decision 3): when the interpreter produces "keep only {v}" with a single value, it adds in the same move "remove v in that cell's groups, except it". Generic rule, nothing about Sudoku.
- **BREAKING (cell behaviour)** **Cells no longer declare themselves solved** (decision 4). A cell left with one candidate only says so; the interpreter answers with a new order, **"fix"** ("L3C5: fix 3", plus the removals of the 3, as one move). A cell has three states: several candidates, one candidate left (not fixed yet), fixed.
- **Duplicates settled from the grid** (decision 5): on "L3C4 is 5" the interpreter sends "remove 5" only where a neighbour still has the 5; otherwise no order. It still keeps nothing between moves.
- **Givens start fixed** and the starting queue holds one cause per given (decision 6). See the design: this conflicts with one existing generic scenario, an open question for the user.
- **A switch**: `Sudoku.solve(line, propagation: :move)` (default: wave mode) and an option of `mix sudoku.solve`, so the same grid can be shown in both modes side by side in the viewer.
- **Measures**: compare both modes on the 84 test grids with the existing counters (waves, attempts) and the solve time.

Possible split, for the user to decide: this change could be cut in two: (a) the queue of causes in wave mode only, checked against today's behaviour, then cells fixed by the interpreter, atomic moves and duplicates settled from the grid (decisions 2–5); (b) move mode, the switch and the demo (decisions 6, 7). The tasks are ordered so that (a) comes first and can stand alone.

## Capabilities

### New Capabilities
- `propagation-modes`: the queue of causes, how a mode takes causes from it (all of them, or one), calm as an empty queue, the starting queue, the switch between modes, and the promise that both modes give the same answers.

### Modified Capabilities
- `wave-propagation`: a cell's three states and the new order "fix"; the interpreter fixes cells left with one candidate; elimination works from causes and only where a neighbour still has the value; "only place" adds the removals in the same move; "solved" means every cell is fixed; calm is defined by the queue.

`attempt-search` is not changed at spec level: an attempt still starts with "keep only {value}" on a copy [Deduction: the copy is taken at calm, when the queue is empty, so no cell of the copy is left in the "one candidate, not fixed" state]. Whether the attempt should send "fix" instead is an open question in the design.

## Out of scope

- New deductions (pairs, triples, "tuples"): the user mentioned them on 2026-12-14; the engine still has only elimination and "only place".
- A change to the trace format 1.3 or to the viewer.
- Running branches or moves in parallel.
- The sweep engine (re-check everything, AC-1) planned in the brief; it would be a third mode of the same kind [Deduction], not built here.
- Making move mode fast. It is expected to be slower [Hypothesis]; it is measured, not optimised.

## Impact

- Code (`apps/csp`): `CSP.CellState` (three states), `CSP.Order` (order "fix"), `CSP.Cell` (unchanged logic, new order passes through `CellState`), `CSP.Interpreter` (works from given causes; fix, atomic moves, duplicates), `CSP.Receiver` (the queue and the loop), a new place for the mode (see design), `CSP.Model.starting_states` (givens fixed), `CSP.Search` and `CSP.Solver` (pass the option), `CSP.Heuristic` ("solved" becomes "fixed").
- Code (`apps/sudoku`): `Sudoku.solve/2` option, `mix sudoku.solve` option, `Sudoku.Trace` (how "one candidate left" then "fix" shows).
- Tests: every existing test must pass in both modes; tests that name "solved with" in a cell's state will change wording where a cell now stops at "one candidate left".
- Docs: `docs/project-one-pager.md` glossary (cause, move, queue, fix), `CLAUDE.md` architecture section.
