# Prompt 11 (paste after /clear)

```
/openspec-apply-change add-move-propagation-mode

Step: implement group 6 of tasks.md ("A cause is what happens to a
cell", tasks 6.1 to 6.12). Groups 1-5 are done and stay ticked. Then
stop for my review of the new traces.

Read first:
- openspec/changes/add-move-propagation-mode/: design.md, decision D23
  entirely (three kinds of causes and their moves, the FIFO queue, a
  move lists its placements first, the start written as events, what
  remains of "current state"), H1c, Q7-Q9 and the questions A-C on the
  order; specs/propagation-modes and specs/wave-propagation; tasks.md,
  group 6
- docs/review-move-mode.md, review 1.3 (wave 31 of hard-move.json)
- the journal_sudoku_solver.md entries of 2026-12-14 from 18:15 to the
  end
- the code the group touches: CSP.Event, CSP.Cell.react/4,
  CSP.CellState, CSP.Causes, CSP.Interpreter, CSP.Receiver,
  CSP.History, Sudoku.Trace, and their tests

My decisions, in my words:
- A cause is what happens to a cell: "L6C3 is 5" (one candidate left),
  "L1C2 is fixed with 8", "L6C3 lost the 1". A move is one cause and
  only what follows from it.
- The queue into the interpreter is just first in, first out.
- "Placements first" is about what the interpreter produces: in a move,
  placements ("fix", "keep only") come before eliminations ("remove").
  It is for reading: fixing a number matters more than removing
  candidates. A move stays one wave.

Checks that must stop the work:
- Task 6.6 (H1c): wave mode must match apps/sudoku/test/reference/
  WITHOUT RECORD_REFERENCE=1. If it does not, stop, show me the
  differences with one example from the hard grid, and do not record
  the reference again.
- Task 6.3: show me the diff of CSP.Interpreter.
- Task 6.7: in move mode, every order of a move carries the value of
  its cause; the move of "L6C3 is 5" holds only "L6C3: fix 5".

Task 6.11: you may regenerate hard-wave.json and hard-move.json and
update the Gist
https://gist.github.com/GabrielKast/38ecee486cccab9b7a7c6f6d6944f3c0
(gh gist edit), then give me the two viewer links.

Do not touch what I parked: "a constraint not followed", whether a cell
can lose several values in one move, reviews 1.1 ("Vague") and 1.2 (the
27 givens as one step).

How to work:
- Tasks can be chained; stop only on the checks above or when a choice
  is not settled by the design or the specs (then list the options with
  a recommendation and ask; do not decide silently).
- Before each task, one or two sentences in my words on what you are
  about to do; after it, what was done and the test result, honestly,
  failures included. Tick a task only when its check passes.
- apps/csp knows nothing about Sudoku; the two-layer style stays (the
  reasoning in a calculation tested without processes).
- Code, names and comments in English; talk to me in French; tag claims
  (Established / sourced, General knowledge, Deduction, Hypothesis,
  Original proposal - to verify).

Update the journal after every exchange.

When group 6 is done, tell me in plain words what changed in both
traces (wave 31 of hard-move.json especially) and the new measures,
then wait for my review.
```
