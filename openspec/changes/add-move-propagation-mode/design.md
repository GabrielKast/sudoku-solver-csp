# Design: a second propagation mode, "move by move"

## Context

See `proposal.md` (Why, vocabulary: cause, move, queue of causes, placement, elimination). The user's seven decisions are listed there; this document says how to build them and lists what is still open. Cells are written `L3C4` here, as the user does; the specs keep the notation of the existing specs (`3.4`), which is the same cell.

Revised on 2026-12-14 after the user's review of the traces (review 1.3 of `docs/review-move-mode.md`): a cause is what happens to a cell, and the queue is first in, first out (D23). D17, D18, D21, Q1 and Q6 carry notes saying what D23 changed; the text they had when groups 1–5 were built is kept where it explains the code of those groups.

What the code does today (read on 2026-12-14):
- `CSP.Receiver.close_wave/2` rebuilds the grid (`CSP.Store`: every cell's state plus the set of cells that **changed** in the wave), runs `CSP.Interpreter.run/3`, then either sends the next wave or reports `calm`, `invalid` or `solved` to the tree. The first wave of every branch carries no order (or the attempt's "keep only") and counts **every cell as changed**.
- `CSP.Interpreter.run/3` already works from the set of changed cells: elimination for each changed cell that is solved, "only place" in the groups of the changed cells, invalid checks on those groups [observed in the code].
- `CSP.CellState.new/1` makes a cell **solved as soon as it has one candidate left**. `CSP.Order` has two actions, `:remove` and `:keep_only`.
- `CSP.Model.starting_states/1` gives a given cell the state "solved with its value".
- `Sudoku.Trace` turns each recorded grid into viewer steps: a cell with a value becomes `assign`, a cell whose candidates shrink becomes `eliminateCandidate`.

Example from `hard.json` (the hard grid of `CLAUDE.md`, 27 givens). Wave 1: 54 cells lose candidates, from the 27 givens at once. Wave 2: eight `assign` from "only place" (L1C1 = 3, the only 3 of block 1). Wave 3: the eliminations of those eight values, and L6C3 = 5 because it fell to one candidate.

Literature, as summarised in `docs/csp-literature-review.md`:
- [Established / sourced, review §2.1] Mackworth 1977: AC-2 works with two lists, the current one and the next one ("spreading wave"); AC-3 keeps a queue and re-checks only what touches the cell taken from it, "without adding twice what is already waiting". Today's waves are close to AC-2; move mode is close to AC-3.
- [Established / sourced, review §2.5] Tack 2009 §5.1, §5.5: an **agenda**; propagation stops when it is empty; FIFO order avoids a rule never getting its turn; some solvers keep an agenda of **changed variables** ("variable-centred propagation"). The first version's queue was an agenda of changed cells.
- [Established / sourced, review §2.5] Tack 2009 §5.2: an **event** describes how a variable changed (`asn`: became assigned; `dmc`: domain changed). The first design's announcements "I lost the 7" and "I am solved with 7" were these events (review, table of words). Since D23 the queue holds such events.
- [Established / sourced, review §2.3] Apt 1999, Theorem 11: when every step only removes candidates, the loop ends and its result at the fixpoint does not depend on the order of the steps. This is what makes "same answers in both modes" expected.
- [Established / sourced, review §2.13] Gecode has a separate operation `eq` ("take the value n") next to `inter_v` ("keep only"); it supports a separate order "fix".

## Goals / Non-Goals

**Goals:**
- One queue of causes, used by both modes; a mode only says how many causes are taken per wave.
- The interpreter, cells, addresser, tree of attempts and front door are the same in both modes.
- Everything stays generic: nothing in the queue, the modes or the order "fix" knows Sudoku.
- A way to check each hypothesis with a test or a measure (see Hypotheses).
- A move holds only what follows from its cause (D23).

**Non-Goals:**
- Speed in move mode.
- A change to the trace format, or to how the trace numbers its rows (one row per wave stays).

