# Design: first event-driven architecture

## Context

See `proposal.md` for the motivation and the vocabulary (cell, candidate, order, announcement, wave, rule).

- No code exists yet. The planned language is Elixir, which runs on the BEAM, where lightweight processes exchange messages [General knowledge].
- The user's own manual method already contains both modes of the engine: a first **scan of the whole grid**, and then **"this cell changed, so re-check what it sees"**. The second mode is the event-driven idea [Deduction].
- In the user's words, cell A **sees** cell B when they share a row, a column or a block. "Seeing" is therefore derived from the groups, and the group (the **rule**) is the basic notion [Deduction].
- The engine must know nothing about Sudoku. Sudoku is only described with the engine's words.

## Goals / Non-Goals

**Goals:**
- Fix a first shape of the solver as five parts with one role each: cell, addresser, receiver, interpreter, tree of attempts. A sixth part, the history, runs beside the solver (D10). The addresser and the interpreter are calculations, not processes (D4, D6). The tree of attempts is one process for the whole solve (D13).
- Keep two levels strictly apart. **Waves** carry certain deductions. The **tree of attempts** carries guesses. A wave never contains a guess, and the tree never sees individual orders.
- Keep cells and addresser generic. Sudoku knowledge lives only in the rules the interpreter consults.

**Non-Goals:**
- Message formats, module names, or an Elixir API.
- Efficiency. Memory use is explicitly set aside by the user.

## Overview

```
          +---------------------- TREE OF ATTEMPTS -----------------------+
          | calm and not solved -> try a value on a COPY of the cells     |
          | invalid             -> stop its receiver, cells follow (D11)  |
          +---------------------------------------------------------------+
                                       |
  labelled wave             announcements                grid
  (to all cells)            (one per cell)
+-----------+          +---------+          +----------+        +-------------+
| ADDRESSER | -------> |  CELLS  | -------> | RECEIVER | -----> | INTERPRETER |
+-----------+          +---------+          +----------+        |  (rules)    |
      ^                                          :              +-------------+
      +------------------------ new orders ------:--------------------+
                                                 :
                                                 :.....> HISTORY (beside the solver, D10)
```

Example of one wave. Cell 3.4 is solved with 7. The interpreter produces "remove 7 in row 3, column 4 and block 2, except 3.4". The addresser labels the order with the 20 cells of those groups other than 3.4, and sends the wave to all 81 cells. Cell 3.8 had {4, 7}: it answers "changed, solved with 4". Cell 3.1 answers "changed, {2, 9}". Cell 3.6, solved with 2, received the order too and answers "not changed". Every other cell answers "not changed" with its state. When the 81 answers are in, the receiver rebuilds the grid. The interpreter re-checks the groups of the cells that changed and produces the next orders, for instance "remove 4 in row 3, column 8 and block 3, except 3.8".

## Decisions

All decisions below were taken by the user during the exploration of 2026-12-11. They stay open to revision until the user validates this document.

### D1. Cells are autonomous processes that hold the truth about their own state

A cell is either "not solved, with a list of candidates" or "solved, with its value". It reacts to orders, changes its own state, and answers with announcements. Its state lives in memory.

A cell is written in **two layers** (user, 2026-12-13):
- a **calculation**: (the cell at wave n, the wave of orders) → (the cell at wave n+1, its announcement). Example: (3.8 {4, 7}, "remove {7} → 3.8") → (3.8 solved with 4, "changed, solved with 4"). It holds all the cell's reasoning and is tested without processes;
- a **process**, started with the cell's starting state, which waits for a wave, runs the calculation, sends the announcement, keeps the new state, and waits again. It only keeps the state and passes the messages. 81 processes are started for the starting grid, and 81 new ones for each copy (D9).

- *Alternative V2*, set aside: a central grid holds the truth and cells are stateless calculators. It is simpler to copy, but cells are no longer autonomous, which goes against the user's "game of life" goal.
- *Alternative*, set aside: keep cell state in a database. The user judged it overkill.
- This **reverses** the technical brief's default ("cells are not processes by default"). The user considers that default a mistake. Correcting the brief and `CLAUDE.md` is a separate step.

