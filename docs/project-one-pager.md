# Project one-pager

## In one sentence

Build a program that solves Sudoku in a way that also works for other puzzles, and use the experience to give a talk about how to work with an AI like Claude or ChatGPT on an engineering problem.

## The two parts

**1. The solver (technical part)**
- Sudoku is the starting example: easy rules, not so easy to solve.
- The idea is not to write a "Sudoku program", but a **general engine** for puzzles that have the same shape: some unknowns (the empty cells), possible values for each (1 to 9), and rules linking them (no repeat in a row, column or box). This kind of puzzle is called a **CSP** (Constraint Satisfaction Problem).
- Sudoku then becomes just one problem given to the engine. Others could follow (e.g. a small team planning).
- The engine works by **deduction first, guessing second**: when a cell loses possible values, only the rules touching that cell are re-checked ("event-driven"). When nothing more can be deduced, the engine makes a guess and backs up if it leads to a dead end.
- Language: Elixir. The first engine now runs (see "What runs today" below).

## The chosen design, in short

Decided on 2026-12-11, refined while coding on 2026-12-13 (details in `openspec/changes/archive/2026-12-13-first-event-architecture/design.md`, decisions D1–D16).

- **Cells** are small independent programs. Each one knows its own **candidates** (e.g. cell 3.4 holds {2, 7, 9}).
- The solver works in **waves**. In each wave, the **addresser** labels every **order** ("remove 7") with the cells it is for, and every cell answers once with an **announcement** ("changed, now {2, 9}"). The **receiver** collects the answers into a picture of the **grid**. The **interpreter** applies the **rules** (no repeat in a row, column or block) to that picture and produces the next orders.
- The waves stop when nothing changes any more (**calm**), when the grid becomes **invalid** (a cell with no candidate left), or when it is **solved**.
- At calm without a solution, the **tree of attempts** picks a cell (the one with the fewest candidates) and tries a value on a **copy** of the cells. If that **branch** turns invalid, it drops it and tries the next value.
- The final answer is one of: solution (with its counts), no solution, limit reached, interrupted, or **model error**. A model error is found by an **entrance check** before anything starts (e.g. a rule naming a cell 10.3 that does not exist).
- A **history** records every grid on the side. The solver never reads it.
- The rule for choosing which cell to try is kept in one replaceable place, so other rules can be compared later.
- There are two kinds of rules (D16, decided while coding): "no value twice", and "each of these values exactly once", which the rule states with its values (a Sudoku row: 1 to 9 exactly once). Only the second one allows "only place" (if the 7 fits in a single cell of the row, it goes there), because only then must every value appear.

Added on 2026-12-14 (change `add-move-propagation-mode`, decisions D17–D22): a second way to propagate, **move by move**, next to the waves.

- A **cause** is a cell that changed and whose consequences have not been sent yet ("L3C4 is 5", "L3C2 lost the 5"). Causes wait in a **queue of causes**, just before the interpreter. **Placements** (cells fixed or left with one candidate) wait before the other causes.
- A **move** is one cause and its consequences: "L3C4 is 5, so remove the 5 from its row, column and block", only where a neighbour still has the 5.
- Two **propagation modes** take causes from the same queue: **wave mode** takes all of them at once (the waves of before), **move mode** takes one, so each wave is one move and the viewer shows one row per move.
- A cell has three states: several candidates, **one candidate left** (it only says so), and **fixed**. Only the new order **"fix"** fixes a cell: "L6C3: fix 5", sent with the removals of the 5 in the same move. Givens start fixed.
- **Calm** now means: the queue of causes is empty.
- Both modes give the same answers; move mode needs more waves and more time.

## What runs today (2026-12-14)

