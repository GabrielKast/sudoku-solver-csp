# CSP literature review — for the change `first-event-architecture`

Status: **review, not a decision.** Nothing here changes `design.md`. Proposed changes to the design will come later, one at a time, after the user validates this review.

Date of consultation: 2026-12-11.

## How the sources were consulted

- Papers: the PDF was downloaded from the URL given below and read as text extracted with `pdftotext`. The Mackworth PDF is an old scan, so some words were garbled by OCR, but the algorithms and arguments are readable.
- Repositories: shallow clone of the default branch, then reading of the README, the docs and the main source files. The commit is given for each one.
- **Read in full or almost in full:** Mackworth 1977, Régin 1994, Schulte 1999, Norvig's essay, Bittner & Oosting 2011.
- **Read in part:** Apt 1999 (intro, §2 generic algorithms, Theorem 11), Tack 2009 (§2.1–2.2, §3 remarks, §5 intro, §5.1, §5.2, §5.5, digression "variable-centered propagation", §6.1, §12.2), Russell & Norvig **2nd edition**, chapter 5 (variable/value ordering, forward checking, arc consistency, Alldiff).
- **Not accessible:** Schulte 2002, *Programming Constraint Services* (Springer LNCS/LNAI 2302, behind a paywall). His 2000 PhD thesis has the same title and is free, but it was **not read**.
- **Not consulted:** later editions of Russell & Norvig, the *Handbook of Constraint Programming* (Rossi, van Beek, Walsh 2006), and the distributed-CSP literature (see "What is missing").

Epistemic tags are the ones from `CLAUDE.md`. Here **[Established / sourced]** always means "I read it in the source named next to it".

---

## 1. Your words and the literature's words

The same ideas have different names in the papers. This table is a bridge, not a glossary to learn: the design keeps **your** words.

| Your word (design.md) | Word in the literature | Sudoku example |
|---|---|---|
| cell | variable | cell 3.4 |
| candidates of a cell | domain | cell 3.4 has {2, 7, 9} |
| rule | constraint (here: *all-different*, "Alldiff") | "row 3 holds no digit twice" |
| order "remove candidate 7" | domain reduction, pruning, *eliminate* (Norvig) | 7 is removed from cell 3.8 |
| announcement "I lost the 7" | event "domain changed" (Tack: `dmc`) | cell 3.8 went from {4,7} to {4} |
| announcement "I am solved with 4" | event "assigned" (Tack: `asn`) | cell 3.8 is now 4 |
| elimination (by hand) | naked single; forward checking | 3.4 = 7, so remove 7 from its 20 neighbours |
| only place (by hand) | hidden single | in block 2, only cell 1.5 can still hold 3, so 1.5 = 3 |
| the dispatcher's "which cell is in which group" | dependency index, subscriptions (Tack: `deps`) | cell 3.4 → row 3, column 4, block 2 |
| waves until calm | propagation to a **fixpoint** | nothing changes any more after a full wave |
| invalid | failure, wipe-out, contradiction | a cell has no candidate left |
| tree of attempts | search tree, branching, case analysis | "try 7 in cell 5.5" |
| going back by copy (your choice b) | copying | work on a copy, throw it away on a dead end |
| a cell keeps a history and rolls back (option a) | trailing | the cell remembers "I had {4,7}" and restores it |
| choose the cell with fewest candidates | MRV ("minimum remaining values", "fail-first") | pick the cell with 2 candidates before the one with 5 |

---

## 2. Source by source

### 2.1 Mackworth, "Consistency in Networks of Relations", *Artificial Intelligence* 8(1):99–118, 1977

URL: <https://www.cs.ubc.ca/~mack/Publications/AI77.pdf>

**What it really says**
- [Established / sourced, §3] Plain backtracking (try values one after another, go back on failure) "thrashes": it rediscovers the same dead end many times. Mackworth names three causes and three remedies: node, arc and path consistency.
- [Established / sourced, §4] *Arc consistency* in plain words: for each candidate of a cell, the other cell of the rule must still have at least one compatible candidate. If not, remove the candidate.
- [Established / sourced, §6] Three algorithms. **AC-1** re-checks *everything* after any change, until a full pass changes nothing. **AC-3** keeps a queue and re-checks *only what touches the cell that changed*, without adding twice what is already waiting. **AC-2** (from Waltz) uses **two lists**: the current one `Q` and the next one `Q'`. The text speaks of a "spreading wave of arc revision" that starts from one cell and spreads outwards.
- [Established / sourced, §8] "Alternation of constraint manipulation and case analysis": propagate, then split the problem into cases by adding one case to **each of p copies of the network**, then propagate again in each copy.

