# Design: a second propagation mode, "move by move"

## Context

See `proposal.md` (Why, vocabulary: cause, move, queue of causes). The user's seven decisions are listed there; this document says how to build them and lists what is still open. Cells are written `L3C4` here, as the user does; the specs keep the notation of the existing specs (`3.4`), which is the same cell.

What the code does today (read on 2026-12-14):
- `CSP.Receiver.close_wave/2` rebuilds the grid (`CSP.Store`: every cell's state plus the set of cells that **changed** in the wave), runs `CSP.Interpreter.run/3`, then either sends the next wave or reports `calm`, `invalid` or `solved` to the tree. The first wave of every branch carries no order (or the attempt's "keep only") and counts **every cell as changed**.
- `CSP.Interpreter.run/3` already works from the set of changed cells: elimination for each changed cell that is solved, "only place" in the groups of the changed cells, invalid checks on those groups [observed in the code].
- `CSP.CellState.new/1` makes a cell **solved as soon as it has one candidate left**. `CSP.Order` has two actions, `:remove` and `:keep_only`.
- `CSP.Model.starting_states/1` gives a given cell the state "solved with its value".
- `Sudoku.Trace` turns each recorded grid into viewer steps: a cell with a value becomes `assign`, a cell whose candidates shrink becomes `eliminateCandidate`.

Example from `hard.json` (the hard grid of `CLAUDE.md`, 27 givens). Wave 1: 54 cells lose candidates, from the 27 givens at once. Wave 2: eight `assign` from "only place" (L1C1 = 3, the only 3 of block 1). Wave 3: the eliminations of those eight values, and L6C3 = 5 because it fell to one candidate.

Literature, as summarised in `docs/csp-literature-review.md`:
- [Established / sourced, review §2.1] Mackworth 1977: AC-2 works with two lists, the current one and the next one ("spreading wave"); AC-3 keeps a queue and re-checks only what touches the cell taken from it, "without adding twice what is already waiting". Today's waves are close to AC-2; move mode is close to AC-3.
- [Established / sourced, review §2.5] Tack 2009 §5.1, §5.5: an **agenda**; propagation stops when it is empty; FIFO order avoids a rule never getting its turn; some solvers keep an agenda of **changed variables** ("variable-centred propagation"). Our queue of causes is an agenda of changed cells.
- [Established / sourced, review §2.3] Apt 1999, Theorem 11: when every step only removes candidates, the loop ends and its result at the fixpoint does not depend on the order of the steps. This is what makes "same answers in both modes" expected.
- [Established / sourced, review §2.13] Gecode has a separate operation `eq` ("take the value n") next to `inter_v` ("keep only"); it supports a separate order "fix".

## Goals / Non-Goals

**Goals:**
- One queue of causes, used by both modes; a mode only says how many causes are taken per wave.
- The interpreter, cells, addresser, tree of attempts and front door are the same in both modes.
- Everything stays generic: nothing in the queue, the modes or the order "fix" knows Sudoku.
- A way to check each hypothesis with a test or a measure (see Hypotheses).

**Non-Goals:**
- Speed in move mode.
- A change to the trace format, or to how the trace numbers its rows (one row per wave stays).

## Decisions

Numbering continues the first design (D1–D16). Each item says who decided it. The user validated every item and answered the open questions on 2026-12-14 (see below).

### D17. The queue of causes sits in the receiver's loop, before the interpreter (user, decision 2)

After a wave, the receiver rebuilds the grid and adds to the queue every cell that **changed** in that wave, at the end, unless it is already waiting. The mode takes causes from the queue; the interpreter turns them into orders; the addresser labels them; they leave as one wave.

```
          announcements                    causes taken            orders
CELLS ----------------> RECEIVER: queue ----------------> INTERPRETER ------> ADDRESSER --> CELLS
                         (grid rebuilt)     (mode: all / one)
```

- A **cause is a cell name**. The interpreter reads that cell's current state from the grid, so "L1C2 is 8", "L3C2 lost the 5" and "L3C5 has only the 3 left" are all the cause "L1C2" / "L3C2" / "L3C5", read with their current state [Original proposal - to verify]. This is the "agenda of changed variables" of Tack §5.5.
  - *Alternative*, set aside: a cause records what happened ("lost the 5"). The interpreter would need the previous state, which goes against D5 (the grid is not kept between waves), and today's "only place" does not need it: it re-checks every value of the cell's groups.
