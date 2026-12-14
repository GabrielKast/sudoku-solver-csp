# Proposal: a second propagation mode, "move by move"

## In plain words

Today the solver works in **waves**: everything it can deduce from the last change is sent to the cells at once. We want a second way of working, **move by move**: the solver takes one thing that just happened ("L3C4 is 5"), sends only what follows from it ("remove the 5 from L3C4's row, column and block"), looks at the result, and then takes the next thing. The rules of Sudoku do not change, only the order in which their consequences are sent. A small switch picks one mode or the other. Both modes must solve the same 84 grids with the same answers, which shows that the way the solver works can change while everything else keeps working.

Review of 2026-12-14 (review 1.3 of `docs/review-move-mode.md`): a cause is **what happens to a cell**, not the cell. A move is one cause and only what follows from it. The causes wait in a plain first-in, first-out queue; within a move, placements are written before eliminations, because fixing a number matters more to the reader than removing candidates.

## Why

The user wants to show, in the talk and in the code, that **the implementation can change while everything else keeps working, because the rules do not change** (user decision 1). Today one wave mixes many unrelated deductions: wave 2 of `hard.json` places eight cells (L1C1 = 3, L1C5 = 5, L2C4 = 9, …) from eight different causes, and their eliminations only show up in wave 3. In the user's mental model a **move** is "one cause and its consequences": "L1C1 is 3, so remove the 3 from its row, column and block". Move mode makes each wave one such move, so the viewer, which shows one row per wave, shows one row per move, without any change to the trace format.

The first version took "a cause is a cell, read with its current state" (design D17) and a queue with placements first. The user's review of the hard grid's trace in move mode (review 1.3) showed what that gives: at wave 31 the move of "L6C3 is 5" also carried "L4C3: keep only {1}" and the removal of the 1 in column 3, the consequence of "L6C3 lost the 1" from wave 19, twelve waves earlier, and the trace wrote these eliminations before the `assign`. The user decided (2026-12-14): "A cause is what happens to a cell"; the queue is just first in, first out; "placements first" is about the actions a move produces (design D23).

## What Changes

Vocabulary used below:
- **cause**: something that happened to a cell in a wave, as the cell announced it. Three kinds: "6.3 is 5" (one candidate left), "1.2 is fixed with 8" (a given, or a cell just fixed), "6.3 lost the 1". A cell is not a cause; one announcement can give several causes ("3.8 lost the 7", then "3.8 is 4").
- **move** (coup): one cause and only what follows from it, sent to the cells as one wave. Example: the cause "L3C4 is 5" gives the move "L3C4: fix 5" and "remove 5 in row 3, column 4 and block 2, except L3C4".
- **queue of causes**: the causes waiting to be turned into moves, first in, first out.
- **placement** and **elimination**: the two kinds of action in a move. Placements: "fix v" and "keep only {v}"; eliminations: "remove v". A move lists its placements first.