**What it does not say**: nothing about processes, Sudoku, or how to choose which cell to split on.

**Impact on your architecture**
- [Deduction] AC-1 is "sweep everything" (architecture A in the brief). AC-3 is "re-check only what the change touches", the event-driven idea.
- [Deduction] Your **waves** are very close to AC-2: one list for this wave, one list for the next wave. The word "wave" is even in the paper. That is a good sign: the idea is old and known to work.
- [Deduction] §8 supports D8 (waves between attempts) and D9 (case analysis on **copies**), already in 1977.

### 2.2 Régin, "A Filtering Algorithm for Constraints of Difference in CSPs", AAAI-94, pp. 362–367

URL: <https://www.dcs.gla.ac.uk/~pat/cpM/papers/allDiff/ReginAAAI-1994.pdf> (scan of the conference paper)

**What it really says**
- [Established / sourced, Introduction] Splitting an all-different rule into pairs ("3.1 ≠ 3.2", "3.1 ≠ 3.3", ...) is weak: a pair rule removes a value from one cell **only when the other cell is solved**.
- [Established / sourced, Fig. 1] Example: x1 ∈ {a,b}, x2 ∈ {a,b}, x3 ∈ {a,b,c}. Looking at the rule as a whole proves x3 = c. Looking at pairs proves nothing.
- [Established / sourced, Theorem 1 and §4] The paper gives an algorithm that finds **every** removal the whole rule allows ("generalized arc consistency"), using matching in a bipartite graph (cells on one side, digits on the other). Cost is O(p²d²) for p cells and d values.

**Sudoku translation** [Deduction]: in row 3, cells 3.1 = {4,7}, 3.2 = {4,7}, 3.5 = {4,7,9}. No cell is solved, so **elimination** does nothing. **Only place** does nothing either (4, 7 and 9 each have several places). Régin's algorithm sees that 4 and 7 are "used up" by 3.1 and 3.2, so 3.5 = 9. Sudoku players call this a *naked pair*.

**Impact on your architecture**
- [Deduction] Your two hand rules (elimination + only place) are **weaker** than what a rule can deduce in theory. That is fine: Norvig and Bittner show they plus attempts solve every puzzle (see 2.6 and 2.9).
- [Deduction] D2 (rules outside the cells, used by the interpreter) is what makes a stronger rule possible later **without touching cells or dispatcher**: only the rule's reasoning changes.
- [Deduction] Every strong rule needs to see **all the candidates of the whole group**, not one cell. This bears on open question 2.

### 2.3 Apt, "The Essence of Constraint Propagation", *Theoretical Computer Science* 221, 1999

URL: <https://arxiv.org/abs/cs/9811024> (arXiv version, 1998)

**What it really says**
- [Established / sourced, abstract and §1] Many propagation algorithms (AC-3, Waltz, ...) are instances of one generic loop, "chaotic iteration".
- [Established / sourced, §2.2, algorithm CI] The generic loop: take any pending function, apply it; **if something changed, add back the functions that depend on what changed**. This is the event-driven loop in its most abstract form.
- [Established / sourced, Theorem 11] If each step only **removes** possibilities (in plain words: candidates are never added back during propagation) and domains are finite, then (i) the loop always ends, and (ii) it always ends on **the same result, whatever the order** in which functions were applied.
- [Established / sourced, §1] Idempotence ("applying a rule twice in a row gives nothing new") is **not** needed for correctness.