### D2. Rules live outside the cells and are consulted by the interpreter

A rule such as "row 3 holds each digit exactly once" is knowledge, not an actor. The interpreter uses it to turn the grid into orders. The two deductions the user uses by hand both belong to rules:
- *elimination*: a cell solved with 7 means "remove 7" from the other cells of its groups;
- *only place*: if the 7 has only one possible cell left in a group, that cell is 7. This needs the whole group, not just one cell's neighbours [Deduction].

- *Alternative R2*, set aside: rules as processes. It adds a second kind of actor without a clear need yet.
- *Alternative "cells only"* (option 1), set aside: each cell keeps a copy of its neighbours' candidates and reasons alone. "Only place" is then awkward, and cells would have to know Sudoku's law, which breaks the generic engine.
- [Deduction] This matches the classic CSP shape: unknowns (cells), constraints (rules), and a mechanism that wakes the right ones (addresser + interpreter).

### D3. Two kinds of messages: orders (in) and announcements (out)

Seen from a cell, an **order** comes in ("remove candidate 7") and an **announcement** goes out. The announcement gives two things: whether the cell **has changed** during this wave, and its **complete current state**: "changed, not solved, candidates {4, 9}" or "not changed, solved with 7". A cell left with a single candidate is solved with it.

There are **two kinds of orders**, both carrying a list of candidates (user, 2026-12-13):
- **"remove {…}"**: these candidates are impossible. Used when the solver knows what is impossible for a whole group: elimination, "remove {7} in row 3, column 4 and block 2, except 3.4".
- **"keep only {…}"**: these are the only possible candidates. Used when the solver knows what is left for one cell: only place, "3.2: keep only {7}", and the tree's attempt, "5.5: keep only {3}".

A cell that receives "keep only {7}" when it no longer has the 7 is left with no candidate, and the grid turns invalid. Both orders only ever remove candidates, so the order in which a cell applies them does not change the result (Apt, see `docs/csp-literature-review.md` 2.3) [Deduction].

- The user's reasons: "keep only {7}" is much easier to read, in the history and in the talk demo, than "remove {1}"; and tests are needed either way.
- *Alternative (a)*, set aside on 2026-12-13: a single order "remove {…}", as in Norvig's essay, where taking a value means removing all the others. It has one fewer kind of order, but the interpreter must list the other candidates, and the intent is harder to read. [Established / sourced] Gecode offers both kinds, among others ("remove a set of values", "intersect with a set of values"); see `docs/csp-literature-review.md` 2.13.
- [General knowledge] Lists leave room for stronger rules later, such as pairs: "4.4 and 6.6: keep only {2, 5}".

"Has changed" is a fact about the cell itself (in CQRS terms: an event happened, or nothing happened), not something shaped for the interpreter. Because every answer carries the complete state, the grid is rebuilt from the answers alone and never kept between waves (D5).

### D4. The addresser labels each order with its recipients

*(Name chosen by the user on 2026-12-11: "adresseur", in English "addresser"; formerly "dispatcher".)*

Before a wave leaves, it adds to each order the list of cells it applies to, using the index "which cell is in which group". An order is aimed either at **groups**, with exceptions (elimination), or at **one cell** ("3.2: keep only {7}"), which needs no translation. Example: "remove 7 → 3.1, 3.5, 6.2", "remove 2 → 5.5, 5.6". It applies no rule. The addresser is a **calculation**, not a process: orders + index → labelled wave. Each branch runs it. What is shared by all branches is the **index**, which never changes (user, 2026-12-11).

The **index** is a small piece of its own, consulted by both the addresser and the interpreter (user, 2026-12-13). It answers two questions: "which groups contain this cell?" (3.8 → row 3, column 8, block 3) and "which cells are in this group?" (row 3 → 3.1 … 3.9). The interpreter uses it to know which groups to re-check (D6); the addresser uses it to turn groups into cells. The two roles stay apart: the interpreter **decides** from the grid, the addresser **routes** without seeing the grid, like a writer and a postman using the same directory.

