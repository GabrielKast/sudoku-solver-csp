# Prompt 9 (paste after /clear)

```
/openspec-apply-change

Step: start implementing the OpenSpec change `add-move-propagation-mode`,
group 1 of tasks.md only ("The queue of causes, wave mode only"). Then
stop.

Read first:
- openspec/changes/add-move-propagation-mode/: proposal.md, design.md
  (D17-D22, hypotheses H1a/H1b/H2/H3, questions Q1-Q6 settled at review
  on 2026-12-14: Q1 placements first, Q2-Q6 the proposed answers),
  specs/propagation-modes and specs/wave-propagation, tasks.md
- the journal_sudoku_solver.md entries of 2026-12-14 from 15:03 to the
  end, for the context of the previous session
- the code the group touches: CSP.Receiver (close_wave/2), CSP.Interpreter,
  CSP.Store, and their tests

What group 1 must show: adding the queue changes NOTHING in wave mode.
- Task 1.1 first: record today's behaviour as a reference (84 grids:
  answer, solution, counters; the four example grids of CLAUDE.md: the
  grids wave by wave), BEFORE any other code changes.
- Task 1.4's check is hypothesis H1a: the reference matched exactly. If
  it is not, stop and show me the differences; do not adjust the
  reference.
- Task 1.3: show me the diff of CSP.Interpreter (hypothesis H2: "the
  interpreter almost does not change").
- In group 1 the queue already keeps placements first (task 1.2), but
  wave mode takes everything, so the order does not show yet.
- Cells, CellState and the order "fix" are group 2: do not touch them.

How to work:
- One task at a time. Before each task, say in one or two sentences, in
  my words (cause, move, queue, wave, cell, interpreter), what you are
  about to do. After it, say what was done and show the test result,
  honestly, failures included.
- Tick the task in tasks.md only when its check passes.
- If a task hides a choice that the design or the specs do not settle
  (a name, a format, a place), stop and ask me; do not decide silently.
- The generic engine (apps/csp) knows nothing about Sudoku; the
  reference of task 1.1 lives on the Sudoku side.
- Code, names and comments in English; talk to me in French; tag claims
  (Established / sourced, General knowledge, Deduction, Hypothesis,
  Original proposal - to verify).

Update the journal after every exchange.

When group 1 is done, tell me the result of H1a and H2 in plain words,
and wait for my go before group 2.
```