- **Placements first** (user, 2026-12-14, Q1): the queue keeps two kinds in order: placements (cells fixed or left with one candidate) wait before every other cause; within each kind, first in, first out. A waiting cell that becomes a placement moves to the end of the placements.
- "Without adding twice what is already waiting" (Mackworth's AC-3): a cell already in the queue keeps its place within its kind. Its later state is read when it is taken, so nothing is lost [Deduction: candidates only shrink].
- The receiver is the right place because it already runs the loop (D5) and the queue is part of a branch's state (Tack §6.1: the queue belongs to the state of a node) [Deduction]. The queue is plain data; the receiver only keeps it.

### D18. The interpreter is given the causes to work from (user, decisions 2 and 5)

`Interpreter.run` gets one more input: the causes taken. It keeps two jobs apart:
- **checking** (invalid, solved) on the groups of the cells that changed in the last wave, as today, so that a broken group is seen at once in both modes;
- **deducing** (orders) only from the causes taken.

In wave mode the causes taken are exactly the cells that changed in the last wave, so both inputs are the same set and the interpreter does what it does today [Deduction, checked by H1].

For one cause cell, the interpreter's move is (decisions 3, 4, 5):

| Cell's state in the grid | Orders of the move | Example (`hard.json`) |
|---|---|---|
| fixed with v | "remove v" in each of its groups where another cell still has v; nothing if none has | "L1C2 is 8" → "remove 8 in row 1, column 2, block 1, except L1C2" |
| one candidate v left, not fixed | "fix v" on the cell, plus the removals above | "L6C3: fix 5" + "remove 5 in row 6, column 3, block 4, except L6C3" |
| several candidates | "only place" in its groups: "keep only {v}" on the only cell left for v, plus "remove v" in that cell's groups where another cell still has v | L1C1 = 3, the only 3 of block 1: "L1C1: keep only {3}" + "remove 3 in row 1, column 1, except L1C1" |

- Removals name **groups**, as in D4; the interpreter only leaves out the groups where no other cell has the value. The addresser still never reads the grid [Deduction: D4 is about the addresser, not the interpreter].
- One cause can give several "only place" results (in row 3 the 5, in block 1 the 7): they are all in the same move, since they come from the same cause [Original proposal - to verify].
- An empty move sends **no wave**: the next cause is taken at once. A wave with no order would change nothing [Deduction].

### D19. A cell has three states and understands "fix" (user, decision 4)

- States: **several candidates**; **one candidate left, not fixed**; **fixed with its value**. Only "fix" makes a cell fixed. `CellState.new/1` no longer sets the value.
- "fix v": the cell keeps only v and is fixed with it; if v is not among its candidates, it has no candidate left. Like the other two orders, "fix" only takes candidates away, so the orders of a wave can still be applied in any order (Apt) [Deduction].
- A cell that receives "fix 5" and "remove 5" in the same wave has no candidate left (both apply).
- Givens start **fixed** (decision 6): `Model.starting_states` gives them the fixed state.
- "Solved" for the grid means every cell is fixed. The choice rule's "solved cells seen" becomes "fixed cells seen"; at calm the two are the same [Deduction: see D21].

### D20. A mode is a small replaceable module, like the choice rule (user, 2026-12-14, Q4)

A mode answers one question: given the queue, which causes are taken now? Wave mode: all of them. Move mode: the first one. It is given to the solver as an option, `propagation: :wave | :move` (default `:wave`), passed from `Sudoku.solve/2` and `CSP.Solver.solve/2` through the tree to each receiver, as `:heuristic` is today.

- *Alternative A* (chosen): a behaviour `CSP.Propagation` with two modules, `Wave` and `Move`, as `CSP.Heuristic`. Each is a few lines; for the talk, "two implementations" are two files that can be shown side by side.
- *Alternative B*: an atom and a `case` in the receiver. Fewer files, but the mode is hidden inside the receiver.
- *Alternative C*: two receivers. Set aside: the user's point was that the queue sits outside the solver, otherwise "one might as well write two solvers".

### D21. The tree of attempts is unchanged (user, 2026-12-14, Q5)

At calm the queue is empty, so every cell that fell to one candidate has already been fixed: a copy taken at calm holds only "several candidates" and "fixed" cells [Deduction]. An attempt still starts with "keep only {v}" on the tried cell; that cell is then one candidate left, enters the queue, and the next move fixes it. The queue of an attempt branch starts with the cells changed by its first wave (in practice the tried cell), not every cell: its parent was at calm [Deduction].

- *Alternative*: the attempt sends "fix v" directly. One move less per attempt, and the trace shows the `assign` at once; but it changes the attempt-search spec and the tree's order differs from "only place".

### D22. The switch for the demo (user, decision 7)

`mix sudoku.solve "<81 characters>" [name] --propagation move` (default `wave`). The demo writes `hard-wave.json` and `hard-move.json` and opens both in the viewer. One row per wave stays, so move mode shows one row per move with no format change.

## Questions settled at review (user, 2026-12-14)

The user asked to keep these choices open until the review. Answers: Q1 (b) placements first; Q2–Q6 the proposed answer.

**Q1. Order of the queue.**
- (a) First in, first out, without adding a cell twice. Mackworth's AC-3 and Tack's agenda; Tack notes FIFO avoids one rule never getting its turn [sourced, review §2.5].
- (b) **Placements first** (chosen by the user): cells fixed or with one candidate left are taken before the others (the user's wish of 14:34: "placements first, then plain removals"). It reads more like a human solving; the queue keeps two kinds (D17). The other causes cannot wait for ever: each cell becomes a placement at most twice (one candidate left, then fixed) [Deduction].
- (c) Last in, first out (depth first): follows one chain of consequences to its end. Can leave old causes waiting a long time.
- Any order gives the same grid at calm (Apt, Theorem 11) [sourced]; only the path and the number of moves change.

**Q2. Do decisions 4 and 5 apply to wave mode too?** Cells and `CellState` are shared by both modes.
- (a) **Yes, one cell behaviour for both modes** (chosen). Wave mode's path changes a little: a cell that falls to one candidate shows `assign` one wave later (wave n: [5], wave n+1: fixed, together with its removals, so no extra wave); "only place" sends its removals one wave earlier. Answers stay the same [Deduction, checked by H1b].
- (b) No: cells keep fixing themselves in wave mode (a cell option). Wave mode stays exactly today's, but cells have two behaviours to test, and the two modes no longer share the same cells, which weakens goal 1.

**Q3. How the trace shows "one candidate left" then "fix".**
- (a) **Two rows** (chosen): `eliminateCandidate` down to `[5]`, then `assign` 5 in the next wave. The user's words of 14:51: "eliminate down to [3], then assign". To check: the viewer schema accepts a one-element `candidates` [Hypothesis].
- (b) One row: the trace shows `assign` as soon as the cell has one candidate, and nothing at "fix". Looks like today, but hides the difference between the two states.

**Q4. Where the mode lives**: D20 (chosen: a replaceable module, like the choice rule).

**Q5. Effect on the tree of attempts**: D21 (chosen: unchanged, "keep only" then a "fix" move).

**Q6. The starting queue, and a conflict with an existing scenario.** Decision 6 says the starting queue holds one cause per given. The existing generic scenario "a small problem that is not a Sudoku" has **no given**: A {1, 2}, B {1, 2}, C {1, 2, 3}, "exactly once {1, 2, 3}"; today C is fixed by "only place" in the first wave. With givens only, the queue starts empty, the waves end on calm at once, and C is found by an attempt, not by waves: the same test would give a different path in the two modes [Deduction].
- (a) **Givens first, then every other cell** (chosen). This is what today's first wave does (every cell counts as changed); in Sudoku the causes of the other cells mostly give empty moves, which send no wave (D18).
- (b) Givens only, and the generic scenario is changed (its waves end on calm, C found by an attempt). Simpler, but goal 1 ("the same tests in both modes") then holds only for Sudoku-like problems.
- (c) Givens, plus every cell whose starting candidates are fewer than its rule's values. Covers the example, but is a rule invented for it.

## Hypotheses, and how each is checked

- **H1. Wave mode is the same queue emptied all at once and gives exactly today's behaviour.** Checked in two steps. H1a, after the queue alone (tasks 1.x): for the four example grids and the 84 grids, the same counters (attempts, waves) and the same recorded grids wave by wave as before the change. H1b, after decisions 3–5 (tasks 2.x): same answers and same solutions; counters may differ, and the differences are listed.
- **H2. The interpreter almost does not change.** Checked by the size of the diff of `CSP.Interpreter` for the queue (tasks 1.x): one new input (the causes), checking and deducing kept apart.
- **H3. Move mode is slower.** [Hypothesis] Measured on the 84 grids with the counters (waves in total) and the time printed by `mix sudoku.solve`. Rough expectation: `hard.json` has 26 waves on its main line; in move mode its first 27 waves alone are the 27 givens' moves [Deduction]. Each wave costs one message to each of the 81 cells and 81 answers.

## Risks / Trade-offs

- [Many more waves in move mode, 162 messages each] → Accepted (non-goal); measured (H3).
- [Wave mode's trace changes under Q2 (a)] → The four example traces are regenerated and the difference is described in the journal; answers are compared on the 84 grids.
- [Two cells of a group left with the same single candidate] → Not judged invalid at once (neither is fixed); each gets "fix v" and the other's "remove v" in the next wave and is left with no candidate, which is invalid one wave later [Deduction]. Same answer, one wave later.
- [A cause taken late reads a newer state than when it was queued] → Correct: candidates only shrink, and a deduction from a newer grid is still sound (Apt; review §2.3, "out-of-date only means fewer deductions") [Deduction].
- [Move mode's path depends on the queue order] → Expected (Q1); tests compare answers and solutions, not paths, across modes.

## Migration Plan

No data to migrate. Wave mode stays the default, so `Sudoku.solve/2` and `mix sudoku.solve` without the option behave as before, apart from the path changes of Q2 (a). Rollback: revert the change.
