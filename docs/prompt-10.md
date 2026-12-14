# Prompt 10 (paste after /clear)

```
/openspec-update-change add-move-propagation-mode

Step: revise the planning artifacts of the change
`add-move-propagation-mode` (proposal, design, specs, tasks) for the
user's new definition of a cause. No code in this step. Then stop for my
review.

Read first:
- docs/review-move-mode.md, review 1.3 entirely: the wave 31 example of
  hard-move.json, the analysis, my decision and what is parked
- the journal_sudoku_solver.md entries of 2026-12-14 from "review" on
  (the review, the discussion of what a move is, the decision)
- the change: proposal.md, design.md (D17-D22, H1-H3, Q1-Q6), its specs
  (propagation-modes, wave-propagation), tasks.md (all 20 done)
- the code the definition touches: CSP.Event, CSP.Cell.react/4,
  CSP.Causes, CSP.Interpreter (run/4), CSP.Receiver

My decision (2026-12-14): a cause is what happens to a cell, not the
cell. A move is one cause and only what follows from it. Example: at
wave 31, "L6C3 is 5" gives "L6C3: fix 5" and the removals of the 5, and
nothing else; "L6C3 lost the 1" (wave 19) is its own cause, whose move
checks whether the 1 has a single place left in row 6, column 3 and
block 4. This reverses D17 ("a cause is a cell name, read with its
current state").

What the revision must say, in my words, with options where it is open:
- what a cell's announcement carries so that the queue holds events
  (what it lost, "one candidate left", fixed), without keeping the grid
  between waves;
- the kinds of causes and the move of each;
- how the queue orders them (placements first is still my choice: say
  what a placement is now) and what "already waiting" means for events;
- what changes for wave mode (answers must stay the same; say how it is
  checked against apps/sudoku/test/reference/);
- the new tasks, added after the done ones, each with its check; one of
  them: the trace writes the cause's step first in a wave (review 1.3,
  order of the lines); another: regenerate hard-wave.json and
  hard-move.json and update the Gist
  https://gist.github.com/GabrielKast/38ecee486cccab9b7a7c6f6d6944f3c0
- `openspec validate --strict` passes.

Do not touch what I parked: "a constraint not followed" (the other kind
of cause), and whether a cell can lose several values in one move.
Reviews 1.1 (the "Vague" label) and 1.2 (the 27 givens as one step) wait
too.

How to work:
- If a choice is not settled by my decision, list the options with their
  costs and a recommendation, and leave it open for my review; do not
  decide silently.
- Tag claims (Established / sourced, General knowledge, Deduction,
  Hypothesis, Original proposal - to verify).
- Written artifacts in English; talk to me in French; plain words and
  examples from the hard grid.

Update the journal after every exchange.

When done, tell me in plain words what a cause and a move are now, the
open choices, and wait for my review.
```