**Impact on your architecture**
- [Deduction] This is the theoretical guarantee your waves need. In a wave, cells answer in any order and the receiver collects announcements in any order. Apt shows that the order does not change the final grid at calm, **provided candidates are only ever removed during propagation**.
- [Deduction] Apt's loop applies one function at a time; a wave applies many at once. In your design an order only **removes** candidates, and removals commute: removing 7 and then 4 gives the same cell as removing 4 and then 7. So a wave gives the same result as some one-at-a-time order, and Theorem 11 applies.
- [Deduction] It also settles the risk "a cell receives two orders in the same wave": order does not matter for the result. Only the **counting** of answers matters (D4/D5).
- [Deduction] Important for open question 2: a deduction made from a slightly **out-of-date** picture stays correct. If the interpreter thinks 7 can only go in cell 1.5 in block 2 while the real candidates are even fewer, then 7 can go in 1.5 **or nowhere**. "1.5 = 7" is either right or leads to "invalid", which is also right. Out-of-date only means "fewer deductions this wave", and the next wave catches up.

### 2.4 Schulte, "Comparing Trailing and Copying for Constraint Programming", ICLP 1999, pp. 275–289

URL: <https://www.ps.uni-saarland.de/Publications/documents/Schulte_99a.pdf>

**What it really says**
- [Established / sourced, §1–2] Three ways to go back: **copying** (copy before changing), **trailing** (record each change so it can be undone) and **recomputation** (redo from an earlier copy).
- [Established / sourced, §2 "Expressiveness"] With copying, several nodes of the tree are available **at the same time**: needed for parallel or concurrent search. With trailing, only one node at a time.
- [Established / sourced, §3] Copying concerns the *data*; trailing concerns every *operation* that changes data. With trailing, "all operations are search-aware". With copying, search is an independent ("orthogonal") concern. Mozart was first built without search, and search was added later.
- [Established / sourced, abstract, §9] On the measured benchmarks, copying is competitive in speed. It needs more memory, and recomputation reduces that memory.
- [Not accessible] The 2002 book was not consulted (see above).

**Impact on your architecture**
- [Deduction] Your choice D9 (copy) is the literature's "copying". Your rejected option (a) "each cell keeps a history" is "trailing". Your option (c) "snapshot then give back" is **also copying**: a copy is taken at the attempt and restored on failure. The real difference between (b) and (c) is not copy versus no copy. It is: **can several attempts exist at the same time?** With (b), yes. With (c), the 81 processes are reused, so one attempt at a time.
- [Deduction] Schulte's argument "search stays independent of operations" matches what you want: cells do not need to know about attempts.
- Recomputation (copy only at some levels, redo the guesses in between) is a third option nobody had listed. It only matters for memory, which you set aside.

### 2.5 Tack, *Constraint Propagation — Models, Techniques, Implementation*, PhD thesis, Saarland University, 2009

URL: <https://www.gecode.org/papers/Tack_PhD_2009.pdf>. This is the architecture of Gecode.

**What it really says**
- [Established / sourced, §2.1] The thesis's first example **is Sudoku**: 81 variables with domain {1..9}, and 27 all-different rules.
- [Established / sourced, §2.2] "A propagation-based constraint solver interleaves constraint propagation with search": compute the fixpoint, then split into sub-problems.
- [Established / sourced, §5.1] An **agenda** (to-do list) holds the rules that may not be at their fixpoint. Invariant: everything **not** on the agenda is at its fixpoint. Propagation stops when the agenda is empty (calm) or a domain is empty (invalid). FIFO order avoids "starvation" (one rule never getting its turn). Priorities can run cheap rules first.
- [Established / sourced, §5.2, Ex. 5.7] An **event** describes how a variable changed. Typical events: `asn` (the variable became assigned) and `dmc` (its domain changed). Only rules that asked for that event are scheduled.
- [Established / sourced, digression in §5.5] Some solvers (ILOG Solver, CHOCO, Minion) keep an agenda of **changed variables** rather than of rules. This is "variable-centered propagation". Its advantage: the rule knows *which* variable changed and can update its reasoning instead of redoing it all.
- [Established / sourced, §6.1] Gecode uses **copying** (with recomputation). "There is in fact more to backtrack than just the variable domains": the queues, the dependencies and the rules' internal data also belong to the state of a node. Copying suits concurrent search.
- [Established / sourced, §3 remarks] In Saraswat et al. (1991), cited by Tack, **rules (propagators) are modelled as concurrent processes**, not variables.
- [Established / sourced, §12.2] In 2009, running propagation itself in parallel was "largely unexplored".