- *Alternative*, set aside on 2026-12-13: merge the interpreter and the addresser, since both use the index. One part less, but one part with two jobs, and the addresser would then see the grid, against the distributed spirit of D4.

The labelled wave is then sent to **all the cells** (81 in Sudoku), without waiting for any answer. Each cell keeps only the orders that carry its name, and answers **once per wave**, even if no order concerns it ("nothing changed").

The addresser **does not know the state of the grid**; it only knows who is in which group (user, 2026-12-13). The interpreter names the **groups** an order applies to, not the cells: "remove 7 in row 3, column 4 and block 2, except 3.4". The addresser turns the groups into cell names. A cell that no longer has the 7, such as 3.6 solved with 2, still receives the order and answers "not changed". The user's reason: each part keeps a clear responsibility, in a distributed spirit, as if the cells ran on separate machines and the addresser only knew who talks to whom.

- *Alternative*, set aside on 2026-12-13: the interpreter names the cells that still have the value, using the grid. The addresser would then have almost nothing left to do.
- [Deduction] The order names the cell it comes from as an exception ("except 3.4"); otherwise 3.4 would remove its own value and become empty.

- *Alternative*, set aside: send each order only to the cells concerned, with a count of expected answers. It sends fewer messages, but a cell that receives two orders in the same wave makes the counting awkward.
- *Cost*: every cell receives the whole wave. Negligible for Sudoku; to be revisited for problems with thousands of cells.

### D5. The receiver closes a wave and rebuilds the grid

It waits for **one answer from every cell**, in any order, including "nothing changed". The next wave leaves only when all answers are in. It then builds a **new grid** from the cells' states and hands it to the interpreter. This grid is a picture of one moment. The cells remain the truth (D1).

In each branch, the receiver also runs the loop: after rebuilding the grid it runs the interpreter, then the addresser, and sends the next wave to the cells. A branch's only actors are therefore its cells and its receiver (user, 2026-12-11).

Each wave says who sent it, and a cell answers the sender. A cell is not told at start whom to answer: it knows nothing about its surroundings (user, 2026-12-13). Its attachment to its receiver (D11) comes from the receiver starting its own cells.

- *Alternative*, set aside on 2026-12-13: give each cell its receiver once, when it starts. One piece of information less in each wave, but the cell would know who is around it.

### D6. The interpreter applies the rules to the grid

It takes the grid and the rules, and returns either a verdict (**invalid**, **solved**) or the next orders. If there are no orders, the waves have reached **calm**. Two deductions:
- *elimination*: a cell solved with 7 means "remove 7" in each of its groups, except that cell ("remove 7 in row 3, column 4 and block 2, except 3.4"). Turning groups into cells is the addresser's work (D4);
- *only place*: if the 7 has only one possible cell left in a group, that cell is 7: the interpreter sends "keep only {7}" to that cell (D3); if the 7 has no possible cell left, the grid is invalid. Only for rules that say each of their values appears exactly once (D16).

Losing a candidate never makes the neighbours lose **that** candidate. Example: in row 3, the 7 is only possible in 3.2 {1, 7} and 3.8 {4, 7}. If 3.8 loses the 7, then 3.2 **is** 7, and 3.8, left with {4}, is solved with 4.

The interpreter keeps nothing from one wave to the next: it is a **calculation**, not a process (grid + rules → orders or verdict), and it can be tested without processes. Each branch runs it. What is shared by all branches is the **rules**, like the addresser's index (user, 2026-12-11).

Example: branch A tests "5.5 is 7" and branch B tests "5.5 is 3". Each runs the interpreter on its own grid, with the same rules. No grid needs a branch label to find its way back.

