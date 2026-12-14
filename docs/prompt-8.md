# Prompt 8 (paste after /clear, with /openspec-propose)

```
/openspec-propose

Step: propose a new OpenSpec change that adds a second implementation of
the solver, with a different propagation mode: "move by move" next to
today's "wave" mode. Propose only (proposal, specs, design, tasks), then
stop so I can review. Do not write code.

Read first:
- the journal_sudoku_solver.md entries of 2026-12-14 from "Looking at the
  regenerated hard.json" to the end: the whole design was worked out there,
  in my words
- openspec/specs/wave-propagation and openspec/specs/attempt-search
- openspec/changes/archive/2026-12-13-first-event-architecture/design.md
  (D1-D16, in particular D2, D3-D7 and D16)
- docs/csp-literature-review.md §2.1 (Mackworth AC-2 / AC-3), §2.3 (Apt),
  §2.5 (Tack, agenda of changed variables), §2.13 (Gecode eq / inter_v)
- the code: CSP.Receiver (close_wave/2), CSP.Interpreter, CSP.Cell,
  CSP.CellState, CSP.Order, Sudoku.Trace, the mix task sudoku.solve

My words: "two implementations of the solver with different propagation
modes". A "move" (coup) is one cause and its consequences.

Decided by me (do not reopen without asking):
1. Goal: show that the implementation can change while everything else
   keeps working, because the rules do not change. Same test suite and the
   84 grids must pass in both modes with the same answers.
2. A queue of CAUSES sits just BEFORE the interpreter. Causes are the
   cells' announcements ("L1C2 is 8", "L3C2 lost the 5", "L3C5 has only
   the 3 left"). The interpreter turns ONE cause into ONE atomic move (a
   list of orders sent as one wave). The announcements of that wave go back
   into the queue. Calm = the queue is empty.
3. Atomicity: when the interpreter produces "keep only {v}" with a single
   value, it adds in the same move "remove {v} in that cell's groups,
   except it". Generic rule, nothing Sudoku-specific.
4. Cells no longer declare themselves solved. A cell left with one
   candidate only reports it; the interpreter fixes the result
   ("L3C5: fix 3" + its removals, one move). Cells must handle a new
   order "fix". A cell then has three states: several candidates, one
   candidate left (not fixed), fixed.
5. Duplicates: the interpreter decides from the grid. On "L3C4 is 5" it
   sends "remove 5" only if a neighbour still has the 5; otherwise no
   order. It keeps nothing between moves.
6. Givens start fixed; the start queue holds one cause per given.
7. Switch between modes with a small parameter, e.g.
   Sudoku.solve(line, propagation: :move) and an option of
   mix sudoku.solve. Demo: the same grid in both modes, side by side in the
   viewer (one row per wave = one row per move in move mode; no change to
   the trace format 1.3).

Hypotheses (state them as such, plan how to check them):
- Wave mode is the same queue emptied all at once and gives exactly
  today's behaviour.
- The interpreter almost does not change: it already works from the set of
  cells that changed; given one cell it computes that cell's move.
- Move mode is slower (many more waves, 81 messages each); measure it with
  the counters.

Open questions to put in the design, with options, not to decide alone:
- Order of the queue (first in first out? placements before removals?
  one entry per cell, "without adding twice what is already waiting").
- Do decisions 4 and 5 apply to wave mode too, or only to move mode?
  (They change cells and CellState, shared by both.)
- How the trace shows a "one candidate left" step followed by "fix".
- Where the mode lives: a replaceable module, like CSP.Heuristic?
- Effect on the tree of attempts (copies of cells in the new states).

How to work:
- One step: the proposal. Then stop and wait for my review.
- Talk to me in French, in my words, with concrete examples from
  hard.json; explain jargon. Everything written is in English.
- Tag claims (Established / sourced, General knowledge, Deduction,
  Hypothesis, Original proposal - to verify).

Update the journal after every exchange.
```