**Impact on your architecture**
- [Deduction] Your two kinds of announcement, "I lost the 7" and "I am solved with 7", are exactly Tack's `dmc` and `asn` events. This is a strong confirmation of D3.
- [Deduction] Your design is close to "variable-centered propagation": the interpreter learns *which cell* changed and *what it lost*. That is exactly what "only place" needs: "cell 3.8 lost the 7, so where can 7 still go in row 3, column 8 and block 3?".
- [Deduction] The agenda invariant gives a precise meaning to **calm**. A wave where no cell changed is calm **only if** every change in the previous waves made the interpreter re-check every rule that contains that cell. This is a property to write in the spec.
- [Deduction] §6.1 answers part of open question 5. Everything that has **state** in a branch must be per branch: cells, the receiver's expected count, the interpreter's picture and its pending orders. The group index ("which cell is in which group") never changes and can be shared.
- [Deduction] Divergence, not contradiction: in the sources that use processes (Saraswat, Oz/Mozart via Tack), the processes are the **rules**, not the variables. Your D1 makes the **cells** the processes and keeps rules as knowledge. No source I read says that is wrong, and none describes it either.

### 2.6 Norvig, "Solving Every Sudoku Puzzle" (essay)

URL: <https://norvig.com/sudoku.html>

**What it really says**
- [Established / sourced, "Constraint Propagation"] Two strategies: "(1) If a square has only one possible value, then eliminate that value from the square's peers. (2) If a unit has only one possible place for a value, then put the value there." These are **your elimination and only place**, word for word.
- [Established / sourced] "The fundamental operation is not assigning a value, but rather eliminating one of the possible values". Assigning d means "eliminate every other value". This is your order "remove candidate 7".
- [Established / sourced] Easy puzzles are solved by (1) and (2) alone. On the 95 hard ones, on average 64 possibilities are tried, and never more than 16 cells are searched.
- [Established / sourced, "Search"] Depth-first search: "first make sure we haven't already found a solution or a contradiction", choose a cell, try each value, propagate. Norvig **copies** the grid at each attempt: "To avoid bookkeeping complications, we create a new copy of values for each recursive call to search. This way each branch of the search tree is independent". The alternative (undo changes) "is complicated when each assignment can lead to many other changes via constraint propagation".
- [Established / sourced] Cell choice: "minimum remaining values" (the cell with fewest candidates). Value order: numeric.
- [Established / sourced, "Analysis"] Warning: one generated puzzle took 188 s, and another 1439 s. Both were **not** real Sudokus: one had several solutions, the other had none. With a random value order, the first was solved in under 0.02 s in 27 of 30 runs, and took about 190 s in the other 3.
- [Established / sourced] Corpus files: 50 easy, 95 hard, 11 "hardest", plus random puzzles.

**Impact on your architecture**
- [Deduction] Confirms D2 (your two hand rules are the classic pair), D7 (stop on solution or contradiction), D8 (attempts only after propagation) and D9 (copy, with the same reason you gave).
- [Deduction] Norvig propagates "depth-first": each elimination immediately calls the next. Your waves go "breadth-first", one ring at a time. By Apt (2.3), both end on the same grid at calm.
- [Deduction] Gives a ready-made test corpus. It also warns that puzzles with **no** solution or **several** solutions are the slow cases. Those belong in the tests and the benchmarks.

### 2.7 Russell & Norvig, *Artificial Intelligence: A Modern Approach*, CSP chapter

URL: <https://aima.eecs.berkeley.edu/~russell/aima/2nd-ed/newchap05.pdf>. This is the **2nd edition**, chapter 5, as posted on the authors' site. Later editions were **not** consulted.

**What it really says**
- [Established / sourced, "Variable and value ordering"] **MRV**, also called "most constrained variable" or "fail-first": pick the cell with the fewest legal values. It is 3 to 3,000 times better than plain backtracking on their benchmarks. If a cell has 0 values, MRV picks it at once and the failure is seen immediately.
- [Established / sourced] **Degree heuristic**: pick the variable involved in the most rules with *other unassigned* variables. It is "useful as a tie-breaker" for MRV.
- [Established / sourced] **Least-constraining value**: for the chosen cell, try first the value that removes the fewest candidates from its neighbours.
- [Established / sourced, "Forward checking"] After assigning a variable, remove its value from its neighbours. This is your elimination.
- [Established / sourced, "Arc consistency"] Propagating after **each** attempt is called **MAC** (Maintaining Arc Consistency). It must be repeated "until no more inconsistencies remain", with AC-3 and its queue.
- [Established / sourced, "Handling special constraints"] Cheap check for Alldiff: if m cells share fewer than m possible values in total, the rule is violated.

