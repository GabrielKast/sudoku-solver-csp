# Tasks

Order: first the queue alone in wave mode, checked against today's behaviour (hypotheses H1a, H2); then the cells fixed by the interpreter (decisions 3–5); then move mode and the switch; then the trace, the demo and the measures. Groups 1–2 can stand alone as part (a) of the possible split (proposal). Each task names the spec requirement or design decision it serves and how it is checked. Tasks marked *(Claude's addition)* do not come from the specs or the design.

The user settled Q1–Q6 of `design.md` on 2026-12-14 (Q1: placements first; Q2–Q6: the proposed answers); the tasks name the question they follow.

## 1. The queue of causes, wave mode only (no change of behaviour)

- [x] 1.1 Record today's behaviour as a reference: for the 84 test grids, the final answer, the solution and the counters (attempts, dropped, total waves, waves of the winning branch); for the four example grids of `CLAUDE.md`, the recorded grids wave by wave. Serves: design H1a. Check: a test file holds the reference and a test reads it back. *(Claude's addition: how H1a is made checkable.)*
- [x] 1.2 The queue as plain data, placements first (Q1): add the cells that changed at the end of their kind, without adding a cell already waiting; a waiting cell that becomes a placement moves forward; take all, or take the first. Serves: spec propagation-modes "The cells that changed in a wave become causes in a queue"; design D17. Check: tests for its four scenarios (1.5, 3.8, 6.8; 6.3 placement first; 3.8 already waiting keeps its place; 3.8 becomes a placement and moves forward).
- [x] 1.3 The interpreter takes the causes as a new input, keeps checking (invalid, solved) on the groups of the cells that changed, and deduces only from the causes. Serves: spec wave-propagation "The interpreter works from the causes it is given", "The interpreter is a calculation"; design D18, H2. Check: tests "Two cells changed" (both causes) and "Two cells changed, move mode" (only 3.8 taken: deduces from row 3, column 8, block 3; checks all five groups); the existing interpreter tests pass unchanged when the causes are the changed cells; the diff of `CSP.Interpreter` is reported to the user (H2).
- [x] 1.4 The receiver keeps the queue: after each wave it adds the changed cells, takes every waiting cause, runs the interpreter, and ends on calm when the queue is empty. The first wave of a solve counts every cell as a cause, as today. Serves: spec propagation-modes "Causes taken together make one wave", "Calm is an empty queue", "Wave mode takes every waiting cause"; design D17. Check: the whole test suite passes, and the reference of task 1.1 is matched exactly (same counters, same grids wave by wave): H1a holds, or the differences are reported.

## 2. Cells fixed by the interpreter (decisions 3, 4, 5; follows Q2)

- [x] 2.1 A cell's three states and the order "fix", as a calculation: one candidate left no longer means fixed; "fix v" fixes with v or empties the cell. Serves: spec wave-propagation "A cell is in one of three states", "A cell understands three orders"; design D19. Check: tests for every scenario of these two requirements (3.8 {4, 7} minus 7 → one candidate left, not fixed; 6.3 fix 5; fix a value the cell lacks; fix 5 and remove 5 in one wave → empty). Existing tests that expected "solved" after one candidate are updated, and the list of updated tests is reported.
- [x] 2.2 Givens start fixed, and "solved" means every cell fixed; the choice rule counts fixed cells seen. Serves: spec wave-propagation "A cell is in one of three states" (scenario "A given starts fixed"), "The waves of a branch end on calm, invalid or solved"; design D19. Check: test "1.2 given with 8 starts fixed"; the verdict tests pass with "fixed"; the choice-rule tests pass.
- [x] 2.3 Interpreter: a cause left with one candidate gives "fix v" plus the removals of v, in one move. Serves: spec wave-propagation "Fixing a cell left with one candidate"; design D18. Check: tests "6.3 fell to 5 → fix 5 + remove 5 in row 6, column 3, block 4, except 6.3" and "3.2, nothing around it → fix 7 alone".
- [x] 2.4 Interpreter: elimination only from a fixed cause, and only in the groups where another cell still has the value. Serves: spec wave-propagation "Elimination from a fixed cell"; design D18. Check: tests for its four scenarios (3.4 with 7; 1.1 with 3, block 1 left out; nothing left to remove; fixed earlier and not a cause).
- [x] 2.5 Interpreter: "only place" adds the removals of the value in the same move. Serves: spec wave-propagation "Only place"; design D18 (user decision 3). Check: tests for its three scenarios (3.2 keep only {7}; 1.1 keep only {3} with "remove 3 in row 1"; nothing under "no value twice").
- [x] 2.6 Wave mode after decisions 3–5: same answers as the reference. Serves: spec propagation-modes "Both modes give the same answers" (wave mode against the reference); design H1b. Check: the 84 grids give the same final answers and solutions as task 1.1's reference; the counters that changed are listed for the user, with one example explained from the hard grid.