- *Alternative*, set aside: one interpreter process shared by all branches. Every grid would need a branch label, it would become a queue if branches ran in parallel, and if it failed, every branch would fail.
- *Alternative*, set aside: one interpreter process per branch. One more actor to create and stop at each attempt, for no gain over a calculation.

The interpreter re-checks only the groups that contain a cell which **has changed** (D3). Example: if only 3.8 and 6.8 changed, it re-checks row 3, row 6, column 8 and blocks 3 and 6, not all 27 groups. This keeps the reasoning event-driven, as in AC-3 (Mackworth 1977).

- *Alternative*, set aside: re-check all groups at every wave. Simpler, but it ignores which cells changed.
- *Alternative*, set aside: only the cells that changed send their state. Fewer data, but the receiver would then have to keep the previous grid, which brings back a second, stored picture of the state.

The name "interpreter" was chosen by the user, and confirmed on 2026-12-11 over "arbiter".

### D7. Waves stop on one of three outcomes

| Outcome | Meaning | What happens next |
|---|---|---|
| **calm** | the interpreter produces no order (D6) | if not solved, try a value (tree) |
| **invalid** | e.g. a cell with 0 candidates and no value | drop the branch |
| **solved** | every cell is solved | return the solution |

These are how one branch's waves end, not the solver's final answer. The final answer is given by the tree of attempts (D12).

### D8. A tree of attempts sits above the waves