**Impact on your architecture**
- [Deduction] D8 has a name in the literature: MAC.
- [Deduction] Open question 3: your manual rule (fewest candidates) is MRV, the standard default. Your other idea (a rule based on *unsatisfied constraints*) is close to the degree heuristic. R&N present it as a **tie-breaker** for MRV, not a replacement.
- [Deduction] The Alldiff pigeonhole check is a cheap way to see **invalid** earlier. Example: in block 5, cells 4.4, 4.5 and 5.4 only have {2, 6} between them, which is three cells for two digits.

### 2.8 Lakret/csp (Elixir) — commit `f6c3a4a`, 2023-03-14

URL: <https://github.com/Lakret/csp>

**What the code really does** [Established / sourced, code read]
- Purely functional: the problem is a struct `%Csp{variables, domains, constraints}`, and domains are lists in a map. **No process** (no `spawn`, `GenServer`, `send` or `receive` in `lib/`).
- Rules are predicates `{[vars], fn values -> boolean end}`. The Sudoku model (`problems.ex`) turns each row, column and block into **pairwise** "≠" rules. There is no "only place" and no global all-different.
- `AC3.solve` is a real AC-3 with re-queuing of affected rules. It **ignores rules of arity > 2**.
- `AC3.reduce`, used inside backtracking, does a **single pass** over the rules. Its own doc says it "doesn't attempt to track affected constraints when reducing some constraint's domain". So during search, propagation does **not** go to the fixpoint.
- Backtracking with selectable cell choice: `:take_head`, `:minimum_remaining_values` or a custom function. There is also min-conflicts with tabu search (local search), and benchmarks under `benches/`.
- Going back costs nothing extra: maps are immutable, so each branch keeps its own version. This is copying, done for free by the language.

**Impact on your architecture**
- [Deduction] It is a useful reference for "the classic functional Elixir shape" (architecture A/B in the brief), **not** for your design: no processes, no events, no waves.
- [Deduction] It shows two weaknesses to avoid. Pairwise rules miss "only place" (Régin, 2.2), and a single pass during search is not calm.
- [Deduction] Being purely functional, it could serve as an **independent oracle** in differential tests. That would need a check that its results are correct, which it does not prove on its own.

### 2.9 Bittner & Oosting, "Implementing a CSP Solver for Sudoku", 2011

URL: <https://dfsxpertsys.com/downloads/ARAI-Sudoku-CSP-Bittner-Oosting2011.pdf>

**What it really says** [Established / sourced]
- Backtracking with MRV plus Sudoku-specific techniques: naked single (= your elimination), **hidden single (= your only place)**, full house, naked/hidden pairs, hidden triples, locked candidates and X-wing.
- The solver **copies** the cells before each attempt (Fig. 6, line 8: `tmp-vars := copy(csp-vars)`).
- The techniques "have an implicit knowledge of these constraints": the solver is **Sudoku-specific**, and the rules are not explicit.
- On the measured puzzles, naked single is used 57–67% of the time and hidden single 17–18%. Search is about 5–9% of the steps. The rare complex techniques "can very well be substituted with a backtracking search procedure".
- The degree heuristic is "not useful in the case of Sudoku: all variables participate in the same number of constraints".

**Impact on your architecture**
- [Deduction] Your two rules cover about 75–85% of the deductions in their statistics. The rest is handled by attempts. That supports starting with just those two.
- [Deduction] It confirms copy (D9) and "propagate, then try" (D8).
- [Deduction] It is the counter-example to your generic goal: there, Sudoku knowledge is everywhere. Your D2 (rules as separate knowledge) is the opposite choice.
- [Deduction] On open question 3: the *static* degree (number of groups) is the same for every cell (3 groups, 20 neighbours), so it cannot break ties. Only a *dynamic* degree (neighbours still unsolved) can.

