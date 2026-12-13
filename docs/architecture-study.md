# Architecture study — event-driven generic CSP engine

**Status:** draft for discussion. Nothing here is a decision until it is recorded as one.
**Input:** `csp_event_driven_solver_prompt.md` (the French brief), §15 prompt. Written in English per the project language rule.
**Author:** Claude (Opus 5.5), 2026-12-11.

## Epistemic tags used

- **[Established / sourced]**: backed by a source actually consulted. **No source was consulted for this draft**, so this tag does not appear. See §I.
- **[General knowledge]**: known to the model, not verified during this session.
- **[Deduction]**: follows from premises stated nearby.
- **[Hypothesis]**: plausible, to be tested.
- **[Original proposal — to verify]**: built here with no specific reference identified. This does not claim novelty.

---

## A. Concepts

### A.1 Vocabulary (kept strictly distinct)

| Term | What it is | Lifetime |
|---|---|---|
| **Model** | Declarative problem: variables, initial domains, constraints. Pure data. | Whole solve |
| **Instance** | The model compiled for execution: dense variable indices, instantiated propagators, dependency index. Immutable. | Whole solve |
| **Domain state** | Current domain of every variable at one search node. | One node |
| **Propagator** | Executable filtering procedure attached to a constraint. Reads domains of its scope, proposes reductions or fails. | Whole solve (stateless) |
| **Propagation event** | Fact that a domain changed (`x` became singleton, `x` lost values). Wakes subscribed propagators. Says nothing about alternatives. | Inside one propagation run |
| **Worklist** | Set/queue of propagators waiting to run. Empty at fixpoint. | Inside one propagation run |
| **Decision** | Search-level choice creating a branch: `x = v` (and its refutation `x ≠ v`). | One branch |
| **Search node** | Domain state + the decision path that led to it. | One node |
| **Solution** | Complete assignment satisfying every constraint. | Output |

### A.2 CSP

A finite-domain CSP is `P = (X, D, C)` [General knowledge]. A solver alternates two levels:

```mermaid
flowchart TD
    S[Search: pick variable and value] -->|decision x = v| P[Propagation: worklist to fixpoint]
    P -->|contradiction| B[Backtrack: try x ≠ v or next value]
    P -->|all singletons| SOL[Solution]
    P -->|fixpoint, not solved| S
    B --> P
```

The decision is applied **once**, as a domain reduction `D(x) := {v}`. From the propagation engine's point of view it is then just one more reduction that emits events. The engine never sees "hypotheses"; the search never sees events. [Deduction]

### A.3 Propagation as a fixpoint