Changes:
- **A queue of causes just before the interpreter** (decision 2). What the cells announce goes into the queue; the interpreter turns causes into orders; the orders leave as one wave; what that wave did goes back into the queue. **Calm** becomes "the queue is empty".
- **A cause is an event** (user, 2026-12-14, reverses D17's first choice). Each announcement says what happened to the cell in that wave (the values it lost; whether it fell to one candidate or was fixed), so the queue holds events, without the grid being kept between waves. Each kind of cause has its own move: "6.3 is 5" gives "6.3: fix 5" and the removals of the 5; "1.2 is fixed with 8" gives the removals of the 8; "6.3 lost the 1" checks "only place" for the 1 alone, in row 6, column 3 and block 4.
- **The queue is first in, first out** (user, 2026-12-14, reverses the reading of Q1 built into the first version). **Placements before eliminations** applies to the actions of a move, for reading: the trace writes the move's placements first.
- **Two propagation modes on the same queue** (decision 7 and the user's words "two implementations of the solver with different propagation modes"): **wave mode** takes every waiting cause at once (today's behaviour) [Hypothesis, to check]; **move mode** takes one cause per wave.
- **Atomic moves** (decision 3): when the interpreter produces "keep only {v}" with a single value, it adds in the same move "remove v in that cell's groups, except it". Generic rule, nothing about Sudoku.
- **BREAKING (cell behaviour)** **Cells no longer declare themselves solved** (decision 4). A cell left with one candidate only says so; the interpreter answers with a new order, **"fix"** ("L3C5: fix 3", plus the removals of the 3, as one move). A cell has three states: several candidates, one candidate left (not fixed yet), fixed.
- **Duplicates settled from the grid** (decision 5): on "L3C4 is 5" the interpreter sends "remove 5" only where a neighbour still has the 5; otherwise no order. It still keeps nothing between moves.
- **Givens start fixed**, and the start is written as events: each given "is fixed with" its value, and each cell "lost" the values its rules state that it does not have at start (decision 6, revised by D23).
- **A switch**: `Sudoku.solve(line, propagation: :move)` (default: wave mode) and an option of `mix sudoku.solve`, so the same grid can be shown in both modes side by side in the viewer.
- **Measures**: compare both modes on the 84 test grids with the existing counters (waves, attempts) and the solve time.

Possible split, for the user to decide: this change could be cut in two: (a) the queue of causes in wave mode only, checked against today's behaviour, then cells fixed by the interpreter, atomic moves and duplicates settled from the grid (decisions 2–5); (b) move mode, the switch and the demo (decisions 6, 7). The tasks are ordered so that (a) comes first and can stand alone. Group 6 of the tasks applies D23 to both.

## Capabilities

### New Capabilities
- `propagation-modes`: the queue of causes (events, first in, first out), how a mode takes causes from it (all of them, or one), calm as an empty queue, the starting queue, the switch between modes, and the promise that both modes give the same answers.

### Modified Capabilities
- `wave-propagation`: a cell's three states and the new order "fix"; what an announcement says happened; the interpreter's move for each kind of cause (fixing, elimination where a neighbour still has the value, "only place" for the value lost, with its removals in the same move); a move lists its placements before its eliminations; "solved" means every cell is fixed; calm is defined by the queue.

`attempt-search` is not changed at spec level: an attempt still starts with "keep only {value}" on a copy [Deduction: the copy is taken at calm, when the queue is empty, so no cell of the copy is left in the "one candidate, not fixed" state]. Whether the attempt should send "fix" instead is an open question in the design.

## Out of scope

- New deductions (pairs, triples, "tuples"): the user mentioned them on 2026-12-14; the engine still has only elimination and "only place".
- A change to the trace format 1.3 or to the viewer.
- Running branches or moves in parallel.
- The sweep engine (re-check everything, AC-1) planned in the brief; it would be a third mode of the same kind [Deduction], not built here.
- Making move mode fast. It is expected to be slower [Hypothesis]; it is measured, not optimised.
- Parked by the user (2026-12-14) until the new traces exist: "a constraint not followed" (a second kind of cause), and whether a cell may lose several values in one move. Reviews 1.1 (the label "Vague") and 1.2 (the 27 givens as one step) wait too.

## Impact

- Code (`apps/csp`): `CSP.CellState` (three states), `CSP.Order` (order "fix"), `CSP.Cell` (unchanged logic, new order passes through `CellState`; since D23 `react/4` also says what happened), `CSP.Event` (what happened), `CSP.Interpreter` (works from given causes; fix, atomic moves, duplicates; since D23 one move per kind of cause, placements listed first), `CSP.Causes` (since D23 events, first in, first out), `CSP.Receiver` (the queue and the loop; since D23 announcements become causes, and the starting queue is written as events), `CSP.History` (keeps the actions of each wave, for the trace), a new place for the mode (see design), `CSP.Model.starting_states` (givens fixed), `CSP.Search` and `CSP.Solver` (pass the option), `CSP.Heuristic` ("solved" becomes "fixed").
- Code (`apps/sudoku`): `Sudoku.solve/2` option, `mix sudoku.solve` option, `Sudoku.Trace` (how "one candidate left" then "fix" shows; since D23 a move's placements are written first).
- Tests: every existing test must pass in both modes; tests that name "solved with" in a cell's state will change wording where a cell now stops at "one candidate left".
- Docs: `docs/project-one-pager.md` glossary (cause, move, queue, fix, placement), `CLAUDE.md` architecture section, `docs/review-move-mode.md` (status of 1.3).