The solver tries a value only when the waves reach calm without a solution. A tree that tries every candidate *without* waves in between would be very inefficient. With waves between attempts, most branches are cut early. This is the classic approach, called MAC in the literature [Established / sourced: Mackworth 1977 §8, Norvig's essay, Tack 2009 §2.2; see `docs/csp-literature-review.md`].

### D9. Going back uses copies

Before trying a value, the solver works on a **copy** of the cells. On a dead end the copy is thrown away, and the original cells are untouched.

**How a copy is made** (user, 2026-12-13): for each attempt, the parent branch's receiver sends its cells a wave with no order, and their answers give the states to copy. The tree then starts a new branch from these states, with the tried cell receiving "keep only {value}". The cells stay the truth (D1), and this is why the parent stays alive while its children are tested (D13). The "keep only {value}" is carried as an order by the new branch's **first wave**, not applied to the copied state beforehand, so that the attempt follows the same path as every order and can be read in the history (user, 2026-12-13, task 4.5).

- *Alternative*, set aside on 2026-12-13: copy from the calm grid the parent reported, kept in the tree's notebook. It saves one wave per attempt, but the parent would no longer need to stay alive, and that kept picture would become the truth instead of the cells. It may come back later as an optimisation.

- *Alternative (a)*, rejected by the user: each cell keeps a history and rolls back.
- *Alternative (c)*, set aside by the user on 2026-12-11: take a snapshot of every cell before trying, and give it back on failure. It keeps 81 processes instead of creating new ones, but allows only one attempt at a time. In the literature both (b) and (c) are "copying" (Schulte 1999).
- Copies allow several attempts to run **in parallel** later [Deduction].

### D10. A history runs beside the solver

The **history** is a separate service. The receiver publishes each rebuilt grid, labelled with its **branch** and its **wave number**; the history records it. Nothing in the solver waits for the history or reads from it: the solver works the same whether the history is there or not. The name "history" was chosen by the user.

- Each attempt keeps the ID of its branch, as a label to find its records afterwards, not to rebuild anything.
- The history is **never** the way back. Going back uses copies (D9). Using the history to restore a branch would make the solver depend on it, and would be close to alternative (a), rejected.
- The records form a **tree**, like the attempts: each wave belongs to a branch, and each branch starts from a parent branch.
- Uses: replaying a solve wave by wave (talk demo), finding the wave where a grid became invalid, and checking that candidates only shrink from one grid to the next (an invariant of the technical brief, §10) [Deduction].
- This is not the "full history replay" idea of the technical brief (§7): nobody replays the history to compute anything.

### D11. The tree of attempts stops a dropped branch, in one gesture

A branch is made of its cells and its receiver (D5). The cells of a branch are **attached** to their receiver: when the receiver stops, its cells stop with it. When a branch turns invalid, its receiver tells the tree of attempts, and the tree stops that receiver; its cells follow. When a solution is found, the tree stops every branch still alive in the same way. The one that creates a branch is the one that stops it (user, 2026-12-11).

Each receiver is also **attached to the tree of attempts**: if the tree fails, everything stops with it, and no branch is left orphaned (user, 2026-12-11).

Example: branch "5.5 is 3" turns invalid at wave 3, because 2.5 has no candidate left. The tree stops the branch's receiver, and the 81 cells of the branch stop with it. The tree then tries "5.5 is 7".

- *Alternative A*, rejected: the receiver stops its own cells on "invalid". It cannot handle the end of the solve, because it does not know when another branch finds the solution.
- *Alternative D*, rejected: cells stop themselves after a time without orders. A parent branch's cells wait legitimately while its children are tested. They would stop, and going back to the parent would break. No delay is right.
- [General knowledge] Elixir offers this attachment natively.
- How (user, 2026-12-13, task 3.4): each cell is linked to the receiver that starts it, and a receiver is **always stopped with the reason `:shutdown`**, which the link passes on to its cells. A process that ends with the reason `:normal` does not pass its stop on through a link, so a receiver that ended normally would leave its cells running [General knowledge, checked by a test]. Alternatives set aside: the receiver stops its own cells before ending (close to alternative A); a supervisor per branch (one more actor per branch).
- Checks for the tests: at the end of a solve, no cell is still alive; if the tree fails, no cell or receiver is left running [Deduction].

### D12. The tree of attempts gives the solver's final answer

How a branch's waves end (D7) is not the solver's final answer. The final answer is about the whole solve, and only the tree of attempts can give it, because only the tree sees every branch (user, 2026-12-11).

| Final answer | Meaning | Sudoku example |
|---|---|---|
| **solution** | a branch is solved | the 81 cells are solved |
| **no solution** | every branch turned invalid and nothing is left to try | a grid with a typo that makes it impossible |
| **limit reached** | the budget of attempts ran out before a solution was found or proved impossible. It means "I don't know", not "impossible" | the same impossible grid, with a budget of 1,000 attempts that runs out first |
| **interrupted** | someone outside asked the solver to stop | the user presses "stop" during the talk demo |

- The limit counts **attempts**, not time: the same grid gives the same answer on any machine, which makes it testable. A time limit may come later.
- With **solution**, the solver returns the solved grid and its **counters** (user, 2026-12-11, 2026-12-13).
- With **no solution**, **limit reached** and **interrupted**, the solver returns the answer and its counters, but no grid. A partial grid could be mistaken for a solution, and the grids are in the history anyway (D10).
- In every case, the tree stops all the branches still alive, as in D11.

**The counters** (name chosen by the user, "compteurs", 2026-12-13) are one structure that the tree of attempts fills as the solve goes and returns with every final answer except "model error". It can gain new fields later without changing the rest of the solver. Its first fields:

| Counter | Example |
|---|---|
| attempts (branches created) | 14 |
| branches dropped | 13 |
| waves in total, over all branches | 112 |
| waves of the winning branch, from the start to the solution | 9 |
| deepest level reached in the tree | 4 |
| for each dropped branch: its depth in the tree and its number of waves | "5.5 = 3": depth 1, 3 waves |

The counters hold only what can be counted simply **during** the solve. Finer analyses are made **afterwards** from the history (D10), so that the tree does not become an analysis tool.

- *Alternative*, set aside on 2026-12-13: only two numbers, attempts and total waves. Too little to see how many possibilities were lost, and how deep or how late branches were dropped.
- *Alternative*, set aside: a limit on the number of waves per branch. It is not needed: the waves of a branch always end, because candidates only shrink and there is a finite number of them [Deduction].
- The technical brief (§10, item 10) also asks for **model error**. It is answered before the tree starts, by the entrance check (D15).

### D13. The tree of attempts is one process that keeps a notebook of the branches

The tree of attempts is a **single process** for the whole solve (user, 2026-12-11). It keeps a **notebook** of the branches:
- for each branch: its receiver, its parent branch, the cell being tried, and the values still to try;
- the number of attempts made so far, for the limit (D12).

It is the only place that sees every branch. That is why it can give the final answer (D12), stop every branch still alive (D11), and hear "stop" from outside at any time (interrupted, D12).

Example: the waves of the starting grid reach calm, and cell 5.5 still has {3, 7}. The tree writes in its notebook "branch 1: child of the start, tries 5.5 = 3, 7 left to try", copies the cells, sends "keep only {3}" to the copy of 5.5 (D3), and starts the branch. At wave 3, branch 1 turns invalid. The tree stops it (D11), crosses it out, and starts branch 2, "5.5 = 7", from a new copy of the start.

While a child branch is tested, its parent stays alive and waits, because its cells will be copied again for the next value. The notebook keeps the link to it.

How the tree goes through the attempts (user, 2026-12-11, validated from the attempt-search spec):
- the values of the chosen cell are tried **one at a time, in increasing order**, so that the same grid always gives the same attempts. Attempts in parallel (D9) are left for later;
- each new branch counts as **one attempt**; this is what the limit counts (D12);
- when every value of the chosen cell has failed, the parent branch is invalid in turn, and the tree goes back one level. When the starting branch fails, the answer is "no solution".

- *Alternative B*, set aside: one process per node of the tree, each creating its own children. Nobody sees every branch, so the attempt count, the final answer and "stop everything" would have to travel from node to node.
- *Alternative C*, set aside: no process; whoever calls "solve" runs the tree. While it waits for the waves it cannot hear "stop", and the receivers would be attached to a process that does not belong to the solver.
- [General knowledge, not checked in the literature review] Classic solvers also keep search as a component separate from propagation.

### D14. Which cell to try when the waves reach calm

When a branch reaches calm without a solution, the tree of attempts chooses the cell to try (user, 2026-12-11):
1. the cell with the **fewest candidates** (the user's manual rule, called MRV in the literature [General knowledge]);
2. on a tie, the cell that **sees the most solved cells**. "Sees" comes from the rules: two cells see each other when they share a rule (Context);
3. on a further tie, the first cell in the cells' order, so that the same grid always gives the same attempts (proposal by Claude, validated by the user).

Example: 4.4 and 7.2 both have {3, 8}. 4.4 sees 15 solved cells, 7.2 sees 9. The tree tries 4.4.

The choice rule is **isolated in one replaceable place**, so that it can be changed without touching the rest of the solver, for instance to compare it with the classic tie-break below (user, 2026-12-11).

- *Alternative*, set aside: a rule based on unsatisfied rules, suggested earlier by the user.
- [General knowledge, not checked in the literature review] The classic tie-break after MRV counts the **unsolved** cells seen, the opposite of rule 2. Which one works better on Sudoku is left to the benchmarks [Hypothesis].

### D15. An entrance check rejects a malformed problem before anything starts

Before any cell, receiver or tree is created, an **entrance check** reads the problem once and returns either "OK" or the list of problems found (user, 2026-12-11). It is a calculation, not a process, and it can be tested without processes.

It checks the **form** of the problem, not its content. For example:
- every cell is named once;
- every rule names cells that exist;
- every starting value is one of the allowed values;
- every kind of rule is known to the interpreter.

The exact list is fixed in the specs.

If a problem is found, the solver answers **model error** with the list of problems. No counts are returned, because nothing has run.

| Situation | Answer |
|---|---|
| a rule names cell 10.3, which does not exist | **model error** (entrance check) |
| a starting value is 12 | **model error** (entrance check) |
| two 5s in the same row at the start | **no solution** (D12): the question makes sense, and the answer is no |

The check runs **once**. The form never changes during a solve, and copies (D9) are made from cells that already passed it. The content of the grid is checked at every wave by the interpreter (D6, D7): that is a different question ("does this branch still hold?" rather than "does the question make sense?").

- *Alternative B*, set aside: whoever trips over the error during the solve stops, and the tree answers "model error". The error comes late, after processes are created; an error in a rule that is never re-checked can go unseen; and a crash caused by the model looks like a solver bug.
- *Alternative C*, set aside: no check. It goes against the technical brief (§10, item 10).
- A crash caused by a bug in the solver during a solve is not a model error. It is not covered here.

### D16. Two kinds of rules: "no value twice" and "exactly once"

*(Decided by the user on 2026-12-13, during task 2.5.)*

"Only place" is sound only when every value of a group must appear in it. In Sudoku it must (9 cells, 9 digits), but "no value twice" alone does not say so. Example: A {1, 2}, B {1, 2}, C {1, 2, 3, 4} with "no value twice": the 3 has only one possible place, C, yet C may be 4 [Deduction].

The user's view: "each value appears once" is a **construction rule** of the problem, to be **stated** in the model with the other rules, not inferred inside the engine. So there are two kinds of rules:
- `:all_different`, "no value twice": gives elimination only;
- `:exactly_once`, "each of these values exactly once": the rule carries its **values** (row 3: {1..9}); it gives elimination, only place, and "invalid" when a value has no possible cell left. The entrance check (D15) rejects an `:exactly_once` rule whose number of values differs from its number of cells.

Stating a law (the model) is kept apart from knowing how to deduce from it (the interpreter, one piece of reasoning per kind). The law is stated **rule by rule**, not once for the whole grid, so that one grid can mix both kinds (e.g. Killer Sudoku cages: no repeated digit, but not every digit) [Deduction].

The 27 Sudoku rules are `:exactly_once` with values 1 to 9. The small problem A, B, C {1, 2}, {1, 2}, {1, 2, 3} uses `:exactly_once` {1, 2, 3}; A, B, C each {1, 2} (no solution) keeps `:all_different`.

- *Alternative*, set aside: one kind only, and the engine counts. When a group's remaining values are as many as its cells, each must appear, so only place applies. Always sound and cheaper, but the law is written nowhere.
- *Alternative*, set aside: the rule's values deduced from its cells' starting candidates. Nothing more to write, but the list is stated nowhere.

## Risks / Trade-offs

- [Each attempt creates a new set of cell processes] → Accepted for now (memory set aside). Measure it later with benchmarks.
- [A wave can hang if a cell never answers] → Every cell answers every wave, even with "nothing changed"; the receiver always knows how many answers to wait for: one per cell (D4, D5).
- [A cell receives two orders in the same wave] → *Resolved by D4*: a cell receives the whole wave in one message and answers once.
- [Two cells solved with the same digit in the same group during one wave] → The interpreter must detect it as **invalid** when it reads the grid [Deduction].
- [A dropped branch leaves its cells running] → *Resolved by D11*: the tree stops the branch's receiver, and its cells stop with it.
- [Cells as processes may be slower than a single-loop design] → Not a goal now; the literature review and later benchmarks will tell.

## Open Questions

These must be settled before the specs are written:

1. *Resolved on 2026-12-11*: copy (D9).
2. *Resolved on 2026-12-11 by D5 and D6*: the interpreter keeps no image of the grid between waves; the receiver rebuilds the grid from the cells' states at every wave.
3. *Resolved on 2026-12-11 by D14*: fewest candidates, then most solved cells seen, then the cells' order.
4. *Resolved on 2026-12-11 by D13*: the tree of attempts is one process for the whole solve, with a notebook of the branches.
5. *Resolved on 2026-12-11*: the receiver exists once per branch (D5). The addresser and the interpreter are calculations run in each branch (D4, D6). Only the index and the rules are shared.
6. *Resolved on 2026-12-11 by D15*: an entrance check, run once before anything starts, answers "model error" with the list of problems.