## 3. Move mode and the switch (follows Q1, Q4, Q6)

- [x] 3.1 The mode as a small replaceable module, wave mode and move mode, with move mode taking the first waiting cause. Serves: spec propagation-modes "Move mode takes one cause per wave", "Wave mode takes every waiting cause"; design D20. Check: tests for the scenarios "One given at a time", "The causes of a move go to the back of their kind" and "A placement is taken before a waiting removal".
- [x] 3.2 The starting queue: givens first, then every other cell, in the cells' order; an attempt's queue starts empty. Serves: spec propagation-modes "The starting queue holds the givens, then every other cell"; design Q6 (a), D21. Check: tests "The start of the hard grid" (queue starts 1.2, 1.4, 1.7, …, then 1.1, 1.3, 1.5, …) and "A problem with no given" (A, B, C: C fixed with 3 by the waves in both modes).
- [x] 3.3 An empty move sends no wave. Serves: spec propagation-modes "Causes taken together make one wave" (scenario "A cause with nothing to do"); design D18. Check: test "4.4 fixed with 6, no 6 around → no wave, next cause taken", seen in the wave count.
- [x] 3.4 The option `propagation: :wave | :move` (default `:wave`), passed from `Sudoku.solve/2` and `CSP.Solver.solve/2` through the tree to every branch. Serves: spec propagation-modes "The propagation mode is chosen when solving"; design D20, D21. Check: tests "Asking for move mode" and "Default mode", seen through an observer that counts the causes taken per wave.
- [x] 3.5 Both modes, same answers, on every test grid and the generic problems. Serves: spec propagation-modes "Both modes give the same answers"; spec wave-propagation "Candidates only shrink", "Cells and addresser know nothing about Sudoku"; proposal Why (user decision 1). Check: the whole test suite runs in both modes (each test that solves runs once per mode); the 84 grids give the same answer and solution in both modes, checked by the independent validator; A, B, C answers "no solution" in both modes.

## 4. The tree of attempts in both modes (follows Q5)

- [ ] 4.1 Check the deduction of D21: at calm no cell is left with one candidate and not fixed, so copies hold only "several candidates" and "fixed" cells. Serves: design D21. Check: a test asserts it on every calm grid of the hard and diabolical grids, in both modes.

## 5. Trace, demo option and measures (follows Q3)

- [ ] 5.1 Check that the viewer schema accepts `eliminateCandidate` with a one-element `candidates`, then show "one candidate left" as such a step and "fix" as `assign` in the next wave. Serves: design Q3 (a). Check: the schema is read and quoted to the user; a trace test on a small case shows the two steps; the four example traces are regenerated and validated against the schema.
- [ ] 5.2 Option `--propagation move|wave` of `mix sudoku.solve` (default `wave`). Serves: design D22 (user decision 7). Check: `mix sudoku.solve "<hard>" hard-move --propagation move` writes `hard-move.json` and prints the answer, time and counters; the same without the option gives wave mode.
- [ ] 5.3 Measure both modes on the 84 grids: total waves, attempts and solve time, per level. Serves: design H3. Check: a table in the journal; the user reads it.
- [ ] 5.4 Update `docs/project-one-pager.md` (glossary: cause, move, queue of causes, fix, propagation mode) and the architecture section of `CLAUDE.md` (D17–D22, the option, the demo command). Serves: `CLAUDE.md` working rules. Check: the commands written there run as written.

## Workflow follow-up

- The user reviews the trace of the hard grid in both modes side by side in the viewer.
- Archive the change with `/openspec-archive-change` once the user has validated it.
