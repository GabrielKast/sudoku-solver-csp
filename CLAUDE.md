# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project state

The first engine is implemented and its OpenSpec change is archived (`openspec/changes/archive/2026-12-13-first-event-architecture/`, design D1–D16); the behaviour specs now live in `openspec/specs/` (`wave-propagation`, `attempt-search`). A second change, `openspec/changes/add-move-propagation-mode/` (design D17–D22, a second propagation mode "move by move"), is built and waits for the user's review before it is archived; its delta specs (`propagation-modes`, and changes to `wave-propagation`) are not merged into `openspec/specs/` yet. The code is an Elixir **umbrella** project at the repository root, with two apps:
- `apps/csp`: the generic engine (`CSP.*` modules). It must know nothing about Sudoku and has no dependency on `sudoku`.
- `apps/sudoku`: the Sudoku model (`Sudoku.*` modules), described with the engine's words. It depends on `csp` (`in_umbrella`), never the reverse.

Commands, run from the repository root:
- `mix compile`: build both apps.
- `mix test`: run every test of both apps.
- `mix cmd --app csp mix test` (or `--app sudoku`): run one app's tests.
- `mix test apps/csp/test/csp_test.exs`: run one test file.
- `mix format`: format the code; `mix format --check-formatted` checks it without changing anything.
- `mix sudoku.solve "<81 characters>" [name] [--propagation wave|move]`: solves one grid (wave mode by default) and writes one trace for the Sudoku Replay Viewer (`/home/g/wks/sudoku-viewer`, format 1.3, whose schema the viewer owns and publishes at https://gabrielkast.github.io/sudoku-replay-viewer/schema/trace.schema.json; the viewer also checks that a branch's `try` cell is empty at that point of its line, which the schema cannot say): `<name>.json`, the main line (path to the solution) with each failed attempt as a nested `branch` step where it was tried, as variations in chess; it prints the solve's time in seconds.milliseconds. Code in `apps/sudoku/lib/sudoku/trace.ex`.
  To show a trace online: `https://gabrielkast.github.io/sudoku-replay-viewer/?trace=<file URL>` (add `&step=84.20` to open step 20 of the variation at step 84); the file must be served with CORS, e.g. raw.githubusercontent.com or a GitHub Gist.
  Examples, the first grid of each Sudoku Exchange level file (`apps/sudoku/test/grids/exchange_*.txt`):

  ```
  mix sudoku.solve "050703060007000800000816000000030000005000100730040086906000204840572093000409000" easy
  mix sudoku.solve "020900000048000031000063020009407003003080200400105600030570000250000180000006050" medium
  mix sudoku.solve "080200400570000100002300000820090005000715000700020041000006700003000018007009050" hard
  mix sudoku.solve "083020090000800100029300008000098700070000060006740000300006980002005000010030540" diabolical
  ```

Test grids live in `apps/sudoku/test/grids/*.txt`, each file stating where its grids come from (Sudoku Exchange puzzle bank, Norvig's essay, or derived from a sourced grid with the change written next to it). Never add a grid or a solution without its source.

The framing and design documents at the root (`*.md`) are in French; everything written from now on is in English.

The project has two linked but separate parts:
1. **Technical**: a generic, event-driven CSP (Constraint Satisfaction Problem) solver, with 9×9 Sudoku as the first model.
2. **Conference talk**: a "meta" talk on how to work with LLMs to go from a concrete problem to an abstraction, explore architectures, implement and validate. The solver is the case study.

## Reference documents

- `prompt_initial_projet_csp_sudoku_llm.md`: the working prompt and collaboration rules. **Read it first.**
- `sujet_global_conference_csp_llm.md`: the overall framing that ties the three deliverables below together. It does not replace any of them.
- `csp_event_driven_solver_prompt.md`: the technical brief, covering the CSP formalisation, architectures A–E, candidate Elixir modules, invariants, the test plan, sources and a phased plan (§14).
- `llm-assisted-engineering-reflection.md`: methodology for working with LLMs, including the epistemic categorisation.
- `sudoku-llm-conference-proposal.md`: the talk's narrative, acts, working titles and demo ideas.

Keep these separate. Technical docs must not read like a talk narrative, and the talk doc must not copy the technical docs. If a referenced document is missing, ask the user for it and never claim to have read it.

## Working rules (from the initial prompt)

- **Language:** converse in French by default. The user may sometimes switch to English; follow them. **All written artifacts must be in English**: code, module names, comments, and every `.md` file (README, design docs, CLAUDE.md, etc.). This overrides the "French by default" rule in `prompt_initial_projet_csp_sudoku_llm.md` for documentation.
- Work iteratively and collaboratively. Don't jump into writing code or a full talk unless asked. Find the next useful step instead.
- Clearly tell apart **decisions made, preferences, hypotheses, exploratory leads and open questions**. Never turn a hypothesis into a decision without discussing it. Final choices belong to the user.
- When proposing options, give their alternatives, costs, limits and implications. Keep a record of architecture decisions and the reasons behind them.
- Be concise in conversation. Go into more detail when asked for a document, analysis or plan.
- **The user's own words come first — this is one of the most important rules of the project.** Whenever Claude proposes something or reports what it implemented, it must be understandable in the user's own words, not Claude's. The goal is to move from Claude's view of the domain to the user's domain model (DDD sense). A glossary can help but is not the point.
- **Pace:** the user found Claude too fast, jumping from step to step. Do one step at a time, explain jargon in plain words with examples, and wait for the user before moving to the next step. Don't chain several deliverables in one turn. `docs/project-one-pager.md` is the plain-language summary to keep up to date.
- An LLM-generated port to another language does not prove it is faithful. It must be validated by tests.

### OpenSpec workflow

The project uses OpenSpec 2.2 (`openspec/`, skills in `.claude/skills/`) to work step by step in small sessions: `/openspec-explore` (optional thinking) → `/openspec-propose` (creates `openspec/changes/<name>/` with proposal, specs, design, tasks; the user reviews) → `/openspec-apply-change` → `/openspec-archive-change`. Suggest `/clear` between steps; state lives in files, not in the conversation. Artifact rules live in `openspec/config.yaml`.

### Journal (`journal_sudoku_solver.md`)

After **every** action or request, append an entry to `journal_sudoku_solver.md`, following the conventions at the top of that file:
- a timestamp from `date '+%Y-%m-%d %H:%M'`, author `Claude`, and a category;
- a one-line summary of what changed, plus the **meta view** (what kind of step it was, e.g. "CSP implementation update" as opposed to "architecture update").

Reuse existing categories and add new ones to the file's category table when needed. The user also adds entries (author `User`), either directly or by dictating them: record dictated entries faithfully and never edit the user's own entries. The journal is raw material for the talk.

### Epistemic tags

Tag the status of important claims, especially in design or research discussions, and use the tags where they help rather than on every sentence:
- **[Established / sourced]**: backed by a source actually consulted. Cite it and say what it really supports.
- **[General knowledge]**: general model knowledge, not checked during the exchange.
- **[Deduction]**: follows from stated premises.
- **[Hypothesis]**: plausible but still to be tested.
- **[Original proposal — to verify]**: built during the exchange with no specific reference identified. This does not mean the idea is new.

Never present a source as consulted if it wasn't. Never claim scientific novelty. Keep the colour/visual representation of the tags where it adds clarity.

## Architecture (decided and built, see the archived design D1–D16)

The design is in `openspec/changes/archive/2026-12-13-first-event-architecture/design.md`; the behaviour specs are in `openspec/specs/`. Use the user's words (cell, order, announcement, wave, addresser, receiver, interpreter, grid, tree of attempts) when talking to the user; `docs/project-one-pager.md` has the glossary "your word / code name".

- **Generic core, no Sudoku**: `apps/csp` knows nothing about Sudoku. `apps/sudoku` describes the grid with the engine's words: 81 cells `{:cell, row, column}`, values 1 to 9, 27 rules of kind `:exactly_once` with values 1 to 9 (9 rows, 9 columns, 9 blocks).
- **Cells are BEAM processes** (D1, decided by the user, reversing the brief's first default). Each cell is written in two layers: a calculation (`CSP.Cell.react/4`, tested without processes) and a thin process that keeps the state and passes the messages. Rules are not processes (D2). Keep this two-layer style for any new process: the reasoning goes in a tested calculation.
- **Propagation by waves of orders** (D3–D7): the interpreter (`CSP.Interpreter`) applies the rules to the grid and produces orders ("remove", "keep only", "fix"); the addresser (`CSP.Router`) labels each order with its cells; each cell answers once per wave with an announcement (`CSP.Event`); the receiver (`CSP.Receiver`) collects the answers into the grid (`CSP.Store`). Waves stop on calm, invalid or solved. There is no queue of propagators.
- **Queue of causes and two propagation modes** (D17–D22, change `add-move-propagation-mode`): after each wave the receiver adds the cells that changed to a queue of causes (`CSP.Causes`, plain data; placements, i.e. cells fixed or left with one candidate, before the others). A propagation mode (`CSP.Propagation`, replaceable like the choice rule) takes causes from it: `Wave` takes all of them, `Move` takes the first, so each wave is one move (one cause and its consequences). The interpreter checks the groups of the cells that changed and deduces only from the causes taken (`CSP.Interpreter.run/4`). A cell has three states (several candidates, one candidate left, fixed); only the order "fix" fixes it; givens start fixed; "solved" means every cell fixed; calm means an empty queue. Option `propagation: :wave | :move` (default `:wave`) of `Sudoku.solve/2` and `CSP.Solver.solve/2`, the same for every branch; an attempt's queue starts with its real changes (the tried cell). Both modes give the same answers; tests that solve run in both modes (ExUnit `parameterize`). `apps/sudoku/test/reference/` holds a readable picture of wave mode's behaviour (`RECORD_REFERENCE=1` rewrites it, on purpose only). Demo: `mix sudoku.solve "<hard>" hard-wave` and `mix sudoku.solve "<hard>" hard-move --propagation move`, opened side by side in the viewer.
- **Two levels kept apart**: waves (propagation) and the tree of attempts (`CSP.Search`, D8–D14). The tree tries a value on a copy of the cells (a new branch); a branch is a receiver and its cells, linked; a receiver is always stopped with `:shutdown` so its cells stop with it (D11). The tree's notebook (`CSP.Notebook`) and counters (`CSP.Counters`) are plain data.
- **Two kinds of rules** (D16): `:all_different` ("no value twice", elimination only) and `:exactly_once` (states its values; also gives "only place").
- **Around the engine**: entrance check (`CSP.ModelCheck`, D15, gives "model error" before anything starts); choice rule (`CSP.Heuristic`, replaceable); history (`CSP.History`, observes only, D10); front door (`CSP.Solver.solve/2`, `Sudoku.solve/2`).
- **Not built yet, from the brief's plan**: a sweep engine for differential tests, a trail instead of copies, benchmarks, a DSL and other problems. Running independent branches concurrently is still an open question.

## Validation expectations

Tests must check the invariants listed in §10 of the technical brief: an empty domain means a contradiction, propagation is monotonic, propagators are correct, the fixpoint and termination hold, branches stay isolated, every returned solution satisfies all constraints, and results are distinguished as solution, no solution, limit reached, interruption or model error. Generic, non-Sudoku tests are required. Also plan for differential tests (sweep vs event-driven engines must produce the same solutions), Sudoku checks against an independent validator, and measurements (propagator runs, wake-ups, domain reductions, search nodes, backtracks, time) on a reproducible corpus rather than a single puzzle.