### 2.10 mkbabb/csp-solver (Rust) — commit `65804fa7`, 2026-11-05

URL: <https://github.com/mkbabb/csp-solver>

**What the repo really does** [Established / sourced, README, `docs/algorithms.md`, `solver/search.rs`]
- One generic engine serves five puzzles: Sudoku, Futoshiki, Thermo, Killer and KenKen.
- AC-3 with a worklist of **rules** (a bitset of rule numbers). When a rule changes something, only the rules sharing a variable with it are re-queued.
- Global all-different from Régin 1994 (matching plus strongly connected components) is on by default.
- Going back uses a **trail** (`Trail::undo_to`). The docs report a past bug: one path did not record its changes on the trail, which produced false "no solution" answers.
- One test checks that the **set of solutions is identical** across 12 combinations of propagation strength and cell choice.
- Cell choice: `FailFirst` (= MRV) by default, and a `Mrv` variant equal to domain size divided by a fixed degree.
- Interesting for the talk: difficulty grading deliberately uses a **weaker** propagation, because its backtrack count "tracks human-perceived difficulty".

**Impact on your architecture**
- [Deduction] It shows that the generic engine with Sudoku as one model works in practice, with several puzzles on one core.
- [Deduction] The trail bug illustrates Schulte's point (2.4): trailing makes every operation responsible for search. It is an argument for your copy choice.
- [Deduction] The "same solutions across all combinations" test is a concrete model for the differential tests planned in `CLAUDE.md`.

### 2.11 Other repositories (brief §12, §16)

Only skimmed. These are not read in full and are not reviewed in depth.
- **mguenther/csp-solver-scala** (commit `7b80e15`, 2016): functional, immutable `Assignment`, forward checking, MRV, only `AllDiff`. Inspired by Russell & Norvig. Copying by immutability. [Established / sourced, README]
- **Abdo-Anwar/sudoku-csp-solver** (commit `f19bbe6`): Python, AC-3 with a `deque`, MRV, `deepcopy`. [Established / sourced, grep only]
- **Jayraj69/Sudoku-csp-solver** (commit `20038e5`): Python, BT, MRV, MRV+degree, forward checking and MAC side by side, undo by marks (a trail). [Established / sourced, module docstring and grep only]

### 2.12 Distributed CSP — Yokoo et al. 1998; Yokoo & Hirayama 2000

Added on the user's request after the first version of this review.

URLs: Yokoo, Durfee, Ishida, Kuwabara, "The Distributed Constraint Satisfaction Problem: Formalization and Algorithms", *IEEE TKDE* 10(5):673–685, 1998, <https://jmvidal.cse.sc.edu/library/yokoo98a.pdf>. Yokoo & Hirayama, "Algorithms for Distributed Constraint Satisfaction: A Review", *Autonomous Agents and Multi-Agent Systems* 3:185–207, 2000, <https://jmvidal.cse.sc.edu/library/yokoo00a.pdf>.

Read: the review §1–§6.1 in full. In the 1998 paper, the assumptions and the footnotes on termination.

**What it really says**
- [Established / sourced, review §3] "A distributed CSP is a CSP in which the variables and constraints are distributed among automated agents." Agents only talk by **messages**. Delivery time is finite but random, and between two given agents messages arrive in the order they were sent.
- [Established / sourced, review §5; 1998 paper] To describe the algorithms, the authors assume that **"each agent has exactly one variable"**. So agent = variable. This is the closest thing in the literature to "a cell is a process".
- [Established / sourced, review §5, assumption 3] They also assume that "each agent knows all constraint predicates relevant to its variable": **the rules are inside the agent.** [Established / sourced, review §4] One cited model (resource allocation) does it the other way: there, the agent "does not have knowledge about the constraints associated with its variable" and "must communicate with constraint agents".
- [Established / sourced, review §3] The motivation is **not speed**. Knowledge is *already* spread among agents owned by different people or organizations, for example for privacy reasons. The authors say this is "fundamentally different" from parallel processing for efficiency.
- [Established / sourced, review §5.1] The main algorithm, *asynchronous backtracking*, does not use a central tree. Each agent picks a value, tells its neighbours (`ok?` messages), and sends a "nogood" message (in plain words: "this combination is impossible") to a higher-priority agent when it is stuck. Agents may act on **out-of-date** information about their neighbours, and the algorithm is designed to stay correct despite that. Completeness is proven.
- [Established / sourced, 1998 paper, footnotes 9 and 11] "The way to determine that agents as a whole have reached a stable state is not contained in this algorithm. To detect the stable state, distributed **termination detection** algorithms such as [Chandy & Lamport, 'Distributed Snapshots'] are needed."
- [Established / sourced, review §5.4] Distributed arc consistency is "relatively straightforward, since the algorithm can be achieved by the iteration of local processes". The cited system [19] was not consulted.