- A propagator is **correct** if it never removes a value that belongs to a solution of its constraint under the current domains, and **checking** if it fails on a fully assigned scope that violates the constraint. [General knowledge]
- If propagators are **monotone** (smaller input domains → output no larger than for larger inputs) and **contracting** (they only remove values), chaotic iteration reaches the **same** fixpoint whatever the order in which propagators run (Apt's result on chaotic iteration). [General knowledge — to verify in Apt 1999]
- Consequence: the worklist order (FIFO, priority, …) affects **cost**, not the fixpoint, as long as propagators are monotone. Sweep propagation (architecture A) and event-driven propagation (B) using the same monotone propagators must therefore produce **identical** domains at fixpoint, which is a much stronger differential test than "same solutions". [Deduction]
- Some useful propagators are not monotone (e.g. ones with internal heuristics). If we write such propagators, the stronger test degrades to "same solution set". [Deduction]

### A.4 What "event-driven" means here

A domain change produces an event; the engine looks up which propagators subscribed to that variable **and that event kind**, and enqueues them if not already queued. This is how mainstream CP solvers (e.g. Gecode, Choco) schedule propagators, using "propagation conditions" / "modification events" such as *assigned*, *bounds changed*, *domain changed*. [General knowledge — to verify]

Event-driven does **not** imply concurrency or one process per variable. It is a scheduling policy inside a single sequential loop. [Deduction]

### A.5 Why the worklist holds propagators, not the hypothesis history

At a given node, everything previous decisions imply is already encoded in the current domains. Propagation only needs to answer "which constraints might now remove more values?" — and the answer is: those watching a variable whose domain just changed. Replaying all decisions from the root would recompute deductions the current state already contains. [Deduction]

---

## B. Architectures

Each architecture is described with the twelve points requested by the prompt, condensed. Shared assumptions: finite domains; propagators are pure functions; DFS search with pluggable heuristics.

### Architecture A — Functional, sweep propagation

**Summary.** Immutable state `%{var => domain}`. Propagation = run **every** propagator in turn, repeat the whole sweep until a sweep changes nothing.

```
propagate_sweep(state):
  loop
    changed = false
    for p in propagators:
      case run(p, state):
        fail        -> return fail
        reductions  -> state', c = apply(state, reductions); changed |= c
    until not changed
  return state
```

- **Data model:** `Model{vars, domains, constraints}`; state is a map; constraints carry their propagator function.
- **Events:** none. Change detection is a boolean per sweep.
- **Decisions/backtracking:** a branch is a new immutable map with `D(x) = {v}`; backtracking = drop the reference. No queue to isolate.
- **Invariants:** termination (each non-final sweep removes ≥ 1 value; total values finite). [Deduction]
- **Cost:** each sweep runs all `|C|` propagators even if one variable changed. For Sudoku (27 AllDifferent) this is cheap; for large CSPs it is the known weakness. [Deduction]
- **Elixir fit:** excellent; plain maps and functions.
- **Role:** reference oracle for B and C, and the Phase 1 deliverable.

### Architecture B — Event-driven, central worklist, functional state

**Summary.** Same immutable state, plus a dependency index and a worklist. Only propagators subscribed to a changed variable are re-run.

```mermaid
flowchart LR
    D[Decision x = v] --> R[apply reduction]
    R --> E{domain changed?}
    E -->|empty| F[Fail]
    E -->|yes: event kind| I[Dependency index<br/>var × event → propagators]
    I --> Q[Worklist, deduplicated]
    Q --> P[Run next propagator]
    P -->|reductions| R
    P -->|fail| F
    Q -->|empty| FP[Fixpoint]
```

- **Data model:**
  - `State{domains}` — map or tuple indexed by variable.
  - `Index` — `var → [{propagator_id, event_mask}]`, built once.
  - `Worklist{queue, queued: set}` — queue + membership set for deduplication.
- **Propagator contract** (pseudocode, not an API):
  ```
  propagate(propagator, read_domain_fn) ::
      {:ok, [{var, proposed_domain}]}   # may be empty
    | {:fail, reason}
  subscriptions(propagator) :: [{var, event_kind}]
  idempotent?(propagator)   :: boolean
  ```
  The **engine** applies reductions as `new = old ∩ proposed`. So a buggy propagator cannot enlarge a domain: monotonicity of state is enforced by construction. [Original proposal — to verify; likely common practice]
- **Propagation lifecycle:**
  ```
  propagate(state, worklist):
    while p = pop(worklist):
      case propagate(p, state):
        {:fail, r}       -> return {:fail, r}
        {:ok, proposals} ->
          for {x, d_prop} in proposals:
            d_old = dom(state, x); d_new = d_old ∩ d_prop
            if d_new == ∅: return {:fail, {:empty, x}}
            if d_new != d_old:
              state = put(state, x, d_new)
              ev = classify(d_old, d_new)        # :assigned | :domain
              for q in subscribers(x, ev):
                if q != p or not idempotent?(p): enqueue_unique(worklist, q)
    return {:ok, state}
  ```
- **Events:** two kinds to start with: `:assigned` (domain became singleton) and `:domain` (any removal). `:assigned` implies `:domain`. Later, `:bounds` for ordered domains (useful for `<`, sums). Per-value events (`ValueRemoved(x, v)`) are not needed for Sudoku or N-Queens and multiply event volume; postpone. [Deduction]
- **Decisions:** search applies `D(x) := {v}` through the same `apply` path, which seeds the worklist with `x`'s subscribers. The decision itself is recorded only in the search node's path.
- **Branch isolation of the worklist:** the worklist is **empty at every choice point**, because search branches only after a fixpoint. So there is nothing to clone, save or restore: each branch starts a fresh worklist seeded by its decision. [Deduction] This settles brief question 10 for B (and C) as long as we never branch before fixpoint.
- **Termination:** a propagator is enqueued only when a domain it watches changes. Each change removes ≥ 1 value, so total enqueues ≤ `|propagators| + Σ_x |D₀(x)| × deg(x)`. Finite. [Deduction]
- **Determinism:** FIFO queue + deterministic propagators + deterministic heuristics ⇒ identical traces across runs. Requires the dependency index to keep insertion order (lists, not maps, for subscriber lists). [Deduction]
- **Elixir fit:** good. `:queue` + `MapSet` for the worklist; maps or tuples for state.
- **Risks:** subscription bugs (a propagator not woken when it should be) are silent: they give weaker propagation, not wrong answers, if search re-checks constraints at leaves. Differential tests against A catch them (A.3). [Deduction]

### Architecture C — Declarative model compiled to a propagator graph

**Summary.** B's engine, plus an explicit **compile** step between the user's model and execution.

```mermaid
flowchart LR
    M[Model<br/>user ids, constraints as data] --> C[Compiler]
    C --> I[Instance<br/>dense var indices<br/>propagators<br/>dependency index<br/>initial worklist]
    I --> E[Engine B]
    S[Search + heuristics] <--> E
```

- **What the compiler does:**
  - maps user variable ids (`{:cell, r, c}`, `{:queen, i}`) to dense integers `0..n-1`, so the engine can use tuples/arrays and bitsets;
  - turns each constraint into one or more propagators, choosing a **consistency level**: e.g. `AllDifferent(scope)` → either `n(n-1)/2` binary `≠` propagators (forward-checking strength) or one value-elimination propagator, or one GAC propagator (Régin-style matching) later;
  - validates the model (unknown variables, empty initial domains, duplicate ids) → model errors before solving.
- **Advantages:** strong model/execution separation; consistency level becomes a compile option, which makes the "same model, different propagators" experiments trivial; the DSL, if ever needed, is just another front-end producing a `Model`.
- **Limits:** one more layer; mapping back from indices to user ids in results and traces.
- **Difference with B:** C is B + a compile phase. It costs little if introduced early (at Phase 2/3), more if retrofitted. [Deduction]

### Architecture D — Variables/constraints as BEAM processes

**Summary.** One process per variable (holding its domain) and/or per constraint; changes are messages.

- **Fixpoint detection** becomes distributed termination detection: the system is at fixpoint when no process is working and no message is in flight. Needs an algorithm such as Dijkstra–Scholten or a central counter of in-flight messages. [General knowledge]
- **Branching** needs a consistent snapshot of all processes' domains, or one full process network per branch. Backtracking = restore every process or kill the network.
- **Determinism** is lost unless message ordering is constrained.
- **Cost:** message passing + scheduling overhead per domain change, for propagators that are each microseconds of work. [Hypothesis — measurable]
- **Where BEAM concurrency does fit:** **parallel search** — independent subtrees explored by separate workers, each running a sequential B engine on its own immutable state. Workers exchange decision paths (see §B.6), not domain states. [Original proposal — to verify; parallel tree search itself is general knowledge]
- **Verdict:** not as the propagation architecture. Keep "parallel search over B" as a possible later experiment and talk demo.

### Architecture E — Mutable store + trail

**Summary.** Domains are updated in place; each change pushes `{var, old_domain}` on a trail; a choice point records the trail height; backtracking pops and restores to that height. [General knowledge]

- **In Elixir, "mutable" means:** ETS, `:atomics`/`:counters` (bitset domains as integers), or the process dictionary. Plain maps are persistent, so keeping a reference to the old map **already is** a free O(1) snapshot; a trail on top of a persistent map adds cost and no benefit. [Deduction]
- **So E is not an alternative to A/B/C** but a **state-restoration strategy** orthogonal to them. It only makes sense if profiling shows that persistent-map updates dominate. [Deduction]
- **Design consequence:** put domain storage behind a small `Store` interface (`get`, `put`, `checkpoint`, `restore`) so E can be tried without touching propagators or search. The persistent implementation makes `checkpoint`/`restore` trivial.

### B.6 The "full history replay" idea (brief §7)

**Fair restatement.** A search node can be represented only by its **decision path** from the root, `[x₁=v₁, x₂≠v₂, …]`; its state is `replay(root_state, path)` = apply each decision, propagating to fixpoint after each.

- **Valid when:** propagation is deterministic (same input → same fixpoint), which holds for monotone propagators per A.3. [Deduction]
- **Cost:** rebuilding node at depth `k` costs `k` propagation runs, versus 0 when the parent's state is kept. Doing it at **every** node turns linear work along a branch into quadratic. [Deduction]
- **What it is in the literature:** *recomputation*, used in CP solvers in hybrid form ("copy every k levels, recompute in between") to trade memory for time. [General knowledge — to verify in Schulte's work]
- **What it must not become:** the propagation worklist. Sending the whole history to every cell and letting each cell replay all rules is a sweep over everything (architecture A, repeated per node), not incremental propagation. It also mixes decisions (search) with events (propagation). [Deduction]
- **Where it is genuinely useful:**
  1. **Parallel search / work stealing:** send a short path instead of a whole state.
  2. **Tracing and talk demos:** the path is a compact, replayable explanation of how a node was reached.
  3. **Debugging:** reproduce any node from its path.

### B.7 Comparison

Scale: ++ strong, + good, 0 neutral, − weak, −− poor. All ratings are [Deduction] from the descriptions above, not measurements.

| Criterion | A sweep | B worklist | C compiled + B | D processes | E trail (strategy) |
|---|---|---|---|---|---|
| Simplicity | ++ | + | 0 | −− | − |
| Verifiable correctness | ++ | + | + | −− | − |
| Extensibility (new constraints/problems) | + | + | ++ | 0 | n/a |
| Memory cost | + | + | + | − | ++ |
| Propagation cost | − | + | ++ | − | n/a |
| Ease of backtracking | ++ | ++ | ++ | −− | 0 |
| Elixir fit | ++ | ++ | ++ | + (idiomatic) but costly | − |
| Testability | ++ | + | ++ | −− | 0 |
| Observability (traces) | 0 | ++ | ++ | − | 0 |

---

## C. Recommended reference architecture

**[Original proposal — to verify]** after the comparison above:

1. **Engine = B**, functional, sequential, central immutable state.
2. **Compile step = C-lite** from Phase 2: dense indices, constraint → propagators with a selectable consistency level, model validation. No DSL.
3. **A is kept permanently** as the reference oracle for differential tests.
4. **Restoration = persistent state** (keep the parent's reference), behind a `Store` interface so E can be tried later.
5. **Search = DFS** with variable/value heuristics as pluggable functions; solutions produced as a lazy `Stream`, which gives first/N/all/uniqueness for free (`Enum.take(stream, 2)`).
6. **D only as parallel search**, an optional later experiment.
7. **Recomputation (B.6)** only for traces and parallel search, not for propagation.

Why: B gives incrementality, which is the project's object of study; C makes the consistency-level experiments and a second problem cheap; A makes B's correctness checkable; everything else is deferred until a measurement asks for it.

---

## D. Functional specification

**Goal.** Solve finite-domain CSPs described as models, independently of any particular problem.

**Inputs.** A model: variables (any term as id), finite initial domains (integers first), constraints from a library (`all_different`, `not_equal`, `equal`, binary relation given as predicate, later `less_than`, `sum`). Options: heuristics, consistency level per constraint kind, limits, trace on/off.

**Operations.**

| Operation | Result |
|---|---|
| `solve(model, opts)` | `{:ok, solution}` · `:unsatisfiable` · `{:limit_reached, stats}` · `{:error, model_error}` |
| `solutions(model, opts)` | lazy stream of solutions; `Enum.take(_, 2)` decides uniqueness |
| `propagate(model)` | domains at root fixpoint, or contradiction (useful to show propagation alone on Sudoku) |
| stats | nodes, decisions, backtracks, propagator runs, wake-ups, values removed, time |

**Behaviour.**
- Every returned solution is re-checked against all constraints of the **model** (not the instance) before being returned.
- `:unsatisfiable` is only returned after exhaustive search; a limit hit returns `:limit_reached`, never `:unsatisfiable`.
- Model errors (unknown variable in a constraint, empty initial domain, invalid given) are reported before search.
- With fixed options, results and traces are reproducible.

**Out of scope for now.** Optimisation (best solution), infinite or real domains, soft constraints, DSL, concurrency.

**Use cases.** Sudoku 9×9 (solve, count solutions up to 2, show root propagation); N-Queens; graph colouring; later a toy team-scheduling model.

---

## E. Technical specification

### E.1 Components (candidate modules, not a fixed API)

| Module | Responsibility |
|---|---|
| `CSP.Model` | Declarative problem, builder functions, validation |
| `CSP.Domain` | Finite-domain operations (`size`, `intersect`, `remove`, `singleton?`, `value`, `empty?`); representation hidden |
| `CSP.Constraint` | Constraint kinds as data + their propagator factories per consistency level |
| `CSP.Propagator` | Behaviour: `propagate/2`, `subscriptions/1`, `idempotent?/1` |
| `CSP.Compiler` | Model → Instance (indices, propagators, dependency index) |
| `CSP.Store` | Domain storage (`get`, `put`, `checkpoint`, `restore`); persistent impl first |
| `CSP.Propagation` | Worklist loop (B) and sweep loop (A), same propagator contract |
| `CSP.Search` | DFS, branching, solution stream, limits |
| `CSP.Heuristic` | Variable selection (input order, MRV, MRV+degree) and value ordering (ascending, LCV) |
| `CSP.Solver` | Public API, result types |
| `CSP.Stats` / `CSP.Trace` | Counters; optional event and decision trace |
| `Sudoku.Model` (outside `CSP.*`) | Builds the Sudoku model from a grid; parsing; independent validator |

### E.2 Domains

Start with `MapSet` behind `CSP.Domain` for clarity; add an integer-bitset implementation (Elixir integers + `Bitwise`) when benchmarks exist. Bitsets make `size`, `intersect` and `singleton?` cheap for small integer domains like `1..9`. [Hypothesis — measure]

### E.3 Events and subscriptions

- `classify(old, new)`: `:assigned` if `new` is a singleton and `old` was not, else `:domain`.
- A subscription `{x, :assigned}` fires only on `:assigned`; `{x, :domain}` fires on both.
- Example: the value-elimination `AllDifferent` propagator (remove a fixed value from peers) subscribes to `:assigned` only; a GAC propagator subscribes to `:domain`.

### E.4 Search

```
search(instance, state, heuristics):
  case propagate(state, seeded_worklist):
    {:fail, _}  -> []                               # dead branch
    {:ok, s}    ->
      if all_assigned?(s): [extract_solution(s)]    # re-validated against the model
      else
        x = select_var(s); vs = order_values(s, x)
        lazily concat for v in vs:
          search(instance, assign(s, x, v), heuristics)   # assign = D(x) := {v}, seeds worklist with x's subscribers
```

Branching here is "one child per value" (d-way). Binary branching (`x = v` / `x ≠ v`) is an alternative to compare; it changes node counts, not correctness. [General knowledge]

### E.5 Invariants (refined from brief §10)

| # | Invariant | Conditions | How tested |
|---|---|---|---|
| 1 | Empty domain ⇒ contradiction, reported immediately | always | unit |
| 2 | Domains never grow during propagation | enforced by `old ∩ proposed` | property |
| 3 | No solution is lost by propagation | each propagator correct | property vs brute force |
| 4 | Fixpoint: at return, re-running any propagator removes nothing | propagators idempotent at fixpoint, subscriptions complete | property: run all once more |
| 5 | Same fixpoint for sweep and worklist | propagators monotone (A.3) | differential |
| 6 | Branch isolation | immutable state; worklist empty at choice points | property: parent state unchanged after child search |
| 7 | Completeness of search | finite domains, correct propagators, exhaustive DFS, no limit hit | brute-force comparison |
| 8 | Every returned solution satisfies the model | re-check at leaf | unit + property |
| 9 | Determinism | FIFO, ordered index, deterministic heuristics | run twice, compare traces |
| 10 | Termination of propagation | finite domains, enqueue only on change (bound in §B) | implied; timeouts in tests |
| 11 | Result kinds distinguished | `:limit_reached` never reported as `:unsatisfiable` | unit |

### E.6 Worked examples

**Sudoku (decision vs event).** Cell `(1,2)` has domain `{3,5}` at root fixpoint.

1. Search picks it (MRV) and makes the **decision** `{:cell,1,2} = 3`. The decision is stored in the node path; the engine sees a reduction `{3,5} → {3}`.
2. The engine emits the **event** `assigned({:cell,1,2})`.
3. The dependency index returns the propagators subscribed to that variable: row 1, column 2, box 1 `AllDifferent`.
4. Running row 1 removes 3 from `{:cell,1,7}`: `{1,3,8} → {1,8}` → event `domain({:cell,1,7})` → wakes column 7 and box 3 if they subscribe to `:domain`.
5. … until the worklist is empty (fixpoint) or a domain empties (contradiction → search tries `{:cell,1,2} = 5`).

The decision appears once, in step 1; everything else is events. Trying `5` later does not "undo events": the search simply resumes from the parent's state, which never saw them.

**4-Queens (genericity).** Variables `q1..q4` (row of the queen in column *i*), domains `1..4`, binary constraints for every `i < j`: `qi ≠ qj` and `|qi − qj| ≠ j − i`. Decision `q1 = 1` → event `assigned(q1)` → wakes the 3 propagators on pairs `(1,j)` → `q2: {3,4}`, `q3: {2,4}`, `q4: {2,3}` → events `domain(q2)`, … → propagators on pairs `(2,3)`, `(2,4)`, `(3,4)` re-run. Same engine, no Sudoku concept involved.

---

## F. Test and benchmark strategy

1. **Brute-force oracle.** For random tiny CSPs (≤ 6 variables, domains ≤ 4, random binary predicates), enumerate all assignments and compare the solution **set** with the solver's. Property-based with StreamData. This checks invariants 3, 7, 8 directly. [Original proposal — to verify; standard technique]
2. **Differential A vs B.** Same instance, same propagators: compare fixpoint domains (equality, per A.3) and solution sets.
3. **Consistency-level differential.** Binary `≠` vs value-elimination vs GAC for `AllDifferent`: same solution sets; GAC domains ⊆ weaker domains at fixpoint; fewer or equal search nodes. [Deduction]
4. **Generic unit tests:** brief §11 list (sat, unsat, multiple solutions, singleton, immediate fixpoint, mixed arities, invalid model, limits, branch isolation, scheduler dedup).
5. **Sudoku:** 81 variables / 27 constraints; invalid givens detected; every solution checked by an independent validator (rows/columns/boxes, written without the engine); uniqueness via `take 2`; a corpus mixing easy, hard, unsatisfiable and multi-solution grids. Candidate public corpora: Norvig's "top95" / "hardest" lists [General knowledge — check source and licence].
6. **Metrics per run:** nodes, decisions, backtracks, propagator runs, wake-ups, values removed, time, memory. Compare on a corpus with repeated runs (Benchee), never on one puzzle.

---

## G. Roadmap

| Phase | Content | Acceptance criteria |
|---|---|---|
| 0 | Mix project, `git init`, CI-less test setup, StreamData | `mix test` green on an empty suite |
| 1 | `Model`, `Domain` (MapSet), binary constraints, sweep propagation (A), DFS + MRV, solution stream | brute-force oracle property passes; brief §11 generic tests pass; 4-Queens and 8-Queens solved |
| 2 | Compiler (C-lite), dependency index, worklist propagation (B), events, stats | differential A = B on fixpoints and solutions; propagator-run counts lower than A on N-Queens |
| 3 | `Sudoku.Model`, `AllDifferent` (binary decomposition + value elimination), validator, corpus | all corpus grids correct per validator; uniqueness detection works |
| 4 | Bitset domains, `Store` abstraction, benchmark harness; optional trail experiment | reproducible benchmark report; decisions on domain representation recorded |
| 5 | GAC `AllDifferent`, second problem (toy scheduling), optional parallel search, traces for the talk | second model runs on unchanged engine; consistency-level comparison report |

---

## H. Open decisions (ADR candidates)

| ADR | Question | Options | Experiment that decides it |
|---|---|---|---|
| 1 | Adopt B on a C-lite compile step as reference architecture | B alone · C-lite + B · A only | Review of this study (no experiment needed) |
| 2 | Domain representation | MapSet · sorted list · integer bitset | Phase 4 benchmark on Sudoku + N-Queens corpus |
| 3 | Worklist policy | FIFO · priority by propagator cost · configurable | Count propagator runs and time per policy, Phase 2/4 |
| 4 | Event kinds | `assigned`+`domain` · + `bounds` · per-value | Start with two; add `bounds` when an ordered constraint needs it |
| 5 | Propagator contract | pure function returning proposals · propagator with internal state | Pure first; revisit only if GAC needs incremental state |
| 6 | Branching scheme | d-way · binary `x=v` / `x≠v` | Node counts on corpus |
| 7 | State restoration | persistent maps · trail on ETS/atomics · hybrid recomputation | Phase 4 profiling: is state update a hot spot? |
| 8 | `AllDifferent` consistency level by default | binary ≠ · value elimination · GAC | Phase 5 comparison report |
| 9 | Concurrency | none · parallel search over B | Optional Phase 5 experiment |
| 10 | DSL | none · macro DSL front-end | Only if the talk needs it |

---

## I. Bibliography

**No source was consulted during this session.** All entries below are [General knowledge]; titles, years and venues must be checked before being cited in the talk or in an ADR. Repositories come from the brief and were **not inspected**.

| Reference | What it is expected to support |
|---|---|
| A. K. Mackworth, "Consistency in Networks of Relations", *Artificial Intelligence* 8(1), 1977 | Arc consistency, AC-3 |
| J.-C. Régin, "A Filtering Algorithm for Constraints of Difference in CSPs", AAAI 1994 | GAC for `AllDifferent` via matching |
| K. R. Apt, "The Essence of Constraint Propagation", *Theoretical Computer Science* 221, 1999 | Order-independence of chaotic iteration (A.3) |
| C. Schulte, "Comparing Trailing and Copying for Constraint Programming", ICLP 1999; *Programming Constraint Services*, 2002 | Trail vs copying vs recomputation (E, B.6) |
| G. Tack, *Constraint Propagation — Models, Techniques, Implementation*, PhD thesis, 2009 | Propagator scheduling, events/propagation conditions in Gecode (A.4) |
| F. Rossi, P. van Beek, T. Walsh (eds.), *Handbook of Constraint Programming*, 2006 (esp. Bessière's chapter on propagation) | General reference |
| S. Russell, P. Norvig, *Artificial Intelligence: A Modern Approach*, CSP chapter | MRV, degree, LCV heuristics |
| P. Norvig, "Solving Every Sudoku Puzzle" (essay) | Sudoku as constraint propagation + search; puzzle corpora |
| Bittner & Oosting 2011; Lakret/csp; mguenther/csp-solver-scala; mkbabb/csp-solver (see brief §12, §16) | Existing implementations to inspect |

Next verification step: check each entry above and inspect Lakret/csp (Elixir) and mkbabb/csp-solver (worklist + GAC) to see whether they confirm or contradict sections A.4, B.6 and E.