## Decisions

Numbering continues the first design (D1–D16). Each item says who decided it. The user validated every item and answered the open questions on 2026-12-14 (see below), then revised the meaning of a cause after reviewing the traces (D23).

### D17. The queue of causes sits in the receiver's loop, before the interpreter (user, decision 2)

After a wave, the receiver rebuilds the grid and adds to the queue what happened in that wave. The mode takes causes from the queue; the interpreter turns them into orders; the addresser labels them; they leave as one wave.

```
          announcements                    causes taken            orders
CELLS ----------------> RECEIVER: queue ----------------> INTERPRETER ------> ADDRESSER --> CELLS
                         (grid rebuilt)     (mode: all / one)
```

- **What a cause is: see D23** (user, 2026-12-14). The first version took "a cause is a cell name, read with its current state" [Original proposal, reversed by the user]; groups 1–5 of the tasks were built that way.
- **Order of the queue: first in, first out** (user, 2026-12-14, D23). The first version kept placements (cells fixed or left with one candidate) before the other causes, and moved a waiting cell forward when it became a placement; the user placed "placements first" on the actions of a move instead (D23).
- The receiver is the right place because it already runs the loop (D5) and the queue is part of a branch's state (Tack §6.1: the queue belongs to the state of a node) [Deduction]. The queue is plain data; the receiver only keeps it.

### D18. The interpreter is given the causes to work from (user, decisions 2 and 5)

`Interpreter.run` gets one more input: the causes taken. It keeps two jobs apart:
- **checking** (invalid, solved) on the groups of the cells that changed in the last wave, as today, so that a broken group is seen at once in both modes;
- **deducing** (orders) only from the causes taken.

In wave mode the causes taken are everything that happened in the last wave, so the interpreter finds what it found before [Deduction, checked by H1 and H1c].

The move of each kind of cause is in D23. The first version's moves, for a cell read with its state, were: fixed with v → "remove v" where another cell still has v; one candidate v left → "fix v" plus those removals; several candidates → "only place" for every value of its groups.

- Removals name **groups**, as in D4; the interpreter only leaves out the groups where no other cell has the value. The addresser still never reads the grid [Deduction: D4 is about the addresser, not the interpreter].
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

At calm the queue is empty, so every cell that fell to one candidate has already been fixed: a copy taken at calm holds only "several candidates" and "fixed" cells [Deduction]. An attempt still starts with "keep only {v}" on the tried cell; the tried cell's announcement then gives its losses and "X is v" (D23), which fill the attempt's queue, and the move of "X is v" fixes it. The queue of an attempt branch starts with what its first wave did (in practice the tried cell), not with every cell: its parent was at calm [Deduction].

- *Alternative*: the attempt sends "fix v" directly. One move less per attempt, and the trace shows the `assign` at once; but it changes the attempt-search spec and the tree's order differs from "only place".

### D22. The switch for the demo (user, decision 7)

`mix sudoku.solve "<81 characters>" [name] --propagation move` (default `wave`). The demo writes `hard-wave.json` and `hard-move.json` and opens both in the viewer. One row per wave stays, so move mode shows one row per move with no format change.

### D23. A cause is what happens to a cell (user, 2026-12-14, review 1.3; reverses D17's first choice and the queue order of Q1)

**The user's words:** "A cause is what happens to a cell! Either a constraint not followed, or a message back from a cell that has just mutated, changed." A move is one cause and only what follows from it. And on the order: what goes into the interpreter is "just a FIFO queue"; "placements first" is about what the interpreter produces, "nothing or a list of actions", in which placements come before eliminations, for reading: "fixing a number matters more than removing candidates". "A constraint not followed" is parked by the user; this decision covers the second part only.