**Impact on your architecture**
- [Deduction] D1 now has a family in the literature: agents that each own one variable and talk only by messages. But the reasons differ: for Yokoo, knowledge is spread for ownership or privacy, while you want cells to be autonomous, like the game of life. Speed is not the argument in either case.
- [Deduction] Your D2 (rules outside the cells) is not Yokoo's main assumption (rules inside the agent). It is close to the "task agents + constraint agents" variant, except that your rules are not agents: the interpreter consults them.
- [Deduction] Your design is **not** asynchronous backtracking. In your design the search (the tree of attempts) is central and works on copies. In Yokoo's, the agents themselves change their values and backtrack.
- [Deduction] D5 (the receiver that counts answers) is a simple answer to a problem Yokoo names explicitly: **knowing when everyone is done**. In a fully asynchronous system this needs a separate termination-detection algorithm. Your waves avoid that: the dispatcher says how many answers to expect, and the receiver waits for that many. This is a strong argument for D4 + D5.
- [General knowledge] The BEAM guarantees that messages between two given processes arrive in the order they were sent. This is Yokoo's communication assumption.

---

### 2.13 Which orders change a cell's candidates (consulted 2026-12-13, for the question "what order makes a cell take a value?")

- **Gecode**, reference page of `IntView` (doxygen build of April 2019, <https://www.gecode.org/doc-latest/reference/classGecode_1_1Int_1_1IntView.html>). [Established / sourced] Operations on one value: `nq` "Restrict domain values to be different from n" (remove one candidate), `eq` "Restrict domain values to be equal to n" (take a value), plus bounds (`lq`, `gq`, ...). Operations on a set of values: `minus_v` "Remove from domain the values described by i" (remove a list of candidates), `inter_v` "Intersect domain with values described by i" (keep only a list), `narrow_v` "Replace domain by values described by i".
- [Deduction] Every one of these operations only **removes** candidates, even `eq` ("take 7" = "remove all but 7"). So Apt's guarantee (2.3) holds whichever we choose.
- **Norvig's essay** (2.6), re-read. [Established / sourced] `assign(values, s, d)` is written as "Eliminate all the other values (except d) from values[s] and propagate": it computes `other_values` and calls `eliminate` on each. So in Norvig there is a single basic order, "remove one candidate", and "take a value" is built from it.
- **Choco**, `IntVar` javadoc: the page did not return its list of methods; not consulted.
- Not found on the Gecode page: the list of integer events (`ME_INT_VAL`, `ME_INT_DOM`, ...).

## 3. Your decisions in the light of the sources

| Decision | Verdict | Main sources |
|---|---|---|
| D1 cells are processes | **Has a family**: distributed CSP uses one agent per variable, but for other reasons (spread knowledge, not autonomy) and with rules inside the agent. In concurrent constraint programming the processes are the **rules** | Yokoo 1998/2000, Tack §3 (Saraswat), §12.2 |
| D2 rules outside cells, used by the interpreter | **Confirmed** (constraints separate from variables everywhere), and leaves room for stronger rules | Régin, Tack, Norvig |
| D3 orders in / announcements out | **Strongly confirmed**: "lost a value" / "solved" = events `dmc` / `asn` | Tack §5.2, Norvig |
| D4 dispatcher with the group index | **Confirmed**: dependency index | Apt (CI), Tack §5.2 |
| D5 receiver closes the wave | **Answers a known problem**: Yokoo says detecting "everyone is done" needs a separate termination-detection algorithm. Counting expected answers per wave is a simple way to do it. Closest sequential equivalent: AC-2's two lists | Yokoo 1998 (footnotes 9, 11), Mackworth §6 |
| D6 interpreter | **Confirmed in role** (= rules + scheduling together) | Tack §5 |
| D7 calm / invalid / solved | **Confirmed**. Missing outcomes: "limit reached" and "interrupted" (brief §10; mkbabb has a node budget) | Tack §5.1, Norvig, mkbabb |
| D8 attempts only after calm | **Strongly confirmed** (MAC) | Mackworth §8, Tack §2.2, R&N, Norvig, Bittner |
| D9 copy | **Confirmed**. Same reason as Norvig; Gecode is built on copying | Schulte, Tack §6.1, Norvig, Bittner |

## 4. Your five open questions in the light of the sources

1. **Copy or snapshot?** **Decided by the user on 2026-12-11: copy.** [Deduction from Schulte, Tack] In the literature both are *copying*. The real question is whether several attempts must be alive **at the same time**. If parallel attempts matter, only (b) allows them. (c) reuses the 81 processes and forbids parallelism. Trailing (your rejected option a) is more memory-efficient but makes every operation responsible for undo. The mkbabb bug shows the risk.
2. **Does the interpreter keep a picture of the grid?** [Deduction from Norvig, Régin, Tack] "Only place" and any stronger rule must see **all candidates of a group**. So the interpreter needs either a picture or a way to ask the cells. Apt (2.3) shows a picture built from announcements may lag by one wave **without making any deduction wrong**. [Hypothesis] A picture rebuilt only from announcements ("I lost the 7") is enough, provided announcements say *what* was lost.
3. **Which cell to try?** [Established / sourced: R&N, Norvig, Bittner, mkbabb] MRV is the standard default. Your "unsatisfied rules" idea is close to the *degree* heuristic, used as a tie-breaker. Bittner: in Sudoku only a *dynamic* degree can break ties. [Original proposal — to verify] Make the choice pluggable, with MRV first.
4. **Where does the tree live?** [Established / sourced: Tack §2.2/§6.1, Norvig, Bittner, Mackworth §8] Every source has a **separate search loop above propagation**: propagate, check, choose, copy, recurse. The copy is made by that loop at the moment of the attempt. [Deduction] This points to the tree being its own part, owner of the copies, distinct from dispatcher, receiver and interpreter.
5. **Dispatcher / receiver / interpreter per branch or shared?** [Established / sourced: Tack §6.1] "There is more to backtrack than just the variable domains": queues and other state belong to the branch. [Deduction] So the receiver (its count) and the interpreter (its picture, its pending orders) are per branch. The group index is fixed and can be shared, but the dispatcher must know **which branch's cells** to address.

## 5. Summary: what confirms, what contradicts, what is missing

**Confirms**
- Propagate until calm, then try, then propagate again: the classic scheme (MAC), going back to Mackworth 1977.
- Copying as the way back: Gecode, Mozart, Norvig and Bittner all use it.
- Your two hand rules are exactly Norvig's two strategies.
- Your two announcements are exactly Tack's two main events.
- The order of messages within a wave does not change the result (Apt), provided candidates are only removed.
- Waves look like Waltz's "spreading wave" (AC-2).
- MRV for the choice of cell.

**Contradicts or nuances** (nothing contradicts a decision head-on)
- D1: where the literature uses processes, it uses them for **rules**, not variables. Your choice is the opposite and is not covered.
- The brief's view of "copy vs snapshot" as two strategies: in the literature they are the same family. The real criterion is parallelism.
- Elimination + only place are weaker than a full all-different rule (Régin). This is not a problem, but it is a known limit.
- Static degree is useless in Sudoku (Bittner).

**Missing**
- **No consulted source** describes cells as processes with a "wave + receiver" barrier. Distributed CSP (now consulted, §2.12) has one agent per variable, but it is asynchronous, has no waves, and puts the search inside the agents.
- A precise definition of **calm** in the concurrent setting, written as an invariant (Tack §5.1 gives the sequential one).
- The outcomes **limit reached** and **interrupted** in D7.
- Not read: Schulte 2002 (paywall), the *Handbook of Constraint Programming*, later editions of Russell & Norvig, Schulte's 2000 thesis.