- `Sudoku.solve("003020600900…")` solves a grid written on one line, with `.` or `0` for an empty cell. The engine underneath knows nothing about Sudoku: the same parts solve a tiny made-up problem with three cells A, B and C.
- Each cell is a small program of its own. A branch is a receiver and its cells; when a branch is dropped, its cells stop with it. After the answer, nothing is left running.
- The solver gives one of five answers: solution (with its counters), no solution, limit reached (when a budget of attempts runs out), interrupted, or model error.
- On a set of 84 test grids, each with its source (80 graded grids from the public Sudoku Exchange puzzle bank, 2 from Peter Norvig's essay, 2 derived from one of them), every grid gives the expected answer, and every solution passes a separate checker that shares no code with the solver. The whole set runs in about 3 seconds.
- The easy grids are solved by waves alone, with no guess. The hardest one in the set (Norvig's "hard" example) needs attempts.
- A history can record every grid on the side. It showed that, from one wave to the next, a cell never gains a candidate. The solver gives the same answer with or without it.
- Your choice rule and the classic one were compared on the 84 grids (`mix run scripts/compare_rules.exs`): they give the same kind of answer everywhere. Each needs fewer attempts on 17 grids, and both need the same number on 49. In total the classic rule makes fewer attempts (195 against 337), mostly because of one grid (Norvig's hard one: 25 against 147). Without that grid, it is 170 against 190. This is one small set of grids, so it does not say which rule is better in general.
- `mix sudoku.solve "<grid>" norvig2` solves a grid and writes one file for your Sudoku viewer, `norvig2.json` (format 1.3): the main line, which is the path to the solution, and each failed attempt as a variation hung where it was tried, as in chess, with no steps to undo it. On Norvig's hard grid: 147 attempts, 141 of them failed variations. The file follows the viewer's published format (https://gabrielkast.github.io/sudoku-replay-viewer/schema/trace.schema.json), checked against it. Every step carries its wave number, so the viewer lists the moves one row per wave, as in a chess game.

  To show a file online, put it somewhere that lets other sites read it (raw.githubusercontent.com or a GitHub Gist), then open `https://gabrielkast.github.io/sudoku-replay-viewer/?trace=<file address>`. Add `&step=84.20` to open step 20 of the variation hung at step 84.

  To try it, the first grid of each level of the test set:

  ```
  mix sudoku.solve "050703060007000800000816000000030000005000100730040086906000204840572093000409000" easy
  mix sudoku.solve "020900000048000031000063020009407003003080200400105600030570000250000180000006050" medium
  mix sudoku.solve "080200400570000100002300000820090005000715000700020041000006700003000018007009050" hard
  mix sudoku.solve "083020090000800100029300008000098700070000060006740000300006980002005000010030540" diabolical
  ```

  | Level | Attempts (failed) | Main line | All steps, variations included | Time of the solve (one run) |
  |---|---|---|---|---|
  | easy | 0 (0) | 178 steps | 178 steps | 0.118 s |
  | medium | 1 (0) | 193 steps | 193 steps | 0.109 s |
  | hard | 4 (2) | 213 steps | 347 steps | 0.160 s |
  | diabolical | 4 (2) | 210 steps | 391 steps | 0.142 s |

  (Numbers of 2026-12-14, wave mode. There are more steps than before because a cell now shows "one candidate left" as one row and "fixed" as the next.) The command prints the time of the solve itself in seconds.milliseconds (building the file is not counted). Times vary from one run to the next and depend on the machine.

- `--propagation move` gives the same grid in move mode, to compare both side by side in the viewer:

  ```
  mix sudoku.solve "080200400570000100002300000820090005000715000700020041000006700003000018007009050" hard-wave
  mix sudoku.solve "080200400570000100002300000820090005000715000700020041000006700003000018007009050" hard-move --propagation move
  ```

  On the hard grid: 33 waves in wave mode, 120 in move mode, the same 4 attempts. On the 84 grids, move mode takes 1.1 to 2.1 times as long and 1.5 to 9 times as many waves, with exactly the same attempts (table in the journal, 2026-12-14).

- All automated tests pass (`mix test`): 72 runs for the engine, 134 for Sudoku. Every test that solves runs twice, once per propagation mode.

## Your words and the code's names

| Your word | Name in the code |
|---|---|
| cell | `CSP.Cell` (its state: `CSP.CellState`) |
| order ("remove", "keep only", "fix") | `CSP.Order` (`:remove`, `:keep_only`, `:fix`) |
| fixed / one candidate left | `CSP.CellState.fixed?` / `CSP.CellState.one_left?` |
| cause, queue of causes | `CSP.Causes` |
| move | the orders the interpreter gives for one cause (`CSP.Interpreter.run/4`) |
| propagation mode (wave, move) | `CSP.Propagation` (`CSP.Propagation.Wave`, `CSP.Propagation.Move`), option `propagation: :wave \| :move` |
| announcement | `CSP.Event` |
| addresser | `CSP.Router` |
| receiver | `CSP.Receiver` |
| interpreter | `CSP.Interpreter` |
| grid (the picture after a wave) | `CSP.Store` |
| problem description | `CSP.Model` |
| rule "no value twice" / "exactly once" | `CSP.Rule`, kinds `:all_different` / `:exactly_once` |
| index | `CSP.Index` |
| entrance check | `CSP.ModelCheck` |
| tree of attempts | `CSP.Search` |
| notebook | `CSP.Notebook` |
| counters | `CSP.Counters` |
| choice rule | `CSP.Heuristic` |
| history | `CSP.History` |
| the solver's front door | `CSP.Solver.solve`, `Sudoku.solve` |

**2. The talk (meta part)**
- Not "look, AI wrote my code", but: **how do you work with an AI** to go from a concrete problem to a general idea, compare designs, build, and check the result?
- The solver is the case study. This journal is the raw material.
- Possible demos: have an AI rebuild the solver in another language from our documents; reuse the engine on another problem; show the labels that tell how sure a statement is (sourced, general knowledge, deduction, hypothesis, original proposal).

## How we work

- The human decides; the AI proposes, compares, criticises, writes.
- Nothing is trusted because it sounds confident: it is checked by tests or sources.
- Conversation in French, all written documents in English.
- Every step is logged in `journal_sudoku_solver.md`.

## Where we are (2026-12-14)

| Step | Status |
|---|---|
| Give Claude the project documents and working rules (`CLAUDE.md`) | Done |
| Start the journal | Done |
| First architecture study by Claude (`docs/architecture-study.md`) | Done, but too fast and too technical |
| Rebuild a shared understanding of the domain in the user's own words | Done |
| Check the design against the literature (`docs/csp-literature-review.md`) | Done |
| Choose the architecture (`design.md`, D1–D15, no open question left) | Done |
| Write the behaviour specs: waves (`wave-propagation`) and the tree of attempts (`attempt-search`) | Done, validated |
| Write the task list (`tasks.md`): 7 groups, 44 tasks; on the way, new decisions on orders ("remove" and "keep only"), the shared index, cells in two layers, copies and the counters | Done, validated |
| Build the first engine in Elixir, one group of tasks at a time, with tests (44 tasks; on the way, decision D16 on the two kinds of rules) | Done |
| Archive the change; the specs become the project's reference (`openspec/specs/`) | Done |
| Fix the brief and `CLAUDE.md`, which still said cells should *not* be processes: three passages of the brief rewritten in place (in English), and the "not yet decided" section of `CLAUDE.md` replaced by what was decided and built | Done |
| Second propagation mode, move by move (change `add-move-propagation-mode`, D17–D22): queue of causes, cells fixed by the order "fix", wave and move modes, same answers on the 84 grids, measured | Built, waiting for your review before archiving |
| Compare engines, measure on a set of puzzles, try a second puzzle type | Later |
| Prepare the talk | Later |