**Why the first version was wrong for the user's model.** With a cell as the cause, read with its current state, the move of a cell was everything that could be deduced from it at that moment. At wave 31 of `hard-move.json`, the move of "L6C3 is 5" held "L6C3: fix 5" (nothing to remove) and also "L4C3: keep only {1}" with "remove 1 in column 3": block 4's 1 had been left with one place since wave 19, when L6C3 lost the 1; L6C3 waited as an ordinary cause, became a placement at wave 25, moved forward, and was taken at wave 31 with its old consequence [Established: replay, review 1.3].

**What the announcement carries** (user, Q7 (a)). The cell knows its state before and after the wave, so it can say what happened without the grid being kept anywhere between waves (D5) [Deduction: `CSP.Cell.react/4` holds both states]. The announcement keeps "changed" and the complete state, and adds **what happened in this wave**: the values lost, and whether the cell fell to one candidate or was fixed. The reasoning stays in `Cell.react/4`, the calculation tested without processes (D1's two layers); the receiver only collects and queues.

**The kinds of causes and their moves** (generic: nothing about Sudoku):

| Cause | Comes from | Its move | Example (hard grid) |
|---|---|---|---|
| "X is v" | X fell to one candidate, v, in this wave | "X: fix v", then "remove v" in X's groups where another cell still has v | "L6C3 is 5" → "L6C3: fix 5" (no 5 left around it at wave 31) |
| "X is fixed with v" | X is a given (start), or X received "fix v" | "remove v" in X's groups where another cell still has v | "L1C2 is fixed with 8" → "remove 8 in row 1, column 2, block 1, except L1C2" |
| "X lost the v" | X lost v in this wave; one cause per value lost (user, Q8: "the simplest for now") | for each "exactly once" rule of X's groups where v has a single possible cell Y left, not fixed and not already {v}: "Y: keep only {v}", then "remove v" in Y's groups where another cell still has v | "L6C3 lost the 1" → block 4's 1 only in L4C3: "L4C3: keep only {1}", "remove 1 in column 3, except L4C3" |

- Every order of a move carries its cause's value [Deduction from the table]. This is the property review 1.3 found broken at wave 31; task 6.6 tests it on every move.
- Q8 was answered "the simplest for now, no use case seen": one cause per value lost was taken because it keeps every move about one value and needs no second shape of cause [Original proposal - to verify]. It does not decide the parked point "can a cell lose several values in one move".
- "X is fixed with v" after a "fix": its move is almost always empty, since "fix v" left with the removals of v in the same wave; an empty move sends no wave (D18). It stays a cause anyway, so that givens and fixed cells follow one rule [Original proposal - to verify].
- Is the search for "only place" still complete? A value's possible places in a group shrink only when a cell of the group loses that value, and every loss is now a cause; so every new "only place" is looked for by the move of the loss that made it [Deduction]. The start, where nothing was lost yet, is written as events (below).

**A move lists its placements before its eliminations** (user, answer A (a) and B (a)). Placements are "fix v" and "keep only {v}"; eliminations are "remove v". The order is for reading: the cells apply every order of a wave together, and the result does not depend on the order (Apt) [Established / sourced, review §2.3]. A move stays one wave, and decision 3 (an "only place" sends its removals in the same move) stands. In wave mode, the wave's list holds every placement of the causes taken, then every elimination. The history keeps, with each recorded grid, the orders of the wave that made it, and the trace writes the steps of the cells named by placements first, in the order of the orders, then the other steps row by row. This answers the order of the lines of review 1.3 ("the eliminations come before an assign").

**Order of the queue: first in, first out** (user). No kind of cause waits before another.
- Within one wave, causes enter in the cells' order, and for one cell in the order things happened: its losses by increasing value, then "X is v" or "X is fixed with v" (user, answer C (a): "L3C8 lost the 7", then "L3C8 is 4").
- Wave 31 of the hard grid: "L6C3 lost the 1" (wave 19) is taken before "L6C3 is 5" (wave 25), as they happened; the move of "L6C3 is 5" holds only "L6C3: fix 5" [Deduction].
- "Already waiting" (Mackworth's "without adding twice what is already waiting"): the same event cannot happen twice, since a cell loses a value once, falls to one candidate once and is fixed once (candidates only shrink) [Deduction]. The queue needs no rule for it. Two causes about the same value in the same group ("L3C8 lost the 7", "L3C5 lost the 7") both stay; the second move is then often empty and sends no wave.
- No cause waits for ever: first in, first out, and each wave adds a finite number of events (Tack §5.1: FIFO avoids starvation) [Established / sourced, review §2.5].

**The start, written as events** (user, answer F (a)). Each given gives "X is fixed with v", and each cell "lost" each value its rules state that it does not have at start ("A lost the 3" in the problem A {1, 2}, B {1, 2}, C {1, 2, 3}; a Sudoku given "lost" the eight other values). Order: the cells' order, and for one cell its losses by increasing value, then "is fixed with" (the rule of answer C (a) applied to the start) [Original proposal - to verify]. In Sudoku: 27 givens give 27 "is fixed with" and 216 losses, whose moves are mostly empty and send no wave; the other cells start with 1 to 9 and give no cause. This looks for every "only place" possible at the start, by the completeness argument above [Deduction], with no special cause; the parked "a constraint not followed" (reading (a), "the givens at the start") is not needed for it.

**What remains of "current state".** A move still reads the grid when its cause is taken, not as it was when the cause happened (keeping old grids would go against D5). So the move of "L3C8 lost the 7", taken late, can find that the 7 has one place left in row 3 because other cells lost the 7 in between. The move is still about its own value and its own groups; the other losses' moves then find nothing [Deduction]. To watch in the new traces.

## Questions settled at review (user, 2026-12-14)

The user asked to keep these choices open until the review. Answers: Q1 (b) placements first, then moved by D23 to the actions of a move; Q2–Q6 the proposed answer; Q7–Q9 and the questions on D23 answered the same day (below).

**Q1. Order of the queue.** *Revised by D23: the queue is first in, first out, and "placements first" orders the actions of a move.*
- (a) First in, first out, without adding a cell twice. Mackworth's AC-3 and Tack's agenda; Tack notes FIFO avoids one rule never getting its turn [sourced, review §2.5].
- (b) **Placements first** (the user's wish of 14:34: "placements first, then plain removals"). Built in the first version on the queue (cells fixed or with one candidate left taken before the others); the user then said it was meant for the actions a move produces, not for the queue (D23).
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

**Q6. The starting queue, and a conflict with an existing scenario.** *Revised by D23: the start is written as events (Q9).* Decision 6 says the starting queue holds one cause per given. The existing generic scenario "a small problem that is not a Sudoku" has **no given**: A {1, 2}, B {1, 2}, C {1, 2, 3}, "exactly once {1, 2, 3}"; today C is fixed by "only place" in the first wave. With givens only, the queue starts empty, the waves end on calm at once, and C is found by an attempt, not by waves: the same test would give a different path in the two modes [Deduction].
- (a) **Givens first, then every other cell** (chosen for the first version). This is what the first wave did before (every cell counts as changed); in Sudoku the causes of the other cells mostly give empty moves, which send no wave (D18).
- (b) Givens only, and the generic scenario is changed (its waves end on calm, C found by an attempt). Simpler, but goal 1 ("the same tests in both modes") then holds only for Sudoku-like problems.
- (c) Givens, plus every cell whose starting candidates are fewer than its rule's values. Covers the example, but is a rule invented for it.

**Q7. How the announcement says what happened** (D23).
- (a) **The cell says it** (chosen): the values lost and what the cell became. The reasoning stays in `Cell.react/4`.
- (b) The cell sends its state before and after; the receiver works out the events. The receiver would start reasoning.

**Q8. A cell that lost several values in one wave: one cause or several?** (D23; the parked point "can a cell lose several values in one move" stays parked.) Example: L4C3 {1, 4, 6} receives "keep only {1}".
- (a) One cause per value lost, "L4C3 lost the 4", "L4C3 lost the 6" (taken: the user asked for "the simplest for now"; see D23).
- (b) One cause per announcement, "L4C3 lost the 4 and the 6".

**Q9. The starting queue** (D23).
- (a) **The start as events** (chosen): each given "is fixed with v", and each cell "lost" the values its rules state that it does not have at start.
- (b) A starting cause "everything to check" per cell, read with its current state: the old cause kept for the start; close to the parked "a constraint not followed".
- (c) Givens' "is fixed with" plus the losses of the non-given cells only: not shown complete in general [Hypothesis].

**Questions on the order (D23), answered by the user on 2026-12-14:** A, what "placements before eliminations" is for: (a) the order in which a move is written and read, one wave per move (chosen), or (b) placements sent one wave before eliminations; B, "keep only {v}" counts as a placement: (a) yes (chosen); C, order in which one wave's events enter the queue: (a) the cells' order, and for one cell its losses then what it became (chosen), or (b) what it became before its losses.

## Hypotheses, and how each is checked

- **H1. Wave mode is the same queue emptied all at once and gives exactly today's behaviour.** Checked in two steps. H1a, after the queue alone (tasks 1.x): for the four example grids and the 84 grids, the same counters (attempts, waves) and the same recorded grids wave by wave as before the change. H1b, after decisions 3–5 (tasks 2.x): same answers and same solutions; counters may differ, and the differences are listed.
- **H1c. Wave mode, with causes as events, gives exactly the behaviour recorded in `apps/sudoku/test/reference/`** (the baseline of group 3) [Deduction: wave mode takes the whole queue, so the queue's order does not matter; the order of a wave's orders does not change the grids (Apt); before D23 the interpreter looked for "only place" for every value in the groups of the cells that changed, now only for the values lost; a value whose places did not shrink in the last wave and has one place left was already found in an earlier wave, or its cell is fixed or already holds only that value, which was skipped before too; the start written as events looks at the same values as the first wave did]. Checked by `reference_test` passing **without** `RECORD_REFERENCE=1`: same answers, solutions and counters on the 84 grids, same grids wave by wave on the four example grids. If it fails, the differences are reported to the user and the reference is **not** recorded again.
- **H2. The interpreter almost does not change.** Checked by the size of the diff of `CSP.Interpreter` for the queue (tasks 1.x): one new input (the causes), checking and deducing kept apart.
- **H3. Move mode is slower.** [Hypothesis] Measured on the 84 grids with the counters (waves in total) and the time printed by `mix sudoku.solve`. Rough expectation: `hard.json` has 26 waves on its main line; in move mode its first 27 waves alone are the 27 givens' moves [Deduction]. Each wave costs one message to each of the 81 cells and 81 answers. Measured again after D23 (task 6.9).

## Risks / Trade-offs

- [Many more waves in move mode, 162 messages each] → Accepted (non-goal); measured (H3).
- [Wave mode's trace changes under Q2 (a)] → The four example traces are regenerated and the difference is described in the journal; answers are compared on the 84 grids.
- [Two cells of a group left with the same single candidate] → Not judged invalid at once (neither is fixed); each gets "fix v" and the other's "remove v" in the next wave and is left with no candidate, which is invalid one wave later [Deduction]. Same answer, one wave later.
- [A cause taken late reads a newer grid than when it happened] → Sound (candidates only shrink; Apt; review §2.3, "out-of-date only means fewer deductions"). Since D23 the move stays about its own value and groups; it may still find a consequence that also needed later losses (D23, "What remains of current state") → watched in the new traces.
- [Many more causes: one per value lost, 216 at the start of a Sudoku] → Mostly empty moves, which send no wave; the cost is interpreter runs, not messages. Measured (task 6.9).
- [Move mode's path depends on the queue order] → Expected; tests compare answers and solutions, not paths, across modes.

## Migration Plan

No data to migrate. Wave mode stays the default, so `Sudoku.solve/2` and `mix sudoku.solve` without the option behave as before, apart from the path changes of Q2 (a). Rollback: revert the change.
