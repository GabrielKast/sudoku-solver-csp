# Journal — Sudoku solver

Mental log of the solver's creation: what was done, and how it was done, seen from the meta level.

## Conventions

- One entry per action or request, appended at the end, in chronological order.
- Entry header: `### YYYY-MM-DD HH:MM · <Author> · <category>`
- Authors:
  - **Claude**: a one-line summary of what changed, plus the meta view of the step (what kind of work it was).
  - **User**: free-form notes, written directly or dictated to Claude.
- Categories are discovered as the project goes. Reuse an existing one when it fits, and add new ones to the list below.

### Categories

| Category | Meaning |
|---|---|
| `project-init` | Setting up the project and its working environment |
| `project-rules` | Changes to working rules or conventions (language, process, documentation) |
| `journal` | Changes to this journal itself |
| `architecture` | Design study, architecture comparison, architecture decisions |
| `domain-understanding` | Rebuilding the domain in the user's own words (DDD-style ubiquitous language) |
| `process` | How the user and Claude work together: pace, steps, workflow |
| `tooling` | Tool usage and its cost (context, cache, tokens), Claude Code configuration |
| `research` | Consulting sources (papers, repositories) and confronting them with the design |
| `specs` | Writing behaviour specifications (OpenSpec spec files) from validated decisions |
| `tasks` | Planning the implementation work (OpenSpec tasks file): order, size and checks of the tasks |
| `implementation` | Writing and testing code, task by task (OpenSpec apply) |
| `review` | The user reviews what was built (outputs, traces, behaviour); recording and sorting the feedback |

## Entries

### 2026-12-11 11:47 · Claude · project-init
Created `CLAUDE.md` from the five French reference documents: project overview, working rules, intended architecture and validation expectations. Meta: turning the framing documents into operating instructions for the agent.

### 2026-12-11 11:50 · Claude · project-rules
Translated the epistemic categories in `CLAUDE.md` to English. Meta: aligning the vocabulary with an English-only documentation set.

### 2026-12-11 11:53 · Claude · project-rules
Language rule set: conversation in French by default, all written artifacts (code, every `.md` file) in English. Meta: separating the working language from the documentation language.

### 2026-12-11 11:53 · Claude · project-init
Proposed a startup plan: what is settled, exploratory and open; a staged roadmap; next step = comparative architecture analysis (brief §15). Meta: framing the work before any design or code.

### 2026-12-11 11:56 · Claude · journal
Created this journal with its conventions: timestamped entries, two authors (Claude, User), evolving categories. Meta: setting up a record of the design process to feed the talk.

### 2026-12-11 11:59 · Claude · architecture
Wrote `docs/architecture-study.md` from brief §15: architectures A–E compared, recommended reference (event-driven worklist B on a light compile step C, sweep A kept as test oracle), specs, invariants, roadmap, 10 candidate ADRs. Bibliography from memory only, not yet verified. Meta: first design-exploration pass, LLM as architect; decisions left to the user.

### 2026-12-11 12:03 · User · project-init
This first phase is a project initialization. The goal is to give Claude as much information as possible, notably by handing it files and adding things like that, and also to give me as much information as possible. But since I am human and have a limited memory, I ask instead for a summary: a one-pager of the project's goal and its first steps.

### 2026-12-11 12:03 · User · domain-understanding
Remark no. 2: Claude went too fast. It gave me a lot of information I don't understand. So I will spend some time asking it to re-explain the project, the domain and the approach. The goal is not for Claude to write with its own words, but with mine. In other words, we move from Claude's definition of the domain to a definition of the domain, in the DDD domain-model sense, that is the user's — mine.

### 2026-12-11 12:04 · Claude · project-init
Recorded the user's two dictated entries; wrote `docs/project-one-pager.md` (plain-language goal and first steps); added a pacing rule to `CLAUDE.md`. Meta: switching from AI-driven output to user-paced understanding.

### 2026-12-11 12:05 · User · domain-understanding
This step of translating Claude's domain into the user's domain may be one of the most important steps of the whole project and of all the implementation we will have to do. It is really, really, really important. It is not about making a glossary — well, a bit, if that helps — but what matters most is that when Claude proposes something to me, or tells me it has implemented something, I understand it in my own words.

### 2026-12-11 12:05 · User · process
We are going to change Claude's working pace, so to speak, and its steps. I find that it jumps from one step to the next far too quickly. I will sort that out.

### 2026-12-11 12:05 · User · tooling
I see a lot of cache usage, and I will try to solve that.

### 2026-12-11 12:05 · Claude · journal
Recorded three dictated user entries; added categories `process` and `tooling`; strengthened the user's-own-words rule in `CLAUDE.md`. Meta: the user is taking control of pace and cost; Claude records and waits.

### 2026-12-11 12:07 · Claude · tooling
Web search on reducing Claude Code cache/token usage; proposed three options (short sessions with state kept in files, OpenSpec, usage tools like ccusage) and a recommendation. No change made. Meta: studying the cost of the collaboration itself before building the solver.

### 2026-12-11 12:14 · User · tooling
We switch to OpenSpec right away, to be able to work step by step, and therefore to have small sessions, and save money.

### 2026-12-11 12:14 · Claude · tooling
Initialized OpenSpec 2.2.0 for Claude Code (`openspec init --tools claude --language English --scope project`): `openspec/` folder, 7 skills in `.agents/skills/` linked from `.claude/skills/`; documented the workflow in `CLAUDE.md`. Meta: adopting a spec-driven, step-by-step workflow before any solver code.

### 2026-12-11 12:17 · User · process
From now on we work with OpenSpec, one step at a time, with `/clear` between steps. The four commands:
1. `/openspec-explore`: optional; think together, nothing is produced.
2. `/openspec-propose`: Claude writes a small proposal (what, why, how, tasks); the user reviews and validates it.
3. `/openspec-apply-change`: Claude carries out the tasks.
4. `/openspec-archive-change`: the finished change is archived.

### 2026-12-11 12:17 · Claude · process
Added rules to `openspec/config.yaml`: plain-words summary first, jargon explained with examples, one small change per proposal, epistemic tags, user's vocabulary in specs, small testable tasks, journal entry on apply/archive. Meta: encoding the user's working rules into the tool itself.

### 2026-12-11 12:18 · Claude · process
Checked OpenSpec status at session start: no change in progress, no specs yet. Pointed to the next step from the one-pager (shared domain understanding in the user's words) and suggested starting with `/openspec-explore`. No file changed. Meta: re-orienting after `/clear`; state recovered from files, not from memory.

### 2026-12-11 14:22 · Claude · domain-understanding
Started `/openspec-explore` on domain vocabulary and a first event-driven architecture. Read the config and the study's vocabulary section; chose to start from how the user solves a Sudoku by hand rather than from the study's terms. No file changed except this journal. Meta: domain discovery driven by the user's words before any architecture talk.

### 2026-12-11 14:51 · User · domain-understanding
(Summary of the user's answer, in their words.) I look at each cell and scan the whole grid for one or more cells that can be solved. For a cell (also called "case"), if I can't find the solution directly, I write down its candidates. When I solve a cell, I remove its candidate list, then look at what this changes for the other cells this solved cell "sees": same row, column, block. If I only narrowed a cell's candidates and only one is left, I write the number: the cell is solved. Then same operation: check whether the change affects the cells "seen" by the modified cell.

### 2026-12-11 14:51 · Claude · domain-understanding
Reflected the user's words back as a first vocabulary (cell, candidates, solved cell, scan, cells it sees, change) and showed that the user's own method already has the two engine modes: a full scan, then "this cell changed, check what it sees" (event-driven). Asked one question: does a change wake up "seen cells" or "groups" (row/column/block)? Meta: the user's manual method becomes the architecture's skeleton.

### 2026-12-11 14:53 · User · domain-understanding
(Summary, user's words.) For me, the cells a cell "sees" are the ones defined by its row, its column and its block. "A sees B" means A is in the same row, column or block as B; so if A sees B, B sees A. I am describing how I do it by hand, but the implementation must not be directly shaped by this way of describing the search.

### 2026-12-11 14:53 · Claude · domain-understanding
Reflected back: "seeing" is derived from the groups (row/column/block), so groups are the base notion and "seeing" follows from them. Proposed two layers of words: Sudoku words (cell, sees, row/column/block) vs generic engine words, still to be named by the user. Asked one question: has the user ever reasoned "in this row, the 7 can only go here" (a deduction that needs the group, not just "seeing")? Meta: separating the domain-expert's method from the generic engine's vocabulary.

### 2026-12-11 14:57 · User · domain-understanding
(Summary, user's words.) Yes, often: "in this row the 7 can only go here". It comes from a cell seen by the current cell losing candidates: before, the 7 had several possible places in the row; now only one. Example: two cells in a row had 7 as a candidate, one loses it, so the other is the only one. I think it works as an algorithm. It looks like backtracking — what do you think?

### 2026-12-11 14:57 · Claude · domain-understanding
Answered: not backtracking, still pure certain deduction (nothing guessed, nothing undone); backtracking is for when stuck. Drew out two consequences: the event is "a cell lost a candidate" (not only "a cell was solved"), and the group as a whole is what must be re-checked. Named the two group deductions in the user's words ("elimination" and "only place"). Asked next: what does the user do when stuck? Meta: separating certain deduction from guessing, the two levels the architecture must keep apart.

### 2026-12-11 15:06 · User · architecture
(Summary, user's words.) The Sudoku jargon (naked/hidden single) matters little to me. What bothers me is "the whole group is checked". I see at least two architectures: one where the group is checked as a whole, and the one I'd like to reach, where each cell is autonomous, receives messages, acts, and sends back a message like "I had 8 candidates, now 7" to a kind of dispatcher that knows all the links between cells (cell 3.4 is linked to 3.5, 3.6...) and sends the messages to them. How to handle the group / row / column / block entity? When I try a digit, I look at the cells with the fewest candidates. My goal is something like a game of life: each cell reacts to stimuli that change its state, and the new state is sent back. I'd like our algorithm to do something different from my manual method. Also: read and summarize the referenced CSP articles to see which CSP methods apply. I think the group should be outside the cell, as a constraint law (row 1 = x1,1, x2,1, ...); checking the grid means checking all constraints; what to do when one fails is to be studied.

### 2026-12-11 15:06 · Claude · architecture
Compared two message-based options in the user's words: (1) cells only, each cell keeping a local copy of its group mates' candidates; (2) groups as "rules" that also receive messages via the dispatcher. Pointed out that (2) matches the user's "group = constraint law outside the cell" and keeps a generic engine free of Sudoku; flagged the tension with the brief's default "variables are not BEAM processes" as an open question. Noted "fewest candidates first" as the user's guessing rule. Proposed the literature review as a separate next step, not done now. Meta: the user's target architecture (autonomous cells + dispatcher) meets the CSP view (variables + constraints + scheduler).

### 2026-12-11 15:11 · User · architecture
(Summary, user's words.) For me cells ARE separate processes; the technical brief saying the opposite is a mistake. When stuck: the classic rule is the cell with the fewest candidates; to study whether a rule based on constraint non-satisfaction is possible. OK for the literature review. Yes to option 2: cells know nothing but being cells, with their own behaviour; in Sudoku a cell is either "no solution yet + a candidate list" or "solved"; it reacts to events such as "remove this candidate" and propagates them. Go for option 2.

### 2026-12-11 15:11 · Claude · architecture
Recorded decisions: option 2 (cells + external group rules + dispatcher); cells are separate processes (brief and CLAUDE.md to correct later, with user's OK). Drew a first architecture sketch with two kinds of messages (orders to a cell, announcements from a cell). Raised the main consequence of cells-as-processes: how to "try a digit and go back" when the state is spread over 81 processes. Meta: first user-validated architecture decisions; a user decision overrides the brief's default.

### 2026-12-11 15:23 · User · architecture
(Summary, user's words.) Going back: not option (a), per-cell history. Explain the difference between (b) copy and (c) snapshot. Orders/announcements: understood, exactly that. "Are rules processes?": please re-explain, or reframe as "how are the modifications applied". My intuition: recursion and tree traversal, each candidate a new branch, explore, go back... probably inefficient: is it? Then a better description: the dispatcher receives an event, dispatches it to the cells concerned, collects the events they produce (none if a cell does not react), and turns those output events into ~20 input events for the next round. Is this architecture possible? Going back is still missing.

### 2026-12-11 15:23 · Claude · architecture
Explained (b) vs (c); fixed the in/out mapping (order = in, announcement = out); named the user's description "waves" (game-of-life-like rounds) and showed it is feasible, with the need for every cell to answer so a wave knows it is over; showed that the tree (search) and the waves (propagation) are two separate levels, the tree only used when waves stop without a solution; answered the efficiency question; reframed the rules question as "where does the law live: in rule processes, or in the dispatcher's translation of announcements into orders". Meta: user's intuition converges on propagation-to-fixpoint + backtracking search, two levels kept apart.

### 2026-12-11 15:34 · User · architecture
(Summary, user's words.) Order = in, announcement = out: agreed. Going back: copy (b), memory set aside, allows parallel attempts. Tree + waves makes sense. Being stuck = calm, or an invalid position (a cell with 0 candidates and no value). The dispatcher has a single responsibility: route each order only to the affected cells. Cells, independently, change their state and send back 1..n events. A receiver waits for a wave's results, then the grid goes from state X to state Y. A "transformer" (name to find) converts the announcements: checks if the grid is valid (invalid stops the search), builds a new grid and the list of new orders (this cell becomes 3; on this row remove candidate 4...). Three parts: dispatcher, receiver, transformer. Is this coherent?

### 2026-12-11 15:34 · Claude · architecture
Answered: coherent overall; drew the dispatcher -> cells -> receiver -> transformer loop. Placed the rules inside the transformer (rules as knowledge, R1). Noted small points: the receiver waits only for cells that got orders; "calm" and "invalid" lead to different next steps (try a branch vs go back). Raised the main tension: if the transformer keeps the whole grid, the state lives in two places (cells and grid); asked who holds the truth. Meta: user designs the event pipeline; Claude checks consistency and surfaces the duplicated-state question.

### 2026-12-11 15:43 · User · architecture
(Summary, user's words.) The transformer is named "the interpreter" ("l'interprète"). The dispatcher sends each order together with the number of cells it touches, so the receiver knows how many answers to wait for. State: V1, the cell knows its state; a cell can save, modify and restore its own state. Persistent storage (database) is overkill: states stay in memory, possibly with version copies.

### 2026-12-11 15:43 · Claude · architecture
Summarised the first architecture draft (decisions vs open questions); flagged a tension between "copy the cells for each attempt" and "a cell saves/restores itself"; offered to capture the exploration as an OpenSpec change. Meta: the exploration is crystallising into a first event-driven architecture in the user's words.

### 2026-12-11 15:46 · Claude · architecture
Created OpenSpec change `first-event-architecture` with `proposal.md` (plain-words summary, vocabulary, capabilities `wave-propagation` and `attempt-search` to spec later) and `design.md` (decisions D1-D9 with alternatives set aside, risks, five open questions). Specs and tasks not written. Meta: capturing a user-driven exploration into durable planning artifacts; first architecture decisions now on file.

### 2026-12-11 15:48 · User · process
I want us to read the articles, summarise them, and then let them shape the architecture being defined. Should I /clear and then do the reading, or do you write me the next prompt to paste after /clear?

### 2026-12-11 15:48 · Claude · process
Recommended /clear and wrote a ready-to-paste prompt for the literature review, split into two steps (read + summarise, then propose impacts on the design for the user to validate). Meta: hand-over between sessions through files and a written prompt, not conversation memory.

### 2026-12-11 15:49 · Claude · process
Saved the next-session prompt (literature review, two parts) in `docs/next-prompt.md`, translated to English per the "all .md files in English" rule. Meta: the prompt itself becomes a file-based hand-over artifact.

### 2026-12-11 15:50 · Claude · process
Renamed `docs/next-prompt.md` to `docs/prompt-2.md` at the user's request (numbered prompts, since there will be many). Meta: naming convention for hand-over prompts.

### 2026-12-11 15:51 · Claude · tooling
Token usage of this session (since the last /clear; explore session on the first event-driven architecture), read from the Claude Code transcript and counted once per API call (44 calls): input 130, cache creation 89,990, cache read 2,928,247, output 32,723. Cache reads dominate: each call re-reads the whole conversation. Meta: measuring the cost of the collaboration itself, raw material for the talk.

### 2026-12-11 15:57 · Claude · research
Ran `docs/prompt-2.md` part 1. Downloaded and read the sources (Mackworth 1977, Régin 1994, Apt 1999, Schulte 1999, Tack 2009, Norvig's essay, Russell & Norvig 2nd ed. ch. 5, Bittner & Oosting 2011) and inspected the cited repositories (Lakret/csp, mkbabb/csp-solver, mguenther, two Python repos). Wrote `docs/csp-literature-review.md`: what each source really says, in the user's words, and its impact on D1–D9 and the five open questions. Schulte 2002 was not accessible; `design.md` was not modified. Meta: first time the bibliography is actually consulted rather than recalled; the LLM confronts the user's architecture with sources, and the decisions stay with the user.

### 2026-12-11 15:57 · Claude · research
At the user's request, cloned the five cited GitHub repositories into `/home/g/wks/sudoku-solver-examples/` (sibling of the project). Meta: keeping reference implementations at hand, outside the project, for later reading and possible use as test oracles.

### 2026-12-11 16:08 · User · architecture
(Summary, user's words.) Copy or snapshot: copy. Asked to explain "when the literature uses processes, they are rules, not cells", to consult distributed CSP, and to explain D7 and "dashboard" (term not understood, raised twice). Understanding of open question 5: a branch is a particular state being tested with its own waves, so the receiver and the interpreter have their own copy, while the "which cell is in which group" index is shared because it is common to the whole domain.

### 2026-12-11 16:08 · Claude · research
Read distributed CSP (Yokoo et al. 1998, Yokoo & Hirayama 2000) and added §2.12 to `docs/csp-literature-review.md`. Updated the D1 and D5 verdicts and marked open question 1 as decided (copy). Explained in conversation: processes as rules vs cells, D7, the "dashboard", and what a branch is. Meta: the user challenges Claude's jargon ("dashboard", "D7"), which is the user's-own-words rule at work; a decision (copy) closes an open question.

### 2026-12-11 16:16 · User · architecture
(Summary, user's words.) For "only place", the interpreter does not ask where the 7 can still go: it sends an order, and the dispatcher sends it to the cells concerned. Announcements look like future orders: a cell receives an order and turns it into a consequence that becomes another order ("I lost the 7" becomes "lose the 7"). A wave = 1..n orders through the cells, 1..n announcements back, converted into orders. The stop condition is hard with a dispatcher; sending to all 81 cells makes it easy, since it is always 81 answers.

### 2026-12-11 16:16 · Claude · architecture
Answered: "I am solved with 4" does become an order ("remove 4" to the 20 neighbours), but "I lost the 7" must not become "lose the 7" (counter-example: it would wrongly remove the 7 everywhere); it calls for a group check (only place). Agreed with the wave definition. On stopping: the dispatcher's count already works, but sending every wave to all 81 cells (one message per cell per wave, one answer per cell) is simpler and fixes the "two orders in one wave" counting; listed its costs. Meta: the user simplifies the protocol; Claude checks it against a concrete Sudoku case and finds one rule that would be wrong.

### 2026-12-11 16:25 · User · architecture
(Summary, user's words.) We are in CQRS: "I lost the 7" is the cell's event, and it is turned into "lose the 7" for every cell linked to the original cell, i.e. a list of orders ("lose the 7" for cells 1..n); usually linked cells have no consequence. Stopping: the wave is sent to all 81 cells, but before that each order is enriched with the cells it applies to ("remove 7" → A, B, C; "remove 2" → E, F, G). The dispatcher (to be renamed) no longer dispatches: it enriches the wave with the recipients of each order. More messages, but always 81 answers to wait for.

### 2026-12-11 16:25 · Claude · architecture
Gave a concrete Sudoku counter-example showing that "lost the 7" → "linked cells lose the 7" makes a valid grid look invalid; "is 7" and "lost 7" have opposite consequences. Judged the enriched-wave idea logical, feasible and sound: the index stays in one place, cells only filter by their own name, always 81 answers, and it costs a larger message per cell. Meta: Claude holds a point against the user's reasoning with an example rather than giving in; the user's protocol simplification is validated.

### 2026-12-11 16:34 · User · architecture
(Summary, user's words.) Understood the "lost the 7" counter-example: if the last cell holding a 7 in a group has 4 candidates, the 7 was found there. Proposal: each cell sends back its current state (candidates or solution); the receiver gets the 81 new states and rebuilds a new grid; a component holding all the rules (working name "arbiter", not final) takes the grid state plus the rules, applies the rules and produces orders: one place left gives an order, zero places means invalid, otherwise nothing. Orders are generated only after all announcements are received. Does this work as an architecture?

### 2026-12-11 16:34 · Claude · architecture
Answered: yes, it works. It settles open question 2 (no stale dashboard: a fresh grid every wave, cells stay the truth). The rules component becomes a pure function (grid + rules → orders or verdict), testable without processes. Calm = no orders produced. Raised one trade-off: the arbiter re-checks all 27 groups each wave (sweep-style reasoning) instead of only the groups touched by a change, which moves away from the event-driven goal; an optimisation can come later. Meta: the user redesigns the interpreter into "rebuild grid + apply rules"; Claude validates it and names the cost.

### 2026-12-11 16:38 · User · architecture
(Summary, user's words.) The receiver does exactly that: wait for the answers and rebuild the grid. Name: "interpreter" is kept (not "arbiter"). "Lost" does not become "lose" for the neighbours; "lost" can lead to "lose" for the neighbours, but also to "this cell is a singleton, it now has a solution".

### 2026-12-11 16:38 · Claude · architecture
Recorded the decisions (receiver rebuilds the grid, name "interpreter" kept). Clarified that "lost 7" can make the neighbours lose another digit (the one left in a singleton), never the 7. Started part 2 of prompt-2: proposed the first change to `design.md` (D3, D5, D6, open question 2) as text for review, not applied. Meta: moving from discussion to written decisions, one change at a time, the user validating each one.

### 2026-12-11 16:41 · User · architecture
(Summary, user's words.) Validated change no. 1. The interpreter needs the general state of the grid as input, holds the rules inside itself, and applies them to turn the state into a series of orders. A question will follow once design.md is updated.

### 2026-12-11 16:41 · Claude · architecture
Applied change no. 1 to `openspec/changes/first-event-architecture/design.md`: rewrote D3 (announcement = current state), D5 (receiver rebuilds the grid) and D6 (interpreter = grid + rules → orders or verdict, with the counter-example), removed the "interpreter image" risk, and marked open question 2 as resolved (numbering kept so references stay valid). Meta: the first validated change of part 2 is written; design decisions move from conversation to file.

### 2026-12-11 16:43 · User · architecture
(Summary, user's words.) Two questions. 1) Can this mechanism keep a history of the grid's changes? It seems so. 2) Where does this way of implementing (rules centralised in one place, a cell sends back its new state after each order) come close to or diverge from the research papers?

### 2026-12-11 16:43 · Claude · research
Answered: 1) yes: each wave yields a full grid and a list of orders, so a history per branch comes almost free; keep it as a side record (an observer), never as the way back (that would be trailing, option a), which also keeps it distinct from the brief's §7 "full history replay" idea; it allows checking the "candidates only shrink" invariant and replaying a solve for the talk. 2) Listed what is close (constraints separate from variables, propagate then try, copying, Norvig's rules, DisCSP agents sending their current value, Apt's framework) and the divergences (active cells vs active rules, all groups re-checked each wave vs AC-3/Tack events, full states vs deltas, synchronous waves with a barrier, copying processes rather than data, a second picture of the state). Meta: the user asks Claude to position their own design against the literature; Claude separates sourced facts from deductions.

### 2026-12-11 16:54 · User · architecture
(Summary, user's words.) The history is a separate service running alongside: grids are sent to it with an ID, and each attempt keeps the ID instead of all the values; the engine does not know it exists; name: "history". Re-checking the 27 groups must be noted; workaround: each cell's answer carries a "has changed" flag so the interpreter knows which groups changed, though it bothers the user that the cell model adapts to what the interpreter needs. Wants the 81 cells addressed asynchronously and the receiver to collect 81 answers asynchronously. Did not understand point 5 (copying processes). Agrees the two pictures of the state are not great; idea: an order "send me your state" so the state is derived from the cells rather than stored; asks for something better, otherwise drop the duplicate concern.

### 2026-12-11 16:54 · Claude · architecture
Answered: history ID is a label to find the record, never a way to rebuild a branch (copy stays the way back). "Has changed" is the cell's own fact (D5 already has "nothing changed"), not an interpreter need. Proposed that every answer = changed flag + full state: the grid is rebuilt from the 81 answers at every wave and thrown away (a CQRS read model, not a stored duplicate), so no "send me your state" order is needed, and the flag tells the interpreter which groups to re-check. Clarified that messages inside a wave are already asynchronous; "synchronous" only meant the barrier between waves. Explained point 5: an observation, not a question; practical consequence: dropping a branch means stopping its 81 processes. Meta: the user challenges a cell model shaped by the consumer; Claude reframes it in CQRS terms and shows the duplicate disappears.

### 2026-12-11 16:59 · User · process
(Summary, user's words.) Agrees: full state + "has changed" flag; the next wave leaves only when the 81 answers are in. Does not understand the point "the history ID is a label, not a way to rebuild the branch", nor "I will propose change no. 2 when you say go": not a go, since it is unclear what Claude wants to do.

### 2026-12-11 16:59 · Claude · process
Re-explained both with plain examples: the history is only read afterwards, the engine never uses it to go back (otherwise it would depend on a service it is not supposed to know); and the change process: Claude shows the exact replacement text, the user validates or edits, and only then is the file written, as for change no. 1. Meta: a process step that Claude took for granted was not clear to the user; making the workflow explicit is part of the user's-own-words rule.

### 2026-12-11 17:02 · User · architecture
Validated change no. 2. Name for the former dispatcher: "adresseur" (addresser).

### 2026-12-11 17:02 · Claude · architecture
Applied change no. 2 to `design.md`: D4 rewritten (the addresser labels each order with its recipients; the wave goes to all cells, one answer per cell per wave), D5 updated (one answer from every cell, next wave only when all are in), two risks updated (the "two orders in one wave" risk is resolved). Wrote "all the cells (81 in Sudoku)" to keep the engine generic. Meta: second validated change; a component is renamed in the user's word.

### 2026-12-11 17:03 · User · process
Asked Claude to do changes 3, 4 and 5 alone, without showing the text first.

### 2026-12-11 17:03 · Claude · architecture
Applied changes 3, 4 and 5 to `design.md`. No. 3: D3, each answer carries "has changed" and the complete state; D6, the interpreter re-checks only the groups with a changed cell (alternatives set aside noted). No. 4: new D10, the history beside the solver (branch and wave labels, never the way back, a tree of records, uses). No. 5: coherence: goals, Overview diagram and example (addresser, one answer per cell), D2 wording, D7 calm = no order, D8 now sourced (MAC), D9 alternative (c) set aside, risks (grid instead of announcements, dropped branch leaves cells running), open question 1 resolved, open question 5 updated with what is known. Meta: the user delegates a batch of edits once the decisions are clear; Claude keeps undecided points open instead of deciding them.

### 2026-12-11 17:06 · Claude · architecture
Updated `proposal.md` to match the revised design: plain-words summary (addresser, one answer per cell, receiver rebuilds the grid, calm = no order), vocabulary (announcement = changed + state, wave, addresser, grid, branch, history), capability and scope wording, literature review now done. Meta: keeping the change's two artifacts in step after a batch of decisions.

### 2026-12-11 17:07 · User · tooling
Asked whether to run a compact before tackling the three open points.

### 2026-12-11 17:07 · Claude · tooling
Recommended /clear with a written hand-over prompt rather than /compact, since every decision is already in files (design.md, proposal.md, literature review, journal) and a summary can lose nuance; offered to write `docs/prompt-3.md`. Meta: managing the conversation's context as a cost, with files as the durable state.

### 2026-12-11 17:07 · Claude · process
Wrote `docs/prompt-3.md`: hand-over prompt for the next session, to settle three open points one at a time (shared or per-branch interpreter, who stops a dropped branch's cells, "limit reached" and "interrupted"), each with a plain explanation, options, a recommendation, then a stop for the user's decision. Meta: file-based hand-over between sessions, with the pace rule written into the prompt itself.

### 2026-12-11 17:08 · Claude · architecture
Started prompt-3 (fresh session after /clear). Point 1 of 3: is the interpreter shared by all branches or one per branch? Explained it with a two-branch Sudoku example, gave three options (one per branch, one shared, not a process but a calculation each branch runs), recommended the third, and stopped for the user's decision. Meta: settling open questions one at a time, the hand-over prompt carrying the pace rule across sessions.

### 2026-12-11 17:11 · User · architecture
(Summary, user's words.) Point 1: what is shared are the rules, like the addresser's index; the calculation is done in each branch. Same for the addresser.

### 2026-12-11 17:11 · Claude · architecture
Recorded the decision (interpreter and addresser are calculations run in each branch; rules and index are shared) and proposed the exact text for design.md (D4, D6, open question 5) and proposal.md, not applied. Flagged one consequence: the receiver becomes the only per-branch actor besides the cells and runs the loop. Meta: a decision makes a question disappear ("shared or per branch?") by changing what the component is, from an actor to a calculation.

### 2026-12-11 17:13 · User · architecture
Validated the text for point 1. Confirmed that the receiver runs the loop in each branch.

### 2026-12-11 17:13 · Claude · architecture
Applied point 1 to `design.md` (Goals, D4, D5, D6 with the alternatives set aside, open question 5 resolved) and `proposal.md` (addresser and interpreter in the vocabulary). The receiver's role as the one that runs the loop is recorded as the user's decision. Meta: the first of the three open points is closed and written down, after the user validated the text.

### 2026-12-11 17:14 · User · architecture
Point 2: does not understand the question.

### 2026-12-11 17:14 · Claude · architecture
Re-explained point 2 from scratch with a Sudoku example: a dropped branch's cells stay alive, waiting for orders that never come, and pile up over many attempts. Gave four options (the branch's receiver stops them, whoever created the copy stops them, cells tied to their receiver so they stop together, cells stop themselves after a silence), recommended "whoever created the copy decides, and stopping the receiver takes its cells with it", noted the link to open question 4, and stopped for the user's decision. Meta: a risk written in Claude's terms was not understandable as a question; restating it as a concrete scenario comes before any option.

### 2026-12-11 17:20 · User · architecture
Point 2: asked what the advantage of combining B (whoever created the copy stops the branch) and D (cells stop themselves after a silence) would be.

### 2026-12-11 17:20 · Claude · architecture
Answered: D would be a safety net if the tree forgets a branch or fails. But a silence also happens legitimately (a parent branch waits while its children are tested), so a parent's cells could stop and its next wave would hang. Choosing the delay has no good value. Attachment (C), extended to receiver → tree, gives the same safety net without a timer. Recommendation unchanged; waiting for the decision. Meta: the user probes a combination; Claude weighs it on a concrete scenario rather than defending its recommendation.

### 2026-12-11 17:21 · User · architecture
Point 2: correction, it was a typo: the question was about combining B and C. A and D are rejected.

### 2026-12-11 17:21 · Claude · architecture
Recorded A and D as rejected. Explained why B and C go together: B says who decides (the tree), C says how a branch stops (one gesture on the receiver, the cells follow). B alone means stopping 82 programs one by one and risking a leftover cell; C alone has nobody deciding. Waiting for the decision. Meta: a typo by the user led Claude to answer the wrong question; Claude answered it as asked instead of guessing, and the user corrected it.

### 2026-12-11 17:22 · User · architecture
Point 2: chose B + C.

### 2026-12-11 17:22 · Claude · architecture
Proposed the exact text for point 2, not applied: a new D11 (the tree of attempts stops a dropped branch by stopping its receiver, and the cells attached to it stop too), plus updates to the overview, the risk, open question 4 and proposal.md. Asked separately whether receivers should also be attached to the tree, which was mentioned earlier but never decided. Meta: Claude keeps an idea it raised in passing apart from the user's decision instead of slipping it into the text.

### 2026-12-11 17:23 · User · architecture
Validated the text for point 2 and asked to add the use case "if the tree fails, everything stops with it and no branch is left orphaned".

### 2026-12-11 17:23 · Claude · architecture
Applied point 2: new D11 in `design.md` (the tree stops a dropped branch through its receiver, cells attached to receivers, receivers attached to the tree, alternatives A and D rejected, checks for the tests), plus the overview, the risk (resolved), open question 4 (narrowed to where the tree lives) and `proposal.md` Impact. The overview line was shortened to fit the diagram box. Meta: second open point closed; an idea Claude had raised in passing becomes a decision only once the user asks for it.

### 2026-12-11 17:24 · User · process
Go for point 3.

### 2026-12-11 17:24 · Claude · architecture
Point 3: re-read the brief (§10 item 10: solution, no solution, search limit reached, interruption, model error). Explained the difference between how a branch's waves end (D7) and the solver's final answer, with Sudoku examples for "limit reached" (a budget runs out before a conclusion, so "I don't know", not "impossible") and "interrupted" (someone outside asks to stop). Recommended placing both in the tree of attempts, counting attempts rather than time first, and returning the outcome with counts but no partial grid. Noted that "no solution" is missing from the design too and that "model error" is a separate topic. Stopped for the user's decision. Meta: separating two levels of outcomes that the brief lists together.

### 2026-12-11 17:27 · User · architecture
Point 3: agreed with the three recommendations (3a in the tree of attempts, 3b count attempts first, 3c return the outcome with counts, no grid).

### 2026-12-11 17:27 · Claude · architecture
Proposed the exact text for point 3, not applied: a new D12 (the solver's final answer, given by the tree: solution, no solution, limit reached, interrupted), a sentence in D7 to separate the two levels, a new open question 6 (model error), and the attempt-search capability line in proposal.md. Flagged that "no solution" is written down for the first time. Meta: closing the last open point of the session; the brief's outcome list is placed in the user's architecture.

### 2026-12-11 17:28 · User · architecture
Validated the text for point 3.

### 2026-12-11 17:28 · Claude · architecture
Applied point 3: D7 now separates a branch's end from the solver's final answer; new D12 (final answer given by the tree: solution, no solution, limit reached, interrupted; limit counts attempts; counts but no grid returned; wave limit set aside); new open question 6 (model error); `attempt-search` capability line updated in `proposal.md`. The three points of prompt-3 are closed. Meta: end of a session that settled three open points one at a time, each explained, decided by the user, then written.

### 2026-12-11 17:28 · User · process
Asked Claude to write prompt-4.

### 2026-12-11 17:28 · Claude · process
Wrote `docs/prompt-4.md`: hand-over prompt for the next session, to settle the three remaining open questions one at a time (where the tree of attempts lives, which cell to try when stuck, model error), with the same pace rule, and a stop before writing the specs. Ordered the tree first, because it builds on today's decisions (D11, D12). Meta: file-based hand-over between sessions, reusing a prompt shape that worked.

### 2026-12-11 17:29 · User · process
Asked Claude to read `docs/prompt-4.md` (fresh session after /clear).

### 2026-12-11 17:29 · Claude · architecture
Started prompt-4. Point 1 of 3 (open question 4): where the tree of attempts lives and what it is made of. Explained it with a Sudoku example (branch "5.5 is 7", then "5.5 is 3"), gave three options (one process holding the tree as a notebook of branches; one process per node of the tree; no process, the solve call runs the tree itself), recommended the first, noted a side point on the parent branch's cells, and stopped for the user's decision. Meta: settling open questions one at a time, the hand-over prompt carrying the pace rule across sessions.

### 2026-12-11 19:28 · User · process
Asked Claude to read `docs/prompt-4.md` and the related documents (new session; the 17:29 start of point 1 had no recorded decision).

### 2026-12-11 19:28 · Claude · architecture
Restarted prompt-4 at point 1 of 3 (open question 4): where the tree of attempts lives and what it is made of. Re-read proposal.md, design.md (D1–D12) and the journal. Explained the point with the branch "5.5 is 7" then "5.5 is 3", gave three options (one tree process holding a notebook of branches; one process per node; no process, the caller of "solve" runs the tree), recommended the first, flagged what the parent branch does while its children are tested, and stopped for the user's decision. Meta: an interrupted session is resumed from the files and the journal, not from memory of the conversation.

### 2026-12-11 19:32 · User · architecture
Point 1 (open question 4): chose option A, a single tree-of-attempts process that keeps a notebook of the branches.

### 2026-12-11 19:32 · Claude · architecture
Proposed the exact text for point 1, not applied: a new D13 in design.md (one process, its notebook, the parent branch waiting, alternatives B and C set aside), open question 4 marked resolved, the Goals line, and a "tree of attempts" entry in the proposal.md vocabulary, which was missing. Meta: a decision is turned into text for the user to validate before anything is written.

### 2026-12-11 19:32 · User · architecture
Validated the text for point 1.

### 2026-12-11 19:32 · Claude · architecture
Applied point 1: new D13 in `design.md` (the tree of attempts is one process with a notebook of the branches; alternatives B and C set aside), Goals line, open question 4 resolved; "tree of attempts" added to the `proposal.md` vocabulary. Meta: first of the three open points of prompt-4 closed and written, after the user validated the text.

### 2026-12-11 19:34 · User · architecture
Point 2 (open question 3): try the cell with the fewest candidates; on a tie, the cell that sees the most solved cells.

### 2026-12-11 19:34 · Claude · architecture
Proposed the exact text for point 2, not applied: a new D14 (fewest candidates, then most solved cells seen, then the first in the cells' order as a last tie-break, proposed by Claude and to validate), open question 3 resolved, the non-goal and out-of-scope lines removed. Flagged that the classic tie-break in the literature counts the unsolved cells seen, the opposite of the user's rule. Meta: the user's manual rule is kept as stated, and the gap with the literature is shown, not used to correct the user.

### 2026-12-11 19:36 · User · architecture
Validated the text for point 2 and the last tie-break (the cells' order). Asked that the choice rule be isolated in the code so it can be changed.

### 2026-12-11 19:36 · Claude · architecture
Applied point 2: new D14 in `design.md` (fewest candidates, then most solved cells seen, then the cells' order; the rule isolated in one replaceable place, as the user asked), open question 3 resolved, non-goal removed; out-of-scope line removed from `proposal.md`. Meta: second open point of prompt-4 closed; the user turns a literature remark into a design requirement (keep the rule swappable to compare) rather than a choice made now.

### 2026-12-11 19:36 · User · process
Go for point 3; confirmed the text change of point 2.

### 2026-12-11 19:36 · Claude · architecture
Point 3 of 3 (open question 6): model error. Explained the difference between a malformed question (model error: a rule naming cell 10.3, a starting value 12) and a well-formed question whose answer is no (two 5s in a row: no solution, as in D12). Gave three options (a check at the entrance before any process starts; detection on the way by whoever trips over it; no check), recommended the entrance check returning the list of problems, and stopped for the user's decision. Meta: drawing the line between "the question is wrong" and "the answer is no" before choosing who detects what.

### 2026-12-11 19:38 · User · process
Clarified: "point 3 OK" meant rule 3 of D14 (the last tie-break by the cells' order), not a go for open point 3. Confirmed that decision.

### 2026-12-11 19:38 · Claude · process
Acknowledged the misreading: Claude had taken "point 3 OK" as a go and started the model-error point without it. D14 already holds the tie-break as validated, so nothing changes in the files. The model-error explanation stays on the table, waiting for the user. Meta: the same word ("point 3") named two things in one conversation (an open point and a rule number); Claude picked one instead of asking.

### 2026-12-11 19:39 · User · architecture
Point 3 (model error): asked whether the entrance check (option A) runs once or at every wave.

### 2026-12-11 19:39 · Claude · architecture
Answered: once, before any cell is created, because the form of the problem (cells, rules, index) never changes during a solve, and copies are made from cells already checked. What is checked at every wave is the content of the grid (a cell with no candidate, two cells solved with the same digit in a group), and the interpreter already does it (D6, D7). Waiting for the user's decision. Meta: separating two checks that look alike, the form checked once and the content checked at every wave.

### 2026-12-11 19:40 · User · architecture
Point 3 (open question 6): chose option A, "the simplest": a check at the entrance.

### 2026-12-11 19:40 · Claude · architecture
Proposed the exact text for point 3, not applied: a new D15 in design.md (the entrance check runs once, before any process starts, checks the form and not the content, and returns "model error" with the list of problems and no counts; alternatives B and C set aside), the D12 bullet and open question 6 updated, and the attempt-search capability line plus an "entrance check" vocabulary entry in proposal.md. Meta: closing the last open point; the user's "simplest" choice is written with its boundary (form, not content).

### 2026-12-11 19:41 · User · architecture
Validated the text for point 3.

### 2026-12-11 19:41 · Claude · architecture
Applied point 3: new D15 in `design.md` (entrance check run once, form not content, "model error" with the list of problems; alternatives B and C set aside), D12 bullet and open question 6 updated; "entrance check" added to the `proposal.md` vocabulary and the attempt-search line updated. All open questions of the design are now resolved; the specs are not written, waiting for the user's go. Meta: end of a session that closed the last three open points one at a time; the design is ready for its specs.

### 2026-12-11 19:42 · User · process
Go for the next step: the specs.

### 2026-12-11 19:43 · Claude · specs
Wrote the first spec file, `specs/wave-propagation/spec.md` (13 requirements with Sudoku scenarios and one non-Sudoku scenario), from decisions D1–D7 and D10; `openspec validate --strict` passes. Flagged three points that are Claude's deductions rather than user decisions (first wave re-checks every group; "a value with no place left in a group" makes the grid invalid; the non-Sudoku example). Stopped before the second spec, `attempt-search`. Meta: turning validated design decisions into testable behaviour, one capability at a time, with Claude's additions shown apart.

### 2026-12-11 19:44 · User · specs
Validated the wave-propagation spec and Claude's three added points; go for the second spec.

### 2026-12-11 19:44 · Claude · specs
Wrote the second spec file, `specs/attempt-search/spec.md` (12 requirements: entrance check, when to try, which cell, replaceable choice rule, value order, copies, dropping a branch, going back a level, final answers, attempt limit, interruption, nothing left running), from D8, D9, D11–D15; `openspec validate --strict` passes, specs artifact complete. Flagged four points that are Claude's additions, not user decisions: values tried one at a time in increasing order, each new branch counting as one attempt, a parent failing when all its values fail, and "solution" returning the grid without counts. Stopped before the tasks. Meta: the second capability turns the tree-of-attempts decisions into tests; Claude's gap-filling is shown apart for the user to decide.

### 2026-12-11 19:45 · User · specs
Validated the attempt-search spec and Claude's four added points; decided that "solution" also returns the counts.

### 2026-12-11 19:45 · Claude · specs
Applied: "solution" returns the grid and its counts (attempt-search spec and design D12). Recorded the validated additions in design D13 (values tried one at a time in increasing order, one new branch = one attempt, going back one level when every value fails) and changed the D11 and D13 examples to try 3 before 7. Validation passes. Meta: gap-filling done while writing the specs flows back into the design once the user validates it, so the design stays the record of decisions.

### 2026-12-11 19:46 · User · process
Asked Claude to write a hand-over prompt for the next session.

### 2026-12-11 19:46 · Claude · process
Wrote `docs/prompt-5.md`: hand-over prompt for the next session, to write the change's tasks without code. It asks first for the order of the work, explained in the user's words, then a stop for the user's decision, then tasks.md with Claude's additions flagged and each task linked to a spec requirement or design decision and to its check. Meta: file-based hand-over between sessions, reusing the prompt shape that worked, with the pace rule carried inside the prompt.

### 2026-12-11 19:48 · User · process
Asked Claude to read `docs/prompt-5.md`, say where the project stands and roughly how much time is left.

### 2026-12-11 19:48 · Claude · process
Status report, no file changed besides this journal: the first change (`first-event-architecture`) has its proposal, design (D1–D15) and two validated specs; its tasks are the next step (prompt-5), then implementation. Gave a rough time estimate tagged as a hypothesis, based on today's pace (about 8 hours from project start to validated specs), and noted that `docs/project-one-pager.md` is out of date. Meta: a checkpoint where the user asks for the map and the remaining distance; the estimate is extrapolated from the journal's own timestamps, not from a plan.

### 2026-12-11 19:50 · User · process
Asked Claude to update `docs/project-one-pager.md`.

### 2026-12-11 19:50 · Claude · process
Updated `docs/project-one-pager.md`: new section "The chosen design, in short" in the user's vocabulary (cells, waves, addresser, receiver, interpreter, tree of attempts, entrance check, history), and the steps table replaced by a dated "Where we are" table (domain, literature check, design and specs done; tasks next; the pending fix of the brief and `CLAUDE.md` listed). Meta: bringing the plain-language summary back in line with the decisions, so it no longer shows the project at its morning state.

### 2026-12-13 20:55 · User · process
Asked Claude to read `docs/prompt-5.md` and follow it: propose the order of the work for `tasks.md`, then stop.

### 2026-12-13 20:55 · Claude · tasks
Read the proposal, design (D1–D15), both specs, `openspec/config.yaml` and the tasks format. Proposed the order of the work in seven groups (setup, calculations without processes, one cell, one branch of waves, tree of attempts, history, end-to-end checks), with a recommendation of "calculations first, then processes" and its alternative "a thin end-to-end skeleton first". Flagged that `proposal.md` lists "any code" as out of scope, which conflicts with implementation tasks. No file changed besides this journal; waiting for the user's decision. Meta: first step of the tasks artifact, where only the order is discussed before any task is written, following the pace rule carried in the hand-over prompt.

### 2026-12-13 21:00 · User · process
Did not understand "any code", the proposed order or the groups; asked Claude to restate where the project stands and what the next steps are.

### 2026-12-13 21:00 · Claude · process
Re-explained in plain words, no file changed besides this journal: "any code" is the line of `proposal.md` that says this change writes no code; the project map (what is done, the current step, what comes next); what "order of the work" and "groups" mean, with the seven groups restated as stages of building the solver. Meta: Claude went too fast again and used OpenSpec and planning jargon the user does not share; the pace rule applies to vocabulary as much as to deliverables.

### 2026-12-13 21:20 · User · tasks
Decided: the code belongs to the same change, so the "any code" line of `proposal.md` goes; validated the order of the work in seven groups.

### 2026-12-13 21:20 · Claude · tasks
Removed "Any code" from the out-of-scope list of `proposal.md`, added the Elixir implementation to "What Changes" and differential tests to "Out of scope". Wrote `tasks.md` with the decided order and group 1 only (setting up: project, problem described with the engine's words, index and "sees", Sudoku description, set of grids), four of six tasks flagged as Claude's additions; `openspec validate --strict` passes. Raised two questions found in the specs before writing group 2: who keeps only the cells that still have a value (interpreter or addresser), and what order makes a cell take a value ("only place", and trying a value). Meta: writing the task list one group at a time; turning specs into tasks exposes gaps the specs left vague, which go back to the user instead of being decided silently.

### 2026-12-13 21:28 · User · architecture
Q1: chose (a). The interpreter reads a grid and says which groups get which order; the addresser knows nothing of the grid, only who talks to whom, in a distributed spirit (as if 81 cells ran on 80 servers). Q2: no idea yet; asked Claude to read the literature, with a first intuition of one order "remove candidates" carrying a list.

### 2026-12-13 21:28 · Claude · architecture
Applied Q1 to `design.md` (example of one wave, D4 with the user's reason and the alternative set aside, D6 elimination) and to the wave-propagation spec (addresser and elimination requirements, new scenario "the addresser does not look at the grid"); flagged as a deduction that the order names its source cell as an exception ("except 3.4"). Validation passes.

### 2026-12-13 21:28 · Claude · research
For Q2, read the Gecode `IntView` reference page and re-read Norvig's essay (Choco's javadoc did not load); added section 2.13 to `docs/csp-literature-review.md`. Found that Gecode offers "remove one", "remove a list", "keep only a list" and "take a value", all of which only remove candidates, and that Norvig builds "take a value" from "remove one". Waiting for the user's decision on Q2. Meta: a gap found while writing tasks sent the work back to the sources before any decision, with the failed source reported as such.

### 2026-12-13 21:31 · User · architecture
Likes option (b), two orders, but asked when the solver would send "keep only" rather than "remove".

### 2026-12-13 21:31 · Claude · architecture
Explained, no file changed besides this journal: "remove" when the solver knows what is impossible for a whole group (elimination, addressed to groups); "keep only" when it knows the only possibilities of one cell (only place, and the value tried by the tree, addressed to one cell); gave pairs as a later example where lists matter. Noted the consequence that an order may then name a cell directly, not only groups. Waiting for the decision. Meta: the user tests an option against concrete uses before choosing it.

### 2026-12-13 21:33 · User · architecture
Suggested starting with option (a), one order "remove {…}", because moving from (a) to (b) later looks easy while starting with (b) costs more; asked Claude's opinion.

### 2026-12-13 21:33 · Claude · architecture
Agreed with starting with (a), with two corrections: the extra cost of (b) is small (one more kind of order in the cell), and the "order aimed at one cell" consequence also exists in (a), since "only place" and the tree's attempt send "remove {…}" to a single cell. Listed what would change when moving to (b). No file changed besides this journal; waiting for confirmation. Meta: Claude corrected its own previous framing, which had attributed to (b) a cost that (a) shares.

### 2026-12-13 21:35 · User · architecture
Decided option (b): two orders, "remove {…}" and "keep only {…}". Cells knowing "keep only" seems really good; the interpreter and the tree sending it is a plus; tests are needed anyway; "keep only" is much more readable.

### 2026-12-13 21:35 · Claude · architecture
Applied (b): `proposal.md` vocabulary (two kinds of orders with lists), `design.md` D3 (the two orders, when each is used, the user's reasons, alternative (a) set aside with Norvig and Gecode as sources), D4 (an order aims at groups or at one cell), D6 (only place sends "keep only {7}"), D13 (the attempt sends "keep only {3}" to the copy); wave-propagation spec (new requirement "A cell understands two orders" with three scenarios, a scenario for an order aimed at one cell, only place updated); attempt-search spec (the copy receives "keep only"). Validation passes. Meta: the user weighed simplicity against readability and chose readability, a choice partly driven by the talk demo.

### 2026-12-13 21:36 · User · tasks
Go for group 2 of the tasks.

### 2026-12-13 21:36 · Claude · tasks
Wrote group 2 of `tasks.md` (10 tasks: orders and grids as data, applying an order to a cell's state, entrance check, interpreter elimination / only place / verdicts / changed groups / generic calculation, addresser, choice rule), each linked to its spec requirement or design decision and its test. Flagged as Claude's additions: the cell's reasoning split from the cell process, the interpreter reporting the groups it re-checked, and the deduction that elimination only concerns cells that changed in the last wave (otherwise waves never reach calm). Validation passes. Meta: turning requirements into checkable steps surfaced an unstated condition of the specs (calm needs orders not to repeat).

### 2026-12-13 21:43 · User · architecture
Three points on group 2. (1) The lookup "which groups contain this cell" is needed by both the interpreter (2.7) and the addresser; does that mean they should be merged? (2) Validated the deduction of 2.4. (3) How will cells be written: a pure function (cell at n, wave of orders) → (cell at n+1, its announcement), or 81 long-lived processes created at the start of a branch, each receiving the orders?

### 2026-12-13 21:43 · Claude · architecture
Applied point 2 to the Elimination requirement of the wave-propagation spec (only cells that changed in the last wave; new scenario "a cell solved earlier gives no new order"); validation passes. On point 1, recommended keeping the two roles apart and making the index a small shared piece both consult. On point 3, answered "both, in two layers": the pure function is task 2.2, and the process of group 3 keeps the state and calls that function on each wave (D1). Waiting for the user's decisions. Meta: the user spots a shared mechanism between two parts and questions the split; Claude separates "sharing a tool" from "sharing a role".

### 2026-12-13 21:45 · User · architecture
Decided: a shared index, two separate roles (interpreter and addresser); OK for the two layers of a cell.

### 2026-12-13 21:45 · Claude · architecture
Applied: `design.md` D1 (a cell in two layers, calculation and process, with an example) and D4 (the index as a small shared piece answering "which groups contain this cell?" and "which cells are in this group?"; merging interpreter and addresser set aside). In `tasks.md`, task 1.4 now builds the shared index and task 2.2 is marked as validated. Validation passes. Meta: a question about duplication ended in naming a shared piece rather than merging roles.

### 2026-12-13 21:46 · User · tooling
Asked whether a /clear is needed now, and if so whether the project state must first be dumped into a new prompt.

### 2026-12-13 21:46 · Claude · tooling
Answered, no file changed besides this journal: not needed yet, since the session is still within the tasks step and the context is not saturated; the natural point for a /clear is when tasks.md is finished and validated, before implementation. Everything decided is already in files (design, specs, tasks.md, journal), so a short hand-over prompt pointing to them is enough; offered to write it then. Meta: deciding when to cut a session; state lives in files, so the hand-over prompt only needs to point and give the next step.

### 2026-12-13 21:47 · User · tasks
Go for group 3.

### 2026-12-13 21:47 · Claude · tasks
Wrote group 3 of `tasks.md`, "One living cell" (4 tasks: start a cell process, answer each wave once using the calculation of 2.2, keep the state between waves, stop with its receiver), each linked to its spec requirement or design decision and its test; flagged as Claude's addition that the announcement carries the cell's name. Validation passes. Meta: the second layer of a cell is planned as a thin shell around the already-tested calculation.

### 2026-12-13 21:49 · User · tasks
Validated tasks 3.2 to 3.4; asked why task 3.1 gives the cell "the process it answers to".

### 2026-12-13 21:49 · Claude · tasks
Explained, no file changed besides this journal: a process must name the recipient of its messages; two options, (a) the receiver is given once when the cell starts, (b) each wave says who sent it and the cell answers the sender. Recommended (b): the cell then knows nothing about its surroundings, and the attachment of 3.4 comes from the receiver starting its own cells. Waiting for the decision. Meta: a detail Claude slipped into a task as obvious turned out to be a design choice the user had not made.

### 2026-12-13 21:52 · User · architecture
Chose (b), a cell answers whoever sent the wave, thinking it also allows parallelism. Asked whether there will be only 81 cells, or 81 new cells at each copy (81, then 162, and so on).

### 2026-12-13 21:52 · Claude · architecture
Applied (b) to `design.md` D5 (with the alternative set aside) and to task 3.1. Answered: parallel branches come from the copies (D9), not from (b), which mainly keeps the cell ignorant of its surroundings; and the number of living cells is 81 times the number of branches alive, which is the path from the start to the branch being tried, since dropped branches are stopped (D11) and parents wait (D13). Validation passes. Meta: Claude corrected an over-attributed benefit before it became a reason in the record, and answered a comprehension question with the decisions already taken.

### 2026-12-13 21:53 · User · tasks
Go for group 4.

### 2026-12-13 21:53 · Claude · tasks
Wrote group 4 of `tasks.md`, "One branch running waves" (5 tasks: the receiver's counting as a calculation, starting a branch with its attached cells, an empty first wave, the loop of waves until calm / invalid / solved with its count of waves, starting a branch from any list of states). Flagged as Claude's additions: the receiver in two layers, the empty first wave to read the starting states, and starting a branch from a copy. "Candidates only shrink" is left to group 6, where the history makes successive grids visible. Validation passes. Meta: the first end-to-end piece is planned on the tiny non-Sudoku problem before real grids.

### 2026-12-13 21:55 · User · tasks
Go for group 5.

### 2026-12-13 21:55 · Claude · tasks
Wrote part 1 of group 5 in `tasks.md`: the tree's decisions as a calculation (5.1 notebook and trying on calm, 5.2 values in increasing order, 5.3 going back one level and "no solution", 5.4 final answer "solution"). Flagged as Claude's additions: the tree in two layers, and the count of waves as the total over all branches. Stopped before part 2 (the tree as a process) because writing it exposed an open question: how a copy is made, from the calm grid the parent reported or by asking the parent's cells again. Validation passes. Meta: the same "calculation then process" split as for cells and the receiver; the copy mechanism, left implicit in D9, surfaces only now.

### 2026-12-13 21:57 · User · architecture
Chose (ii): for each copy, ask the parent's cells again.

### 2026-12-13 21:57 · Claude · architecture
Recorded in `design.md` D9 how a copy is made: the parent's receiver sends an empty wave, the answers give the states, the tree starts the new branch with "keep only {value}" on the tried cell; copying from the kept calm grid set aside as a later optimisation. Validation passes. The question on the total count of waves (task 5.4) is still open. Meta: an implicit mechanism of the design made explicit before the tasks that depend on it.

### 2026-12-13 22:01 · User · architecture
On the count of waves: both totals are needed, and more generally an evolving structure (an Elixir struct) carried along the solve, holding several figures and logs: how many possibilities, how many lost ones, after how many descents (new branches) a branch is dropped, 2 or 17, and so on. Compared it to a state, a status, or a "session" pattern.

### 2026-12-13 22:01 · Claude · architecture
Restated the idea, no file changed besides this journal: a struct of counts, filled by the tree as the solve goes and returned with every final answer, easy to extend with new fields. Proposed a first list of figures, separated what the struct counts during the solve from what can be found afterwards in the history, and asked the user to choose the first list, the meaning of "after how many" (waves inside the branch, or depth in the tree), and the struct's name. Meta: the user turns a single counter into an observation tool, which also serves the talk; Claude asks before fixing the list, so as not to overbuild.

### 2026-12-13 22:03 · User · architecture
Validated the list of counters; "after how many" means both the waves inside the branch and the depth in the tree; named the structure "compteurs" (counters).

### 2026-12-13 22:03 · Claude · architecture
Recorded the counters in `design.md` D12 (definition, first fields with examples, "during the solve" vs "afterwards from the history", the two-number alternative set aside), replaced "counts" with "counters" in the attempt-search spec, added the requirement "The counters describe the whole solve" with a worked scenario, and in `tasks.md` split old 5.4 into 5.4 (the counters) and 5.5 (final answers "solution" and "no solution"). Claude's extension flagged: "no solution" now also returns the counters. Validation passes. Meta: a question about one number grew into a named observation structure, decided by the user, with a boundary against the history.

### 2026-12-13 22:04 · User · tasks
Validated that "no solution" also returns the counters; go for part 2 of group 5.

### 2026-12-13 22:04 · Claude · tasks
Wrote part 2 of group 5 in `tasks.md` (5.6 tree process and copies by empty wave, 5.7 stopping a dropped branch, 5.8 nothing left running, 5.9 limit of attempts, 5.10 interruption, 5.11 the solver's front door with the entrance check), each linked to its spec requirement or design decision and its test. Left the comparison of two choice rules on a corpus to group 7. Validation passes. Meta: the process layer of the tree is planned as the executor of decisions already tested as a calculation.

### 2026-12-13 22:05 · User · tasks
Go for group 6.

### 2026-12-13 22:05 · Claude · tasks
Wrote group 6 of `tasks.md`, "The history beside the solver" (6.1 branch labels and parents, 6.2 the history process with reading back, 6.3 publishing without waiting and solving the same without the history, 6.4 "candidates only shrink" checked on the history). Flagged as Claude's additions: reading back a branch's grids in order, and the check that stopping the history halfway changes nothing. Validation passes. Meta: the history is planned last among the parts because it only observes; it then serves as the tool for an invariant test.

### 2026-12-13 22:05 · User · tasks
Go for group 7.

### 2026-12-13 22:05 · Claude · tasks
Wrote group 7 of `tasks.md`, "End-to-end checks" (7.1 an independent Sudoku checker sharing no code with the solver, 7.2 the whole set of grids end to end, 7.3 the two choice rules compared side by side, 7.4 the one-pager brought up to date), plus a "Workflow follow-up" section (archive; correcting the brief and `CLAUDE.md` as a separate step). `tasks.md` is complete: 7 groups, 44 tasks; `openspec validate --strict` passes. No implementation started, as the hand-over prompt asks. Meta: end of the tasks step, written one group at a time with the user's validation between groups; on the way, six design questions surfaced and were decided by the user.

### 2026-12-13 22:07 · User · process
Asked Claude to write the hand-over prompt for the next session.

### 2026-12-13 22:07 · Claude · process
Wrote `docs/prompt-6.md`: start the implementation with group 1 of `tasks.md` only, one task at a time, explained in the user's words before and after, ticked only when its check passes, with a stop on any hidden choice and a rule against invented grids; then a stop before group 2. Updated the "Where we are" table of `docs/project-one-pager.md` (tasks done, implementation next). Meta: end of the tasks session; the hand-over carries the pace rule into the first coding session, where the risk of going too fast is highest.

### 2026-12-13 22:09 · User · implementation
Started the implementation session from `docs/prompt-6.md` (group 1 only). For task 1.1, named the project `csp` and chose two separate apps (umbrella) over two folders in one app, so that the split between the engine and Sudoku is enforced by the tool.

### 2026-12-13 22:09 · Claude · implementation
Task 1.1 done: an umbrella project at the root (`mix.exs`, `config/`, `README.md`), with `apps/csp` (generic engine, `CSP.*`, no dependency) and `apps/sudoku` (`Sudoku.*`, depends on `csp` only). One test per app checks the direction of the dependency. The first run had 1 failure in Claude's own test (it reloaded the project from inside itself); after a fix, `mix test` gives 0 failures in both apps. Unasked naming: the umbrella shell is called `sudoku_solver_csp` (it holds no code). Meta: first code of the project; the session stopped before writing anything to ask about names the design left open, and the user picked the stricter structure.

### 2026-12-13 22:10 · User · implementation
Go for task 1.2.

### 2026-12-13 22:10 · Claude · implementation
Task 1.2 done: the "Project state" of `CLAUDE.md` now describes the umbrella (`apps/csp`, `apps/sudoku`, one-way dependency) and lists the commands (compile, test all, test one app, test one file, format and format check). Each command was run as written: all exit 0, 1 test and 0 failures per app. Claude's first checking script was itself wrong (zsh did not split the commands into words), and was fixed before concluding. Meta: the project's guidance for future sessions now matches the code; a check of the checking tool was needed.

### 2026-12-13 22:13 · User · implementation
Asked Claude to chain the tasks and stop only for choices. For task 1.3, chose `CSP.Model` (over `CSP.Problem`) and `:all_different` (over `:no_value_twice`), i.e. the literature's words for the code, and gave rules a name ("A B C").

### 2026-12-13 22:13 · Claude · implementation
Task 1.3 done: `CSP.Rule` (name, kind, cells) and `CSP.Model` (cells in a fixed order, starting candidates as sets, starting values, rules), plain data with no checks (left to the entrance check, task 2.3). The first run failed because Claude wrote into a folder it had not created; after the fix, 4 tests and 0 failures. Meta: the user's own words stay in the docs and the talk, while the code takes the classic CSP names; both vocabularies now coexist, a point to keep visible for the glossary.

### 2026-12-13 22:18 · Claude · implementation
Task 1.4 done: `CSP.Index`, built once from the rules, answers "groups of a cell", "cells of a group" and "cells a cell sees" (in the cells' order). The A, B, C test passes, plus one added by Claude (a cell in two groups, a cell in none). 6 tests, 0 failures. Meta: the shared directory of D4 is the first piece used by two parts.

### 2026-12-13 22:18 · User · implementation
For task 1.5, asked that names in memory be independent of their text and sortable, and that turning them into text be changeable: a cell is shown "L3C4", groups "row 3", "column 4", "block 2".

### 2026-12-13 22:18 · Claude · implementation
Task 1.5 done: `Sudoku` describes 81 cells `{:cell, row, column}` and 27 `:all_different` rules named `{:row, n}`, `{:column, n}`, `{:block, n}` (blocks numbered left to right, then top to bottom); `Sudoku.Text` holds all the text: labels and reading a one-line grid. Claude's choices, flagged: the reader rejects a wrong length or an unknown character, but reads any digit including 0, leaving "value not allowed" to the entrance check. 3.4 is in row 3, column 4, block 2 and sees 20 cells; 7 tests, 0 failures. Meta: the user separated representation from display, a classic domain-model move, made from their own need.

### 2026-12-13 22:24 · User · implementation
For task 1.6: agreed to derive the two missing grids (two 5s in row 4, malformed) from a sourced grid; chose that `0` is an empty cell too; asked to reuse the graded grids already downloaded for an earlier workshop (`sudoku-ai-workshops/01-sudoku-openspecs`), in one or more `.txt` files.

### 2026-12-13 22:24 · Claude · implementation
Task 1.6 done: `apps/sudoku/test/grids/` holds the 4 x 20 graded grids of the user's workshop, copied verbatim (source found in that workshop's README: the public-domain Sudoku Exchange puzzle bank, solutions from an independent solver, checked unique), Norvig's grid1 (with its published solution) and grid2 (fetched from norvig.com/sudoku.html by a sub-agent), and two grids derived from grid1, each with its exact modification. A test loader and 3 tests: every grid loads (84), the four required kinds are present, every published solution keeps its givens. 11 tests in `sudoku`, 0 failures. The reader now takes `0` as empty, so the malformed grid is "80 characters", rejected at reading; the front door (task 5.11) will have to turn that into "model error". `CLAUDE.md` notes where the grids live and the rule "no grid without its source". Group 1 complete. Meta: the "never invent a grid" rule worked: Claude asked before deriving, and the user's earlier workshop supplied a sourced corpus; the projects now feed each other.

### 2026-12-13 22:39 · User · implementation
Go for group 2. For task 2.1, chose a struct `CSP.CellState` for a cell's state, and the literature's names; after Claude corrected its own example (in the literature an "event" is what comes out of a variable, i.e. the announcement, not the order), kept `CSP.Order` with `:remove` / `:keep_only`, and `CSP.Store` for the grid.

### 2026-12-13 22:39 · Claude · implementation
Task 2.1 done: `CSP.CellState` (candidates and value; one candidate left means solved), `CSP.Order` (`:remove` or `:keep_only`, a set of values, aimed at groups with exceptions or at one cell), `CSP.Store` (every cell's state plus the cells that changed). 4 tests. Task 2.2 done: `CellState.apply_orders/2`, the calculation layer of a cell; the six scenarios pass, plus two of Claude's (reversed order gives the same result; no order, no change). 17 tests in `csp`, 0 failures. Meta: Claude caught a wrong mapping in its own proposed options before it became a name in the code; the vocabulary is now a mix chosen term by term by the user.

### 2026-12-13 22:41 · User · implementation
For task 2.3, named the entrance check `CSP.ModelCheck` (matching `CSP.Model`) and chose problems as plain data with sentences made apart.

### 2026-12-13 22:41 · Claude · implementation
Task 2.3 done: `CSP.ModelCheck.check/2` returns `:ok` or every problem found (cell named twice, rule naming an unknown cell, starting value not allowed or for an unknown cell, unknown rule kind); `describe/2` makes a sentence with the caller's labels ("rule row 3 names cell L10C3, which does not exist"). Claude's choices, flagged: the known kinds default to `[:all_different]` and can be passed in; "allowed" means "among the cell's starting candidates". The three spec scenarios pass on Sudoku, plus generic tests on A, B, C. 23 + 14 tests, 0 failures. Meta: the data/text split chosen for names in 1.5 is reused for error messages; the user's earlier decision becomes a pattern.

### 2026-12-13 22:43 · User · implementation
For task 2.4, kept `CSP.Interpreter` (their word) and chose a struct for its answer (`CSP.Interpretation`: verdict, orders, re-checked groups).

### 2026-12-13 22:43 · Claude · implementation
Task 2.4 done: `CSP.Interpreter.run/3` (grid, rules, index) gives, for each cell that changed and is solved, "remove {value}" in its `:all_different` groups except itself; orders come out sorted by cell, so that runs are reproducible; the verdict is still only "orders" or "calm" (full verdicts in 2.6). Both scenarios pass on Sudoku; a test helper builds Sudoku grids. Writing 2.5 then exposed a hidden assumption: "only place" is sound only when a group has as many values as cells (true in Sudoku, not for "no value twice" in general); asked the user. Meta: making the engine generic surfaces a Sudoku assumption hidden in a deduction the user does by hand.

### 2026-12-13 22:46 · User · implementation
Did not understand the question on "only place" in a generic engine.

### 2026-12-13 22:46 · Claude · implementation
Re-explained it in plain words with a hand-solving analogy (a group where some values may be left out), with no change to the code, and waited for the user's answer. Meta: a question phrased in Claude's terms ("must every value appear?") failed; the pace rule asks to restate with an example before asking again.

### 2026-12-13 22:49 · User · implementation
Asked about the impacts of both options on extensibility (e.g. a Sudoku with 4 values per group) and on abstraction.

### 2026-12-13 22:49 · Claude · implementation
Compared the two options (counting values vs cells; a second rule kind "each value exactly once") on a 4x4 Sudoku, on problems where values may be left out, on what the model says vs what the engine infers, and on cost. No code changed. Meta: the user evaluates an option by its effect on the model's generality, not on the current puzzle.

### 2026-12-13 22:52 · User · implementation
Asked what "the 27 Sudoku rules change kind" means. Gave an intuition: "as many unique values as cells" is a construction rule of the grid, to be stated in one place with the other rules, rather than spread inside the engine.

### 2026-12-13 22:52 · Claude · implementation
Explained the change of kind on the code line that builds each rule; said where the user's intuition fits (D2: the problem's laws live in the rules, the interpreter only knows how to reason with each kind), separated "stating the law" (model) from "knowing how to deduce from it" (interpreter), and suggested stating it per rule rather than for the whole grid (Killer Sudoku cages as a counter-example). No code changed. Meta: the user reframes a technical option as a domain statement ("a construction rule of the grid"), which moves the knowledge from the engine to the model.

### 2026-12-13 22:57 · User · architecture
Decided: a second rule kind `:exactly_once` ("each of these values exactly once"), stated in the model rule by rule, with its values written in the rule; Sudoku's 27 rules and the A, B, C "only place" example use it. Reason given by the user: "each value appears once" is a construction rule of the problem, to be stated with the other rules rather than inferred inside the engine.

### 2026-12-13 22:57 · Claude · implementation
Recorded the decision as design D16 (with both alternatives set aside), updated the "Only place" requirement and the A, B, C scenario of the wave-propagation spec, added a scenario "no only place under no value twice", and amended tasks 1.5, 2.5 and 2.8; `openspec validate --strict` passes. Code: `Rule.exactly_once/3` carries its values; `ModelCheck` knows both kinds and rejects a count of values different from the count of cells; Sudoku rules are `:exactly_once` 1..9; the interpreter does elimination for both kinds and only place for `:exactly_once`. The A, B, C each {1, 2} "no solution" scenario keeps `:all_different`, since under `:exactly_once` it would be a model error. Two of Claude's test edits broke the test file's syntax before a clean rewrite. Task 2.5 done: 27 + 17 tests, 0 failures. Meta: a technical question Claude first posed badly became, through the user's reframing, a domain decision that makes the model say more.

### 2026-12-13 22:58 · Claude · implementation
Tasks 2.6, 2.7 and 2.8 done. 2.6: verdicts `:invalid` (a cell with no candidate, a value twice in a re-checked group, a value of an `:exactly_once` rule with no place left), `:solved`, `:orders`, `:calm`, in that priority (Claude's choice, flagged); the five scenarios pass, including Norvig's published solution read as solved. A first scripted edit missed its target because the formatter had rewritten the file; redone with the edit tool. 2.7: tests show the re-checked groups (3.8 and 6.8 -> 5 groups; first wave -> 27), plus one of Claude's showing that a group not re-checked is not looked at. 2.8: same input twice gives the same answer, on Sudoku and on A, B, C with no Sudoku code. 28 + 26 tests, 0 failures. Meta: the interpreter, the heart of the deductions, is complete as a calculation before any process exists.

### 2026-12-13 23:00 · User · implementation
For task 2.9, named the addresser's module `CSP.Router` (a common computing word, over their own word "addresser"), and chose a struct for a labelled order.

### 2026-12-13 23:00 · Claude · implementation
Task 2.9 done: `CSP.Router.label/2` takes only the orders and the index (no grid can be given to it) and returns `CSP.LabelledOrder` structs keeping the original order plus its recipients. The three scenarios pass (20 recipients for 3.4's order; 3.2 alone; 3.6 still a recipient), plus a generic A, B, C test. 29 + 29 tests, 0 failures. Meta: the user's word stays in the docs ("addresser") while the code takes "router"; the glossary will need both columns.

### 2026-12-13 23:02 · User · implementation
For task 2.10, chose `CSP.Heuristic` (the literature's word) and one module per rule behind a shared contract.

### 2026-12-13 23:02 · Claude · implementation
Task 2.10 done: the `CSP.Heuristic` behaviour (`choose(grid, index, cells)`), the user's rule `FewestThenMostSolvedSeen` (the default) and the classic `FewestThenMostUnsolvedSeen`. The three scenarios pass on grids built from the index (4.4 sees exactly 15 solved cells and 7.2 sees 9; 1.2 and 8.8 both see 12); the classic rule, plugged in alone, picks 7.2 on the same grid. 29 + 34 tests, 0 failures. Group 2 complete (16/44). Meta: every part that only calculates is now written and tested without any process, as the user ordered; one design decision (D16) came out of this group.

### 2026-12-13 23:03 · User · process
Asked Claude to write in the journal what worked well and what worked less well in this implementation session (groups 1 and 2).

### 2026-12-13 23:03 · Claude · process
Retrospective of the first implementation session (groups 1 and 2, 16/44 tasks).

What worked well:
- Stopping on every hidden choice. About fifteen naming or format questions were asked instead of decided silently. The user's answers often differed from Claude's recommendation (umbrella, `CSP.Model`, `:all_different`, `CSP.CellState`, `CSP.Router`, names in memory separate from their text), which shows the questions were real choices.
- The "calculation first, process later" order. The whole interpreter, the addresser, the entrance check and the choice rule were tested without any process, in small steps that were fast to check.
- The rule "never invent a grid". Claude asked before deriving grids, and the user's earlier workshop provided a sourced corpus of 80 graded grids. The projects now feed each other.
- Making the engine generic surfaced a real domain question: "only place" assumes that every value must appear. Through the user's reframing ("a construction rule of the grid"), it became decision D16 (`:exactly_once`), recorded in the design, the specs and the tasks before the code.
- Honest reporting: every failure was shown, and every task was ticked only after its check passed.

What worked less well:
- Claude's questions were sometimes posed in Claude's terms. The "only place" question was not understood the first time and had to be explained again with an example. It took three exchanges before the user could decide.
- One of Claude's proposed options was wrong: `CSP.Event` was offered for the order, while in the literature an event is what comes out of a variable (the announcement). Claude corrected it, but only after the user had picked "the literature's names".
- Claude's own mistakes slowed the work: a test that reloaded its own project, a file written into a folder not yet created, a shell loop that did not split commands under zsh, two scripted edits that broke a test file's syntax, and one edit that missed its target after the formatter had rewritten the file. None reached a ticked task, but each one cost a round trip.
- Pace: after "chain the tasks", Claude moved through several tasks per turn. The user still followed thanks to the questions, but the summaries per task were short, and some choices Claude made alone (verdict priority, rule values, error formats) were only flagged in passing.
- The vocabulary is now split. The docs use the user's words (addresser, grid, order) and the code mixes them with the literature's words (`CSP.Router`, `CSP.Store`, `CSP.Heuristic`). This was decided term by term, but no glossary lists the pairs yet.

To carry forward: pose each question with a concrete example from the start; check a proposed option against the literature before offering it; edit files with the edit tool rather than with scripts; keep a short glossary that maps the user's words to the code names.

Meta: the first coding session confirms the talk's thesis on a small scale. The value came less from the code Claude produced than from the moments where the code forced a domain question back to the user.

### 2026-12-13 23:04 · User · implementation
Go for group 3. For task 3.1, chose `CSP.Event` for the announcement (the literature's word, accepting the nuance that it is also sent when nothing changed), a GenServer for the cell process, and a wave number carried by each wave and copied into each announcement.

### 2026-12-13 23:05 · Claude · implementation
Tasks 3.1 to 3.3 done. `CSP.Event` (cell, wave, changed, state) and `CSP.Cell` in two layers: `react/4` (keeps the orders carrying the cell's name, applies them, builds the announcement) and a GenServer that runs it and answers the wave's sender. Claude's choices, flagged: the message shapes `{:wave, sender, number, labelled_orders}` and `{:event, event}`. Tests: an empty wave to 3.8 (3.1); the four scenarios plus a cell named "A", each checking that exactly one announcement arrives (3.2); 3.8 keeping its state over two waves (3.3). One test did not compile at first (a module attribute calling a private function). 36 + 34 tests, 0 failures. Task 3.4 hides a choice about how stopping spreads, asked to the user. Meta: the first process of the project is a thin shell around a calculation already tested.

### 2026-12-13 23:07 · User · architecture
For task 3.4, chose links plus the rule "a receiver is always stopped with :shutdown" to make a branch's cells stop with their receiver.

### 2026-12-13 23:07 · Claude · implementation
Task 3.4 done, and the rule recorded in design D11 with the two alternatives set aside. Two tests with a stand-in receiver: stopped with :shutdown, its cell stops; ending normally, it leaves its cell running (the reason for the rule). Claude's first version of the second test did not show what its title claimed (it killed the stand-in); Claude spotted this on rereading and rewrote it before ticking. 38 + 34 tests, 0 failures. Group 3 complete (20/44). Meta: an Elixir detail (a normal exit does not pass on through links) turned into a design rule; the test that shows the trap is kept as documentation.

### 2026-12-13 23:12 · User · implementation
Go for group 4. Named the receiver `CSP.Receiver` (their word). For task 4.5, chose that an attempt's "keep only {value}" travels as an order in the new branch's first wave.

### 2026-12-13 23:12 · Claude · implementation
Group 4 done (25/44). 4.1: `Receiver.count/2`, the receiver's counting as a calculation (80 of 81 -> wait; 81st -> grid; A, B, C in any order -> same grid). 4.2: the receiver as a GenServer starting its cells linked to it; stopping it with :shutdown stops them. 4.3 and 4.4: the loop of waves (first wave reads the states with every cell counted as changed; then interpreter -> router -> next wave, until calm, invalid or solved; outcome and wave count sent to the starter). A, B, C -> calm in 3 waves with C = 3; Norvig's grid1 -> solved with every rule holding; two 5s in row 4 -> invalid. 4.5: a branch started from the calm grid of Norvig's grid2 (which indeed reaches calm by waves alone, as Norvig's essay says), with the chosen cell's "keep only" in its first wave. Claude's choices, flagged: an optional observer receiving each grid (future plug for the history), the outcome message shape, counting every wave including the first, and `Model.starting_states/1`. The 4.5 decision is recorded in design D9. One failure on the way: Claude's test expected 2 waves for A, B, C, the code gave 3, and the code was right (the elimination after C is solved needs one more wave). 43 + 37 tests, 0 failures. Meta: first end-to-end run of the event-driven architecture, on a toy problem and on a real grid, through the same parts.

### 2026-12-13 23:15 · User · implementation
Asked Claude to update the journal if needed, then continue with group 5.

### 2026-12-13 23:18 · User · implementation
For group 5, chose `CSP.Search` (the literature's word) for the tree of attempts, `CSP.Notebook` and `CSP.Counters` (their words).

### 2026-12-13 23:18 · Claude · implementation
Group 5 part 1 done (5.1 to 5.5, 30/44): the tree's decisions as a calculation, `Search.start/3` and `Search.report/3` returning the new notebook and actions (start a branch from a copy, stop a branch, answer). Every scenario passes with no process: trying on calm, values in increasing order, going back one level, A, B, C each {1, 2} -> no solution with no Sudoku code, the counters of the spec's worked example (2 attempts, 1 dropped, 12 waves, 9 for the winner, depth 1), and the final answers stopping every living branch. Claude's choices, flagged: branches numbered from 0; the winner is stopped too after a solution (so that nothing is left running, task 5.8); "winning waves" summed along the path from the start. 44 + 45 tests, 0 failures. Meta: the hardest logic of the solver (backtracking) was written and checked as plain data in, plain data out, before any process exists.

### 2026-12-13 23:21 · Claude · implementation
Tasks 5.6 to 5.8 done (33/44). 5.6: the receiver answers a copy request with an empty wave (not counted, not observed); the tree process in `CSP.Search` carries out its calculation's actions, starts receivers linked to itself and traps their :shutdown exits; Norvig's grid2 is now solved by the tree with every rule holding, and a child's attempt leaves its parent's cells equal to the parent's calm grid. The spec's 5.5 / 2.5 example could not be reproduced on a real grid without inventing one, so the "parent untouched" check uses grid2 instead (flagged). 5.7 and 5.8: with an observer message `{:branch_started, receiver, cell_pids}` (Claude's addition, flagged), tests show that every dropped branch's receiver and 81 cells stop, that nothing runs after a solution, and that killing the tree stops everything. The suite was run three times to check these timing-dependent tests: stable. 44 + 50 tests, 0 failures. Meta: the process layer added no new reasoning; every decision it carries out was already tested as data.

### 2026-12-13 23:25 · User · implementation
For task 5.11, chose `CSP.Solver` for the engine's front door and `Sudoku.solve` for a grid written as text.

### 2026-12-13 23:25 · Claude · implementation
Tasks 5.9 to 5.11 done; group 5 complete (36/44). 5.9: a `:budget` of attempts; when the tree would go beyond it, "limit reached" with the counters at exactly the budget and no grid; on Norvig's grid2, a budget one below the attempts it needs gives "limit reached", and the same budget twice gives the same answer and counters. 5.10: `Search.interrupt/1` gives "interrupted" with the counters, and nothing is left running (a name clash between the calculation and the process functions gave a warning; the calculation's became `on_interrupt`). 5.11: `CSP.Solver.solve/2` (entrance check, then the tree) and `Sudoku.solve/2` (an unreadable line becomes `{:model_error, [{:unreadable, reason}]}`, as decided in task 1.6); the malformed grid gives "model error" with no cell started, two 5s in row 4 gives "no solution" after 0 attempts, A, B, C each {1, 2} gives "no solution" through the same parts. 47 + 57 tests, 0 failures, stable over repeated runs. Meta: the solver is now usable end to end through one call, with every outcome of the technical brief (§10) told apart.

### 2026-12-13 23:32 · User · implementation
Go for group 6. Chose a branch label made of number, parent and value tried (`%{branch: 2, parent: 0, tried: {cell, 7}}`), and the name `CSP.History`.

### 2026-12-13 23:32 · Claude · implementation
Group 6 done (40/44). 6.1: the tree labels every branch and passes the label to its receiver; the `branch_started` observer message now carries it (every test matching that message was updated, so that no "refute" could pass by mistake). On a small generic problem with exactly one dead end (A {1, 2}, B {1, 3}, C {1, 3}, pairwise "no value twice", built by Claude since no real grid guarantees one dead end), "A is 1" and "A is 2" are both children of the start. 6.2: `CSP.History`, a GenServer recording grids by label and wave and reading a branch back in wave order. 6.3: receivers publish each rebuilt grid to the history without waiting (copy waves excluded); on Norvig's grid2, the answer is the same with the history, without it, and with the history stopped halfway. 6.4: on the same solve, every pair of successive grids of every branch shows candidates only shrinking and solved cells keeping their value. Claude fixed one of its own test comments that described the wrong moment. 49 + 61 tests, 0 failures, stable over three runs. Meta: the history only observes, and it immediately serves as the tool for an invariant of the technical brief (§10).

### 2026-12-13 23:37 · User · implementation
Go for group 7. Chose to keep the independent checker as a test tool, and a script plus a test for comparing the two choice rules.

### 2026-12-13 23:37 · Claude · implementation
Tasks 7.1 to 7.3 done (43/44). 7.1: `Sudoku.Checker` in the test support, reading two 81-character lines with its own row / column / block scan and no solver code; it accepts grid1's published solution and all 81 published solutions of the set, and rejects a swap of two values and a solution that loses its starting values. 7.2: all 84 grids give their expected answer; every solution passes the checker and equals the published solution when there is one; about 3 seconds in parallel. 7.3: a test shows both choice rules give the same kind of answer on every grid; `scripts/compare_rules.exs` prints the counters side by side (column widths fixed after a first misaligned print). Result [Established on this corpus only]: each rule needs fewer attempts on 17 grids, same on 49; totals 337 (user's rule) vs 195 (classic), mostly from Norvig's hard grid (147 vs 25); without it, 190 vs 170. [Hypothesis] Which rule is better in general is not shown by 84 grids. 7.4: `docs/project-one-pager.md` updated (what runs today, D16, the comparison, a glossary "your word / code name", the progress table); not ticked, since its check is the user reading it. 116 tests, 0 failures. Meta: the first measurement of the project contradicts the user's intuitive rule on this corpus; it is reported with its limits rather than as a verdict.

### 2026-12-13 23:40 · User · implementation
Said "continue" after the one-pager update; Claude took it as the user's agreement on task 7.4 and said so, offering to untick it.

### 2026-12-13 23:40 · Claude · implementation
Ticked 7.4: all 44 tasks done, `openspec validate --strict` passes. Checked the 26 requirements of the two specs against the tests: all covered, except that "waves solve an easy grid on their own -> solution after zero attempts" was only checked in the tree's calculation; added an end-to-end test on Norvig's grid1 (0 attempts). 117 tests, 0 failures. Next: the user's review, then archiving (a separate step, after /clear), then the separate correction of the brief and `CLAUDE.md` on "cells are processes". Meta: a traceability pass from requirements to tests, before archiving, found one gap the task-by-task checks had missed.

### 2026-12-13 23:42 · User · process
Said "continue" after the review summary: go for archiving. Chose to sync the change's specs into the project's main specs before archiving.

### 2026-12-13 23:42 · Claude · process
Archived the change to `openspec/changes/archive/2026-12-13-first-event-architecture/`, after creating the main specs `openspec/specs/wave-propagation/spec.md` and `openspec/specs/attempt-search/spec.md` from the change's ADDED requirements (13 each, text unchanged; `openspec validate --specs` passes). Updated the stale paths in `CLAUDE.md`, `README.md` and the one-pager (progress table: build and archive done). Left `docs/prompt-6.md` and the journal as they are, since they record the past. In plain words: the first engine is built, tested and filed; what it must do is now written in the project's two reference specs. Meta: end of the first OpenSpec cycle (explore, propose, apply, archive), done over two days with the user's decisions at each step.

### 2026-12-13 23:43 · User · process
Asked whether Claude wanted to write a hand-over prompt before /clear.

### 2026-12-13 23:43 · Claude · process
Wrote `docs/prompt-7.md` for the next session: correct the documents that still say cells should not be processes (the technical brief and `CLAUDE.md`), listing the passages to read, asking first for a list of real contradictions, asking the user how to treat the brief (a source document they wrote: edit, dated note, or leave it), and carrying over the retrospective's lessons. Marked that step "Next" in the one-pager. Meta: the user, not Claude, remembered the hand-over habit at the end of a long session; Claude had suggested /clear without preparing the next prompt.

### 2026-12-13 23:44 · User · process
Asked Claude to read `docs/prompt-7.md` and start the step it describes: correct the documents that still say cells should not be processes.

### 2026-12-13 23:44 · Claude · documentation
Listed, without editing, the passages of the technical brief and `CLAUDE.md` that contradict D1 ("cells are processes"), separated from those that stay true. Real contradictions: brief line ~503 ("do not make variables BEAM processes by default"), the end of architecture D (~366, "must not be presented as the initial recommendation"), the open question ~704 (now answered), and in `CLAUDE.md` the "not yet decided" section. Still true: ~369, ~621, ~793, ~815, ~838, ~903. Asked the user how to treat the brief (edit, dated note, or leave it) and flagged a second possible mismatch outside D1 (the "worklist of propagators" sentence). Meta: a correction step that starts with an inventory and a question, because the document to fix belongs to the user.

### 2026-12-13 23:45 · User · documentation
Chose option A for the technical brief: edit the three contradicting passages in place.

### 2026-12-13 23:45 · Claude · documentation
Drafted the three in-place replacements (brief ~366, ~503, ~704) and showed them to the user before writing, with one question: write them in English (project rule) or in French (the brief's language). Meta: a small edit to a user-authored source still goes through "show, then write".

### 2026-12-13 23:46 · User · documentation
Chose English for the three in-place edits of the technical brief.

### 2026-12-13 23:46 · Claude · documentation
Edited the technical brief in place, in English, at the three passages that contradicted D1: the end of architecture D (now "the path chosen for the first engine, for the cells only"), the former "do not make variables BEAM processes by default" (now "cells are BEAM processes", in two layers, rules are not processes), and open question 11 (now decided, with D11; branch concurrency still open). The six passages that stay true were left untouched. Next: the proposed new text for `CLAUDE.md`. Meta: the user's source document now records the decision that reversed its own default.

### 2026-12-13 23:48 · User · documentation
Asked for the draft of the new `CLAUDE.md` section and to continue; approved the draft as shown.

### 2026-12-13 23:48 · Claude · documentation
Replaced the "Intended architecture (not yet decided)" section of `CLAUDE.md` with "Architecture (decided and built)": the two umbrella apps, cells as processes in two layers (D1, D2), propagation by waves of orders with the real module names (no queue of propagators), the two levels (waves vs tree of attempts, D11), the two kinds of rules (D16), the parts around the engine, what is not built yet, and an instruction to use the user's words with the one-pager's glossary. The "Validation expectations" section was left as it is (a future plan, not a contradiction). Marked the correction step done in the one-pager's progress table. In plain words: the guidance files now say what was decided, so the next session will not undo D1. Meta: closing the loop between a decision taken in a change and the documents that brief future sessions.

### 2026-12-13 23:50 · User · tooling
Asked whether tests use the graded grid files (yes: `corpus_test.exs`, 84 grids, re-run: 0 failures), then asked for a JSON output at the end of a solve, launched by hand, that can be pasted into the user's Sudoku viewer.

### 2026-12-13 23:50 · Claude · tooling
Read the viewer's README (`/home/g/wks/sudoku-viewer`, format v1.2: `puzzle` plus a flat list of `steps` assign / unassign / eliminateCandidate / restoreCandidate) instead of answering from memory. Proposed a mapping from the solver's history (branches, waves, grids) to the viewer's flat steps, and asked the user four questions before any code: candidates or not, how a dropped branch is shown, the command's form, and whether to go through OpenSpec. Meta: connecting two of the user's projects; the format mismatch (waves and branches vs one flat line of steps) is a domain question, not a coding detail.

### 2026-12-13 23:56 · User · tooling
Agreed on candidates (Q1), the `mix sudoku.trace` command (Q3) and no OpenSpec (Q4). Thought the viewer could not show dropped branches, so chose the winning path for the viewer, and asked for a second dump with the whole history (failed branches, unassign, restore), to enjoy the short one first and later extend the viewer to show every attempt.

### 2026-12-13 23:56 · Claude · tooling
Checked the viewer instead of agreeing: its own example `norvig-difficile.json` already replays failed attempts as a flat line (85 unassign, 47 restoreCandidate), so the "whole history" file can be viewer-valid today. Also found the viewer's schema forbids extra fields (`additionalProperties: false`), so branch and wave labels cannot be added to these files without changing the viewer. Proposed two viewer-valid files (`<name>.json` winning path, `<name>-all.json` everything) and leaving branch labels for the later viewer change. Meta: a user's belief about their own tool was checked against the tool's files before building on it.

### 2026-12-14 00:00 · User · tooling
Asked for a prompt to hand to a new Claude session in the viewer's repository, so that the viewer can show every attempt of the solver, including the schema issue (additionalProperties: false).

### 2026-12-14 00:00 · Claude · tooling
Wrote `docs/prompt-viewer-branches.md`: the context (two v1.2 files from the solver, short and complete), the solver's words (wave, branch, tree of attempts, dropped), six items to discuss one at a time (a 1.3 format with two shapes to compare, showing the current attempt, jumping between attempts, a "hide failed attempts" switch, "next wave", updating the Norvig tool), and the viewer's own rule of no solving logic. Corrected an earlier claim after reading the viewer's CLAUDE.md: the schema rejects unknown fields, but the viewer itself ignores them. Meta: a hand-over between two of the user's projects, written as a prompt rather than done across repositories.

### 2026-12-14 00:04 · User · tooling
Asked to build the command now, named `mix sudoku.solve` instead of `mix sudoku.trace`.

### 2026-12-14 00:04 · Claude · tooling
Built `mix sudoku.solve "<grid>" [name]`: solves with the history plugged in and writes `<name>.json` (winning path, only on a solution) and `<name>-all.json` (every branch in the order the tree ran them, each preceded by the steps back to its parent's calm grid), both viewer v1.2. `Sudoku.Trace` turns successive grids into per-cell steps, row by row; the solver is unchanged. On Norvig's hard grid: 147 attempts, 255 steps against 4615. Checked both files with the viewer's own JSON Schema and loader (a throwaway vitest run from the scratchpad, nothing written in the viewer repo): accepted. Five new tests with an independent replayer (both traces reach a checked solution, the winning one never goes back, grid1 gives two equal traces, no solution gives only the complete trace, model error gives none, the JSON reads back). One mistake on the way: `List.flatten` also flattened the steps themselves, fixed. 122 tests, 0 failures. Added the command to `CLAUDE.md` and the one-pager. Meta: a bridge between the solver and the user's other project, checked against the other project's own validator rather than against Claude's reading of its README.

### 2026-12-14 00:06 · User · tooling
Asked whether `CLAUDE.md` holds example commands, one per level (easy, hard, ...).

### 2026-12-14 00:06 · Claude · tooling
Answered no: `CLAUDE.md` only shows the command's form. Proposed four ready-to-run lines, the first grid of each Sudoku Exchange file, and asked where to put them. Meta: the user asks for the examples they need to try the tool by hand.

### 2026-12-14 00:07 · User · tooling
Chose to put the four example commands in both the one-pager and `CLAUDE.md`.

### 2026-12-14 00:07 · Claude · tooling
Added the four commands (first grid of each Sudoku Exchange level) under `mix sudoku.solve` in `CLAUDE.md`, and in the one-pager with what each gives, measured by running them: easy 0 attempts, 132 steps in both files; medium 1 attempt, none failed, 138 and 138; hard 4 attempts, 2 failed, 155 and 318; diabolical 4 attempts, 2 failed, 150 and 378. A shell loop first stopped after one grid (mix read the loop's input); rerun with no input. Meta: the numbers in the docs come from runs, not from estimates.

### 2026-12-14 00:11 · User · tooling
Asked for the execution time, in seconds.milliseconds.

### 2026-12-14 00:11 · Claude · tooling
`mix sudoku.solve` now prints "time: 0.135 s (the solve only)": the time from the call to the final answer, measured by `Sudoku.Trace.timed_solve/2` (building the traces is not counted; `solve/2` is unchanged). Measured the four examples three times each and added the ranges to the one-pager (easy 0.057-0.094 s, medium 0.071-0.090, hard 0.132-0.232, diabolical 0.118-0.174; Norvig's hard grid about 2.3 s); noted in `CLAUDE.md`. 122 tests, 0 failures. Meta: the times are given as ranges over three runs, since one run says little.

### 2026-12-14 00:14 · User · tooling
Did not understand how the `-all` file notes branches and backtracks; pictured it like chess variations ("at move 13 we tried this, then that, it did not work").

### 2026-12-14 00:14 · Claude · tooling
Explained with the hard example's real trace (318 steps): the `-all` file holds every branch and every step back, but as one flat line with no marks, like a chess game where each variation is played on the board and then taken back move by move, without the parentheses. Showed its outline from the history: start to calm (steps 1-83), try L1C3 = 6 (84-135, fails), back (136-174), try L1C3 = 9 (175-198, calm), try L4C6 = 3 (199-236, fails), back (237-270), try L4C6 = 4 (271-318, solved). Pointed out that the parentheses are exactly item 1 of the viewer prompt (format 1.3), and offered to have the command print this outline meanwhile. Meta: the user's chess analogy is the right domain model for the tree of attempts; the flat v1.2 format is what is missing, not the solver.

### 2026-12-14 00:16 · User · tooling
Found the "undo" steps of the `-all` file (e.g. 136-174) useless from a functional point of view, and asked why a cleaner shape was not considered: the main line of steps, with a step that is a branch holding its own failed steps, like chess variations.

### 2026-12-14 00:16 · Claude · tooling
Answered honestly: it was not considered, not rejected. Claude took the viewer's current flat format (v1.2) as a fixed frame, and within it undoing is the only way back; the viewer prompt even offered two shapes (labels on steps, start/end markers) but not nesting. Sketched the user's idea on the hard example (main line: start, L1C3 = 9, L4C6 = 4; two failed variations hung where they were tried: L1C3 = 6 and L4C6 = 3), compared it with "markers without undo", noted that both need a viewer change (its replay rebuilds a position from the start plus the steps before it), and asked whether to make nesting the main proposal of the viewer prompt. [General knowledge] Chess notation (PGN) writes variations exactly this way, nested in parentheses. Meta: the existing tool's format silently framed the design; the user's domain analogy broke the frame.

### 2026-12-14 00:18 · User · tooling
Chose nested variations (as in chess) as the direction for showing failed attempts.

### 2026-12-14 00:18 · Claude · tooling
Rewrote `docs/prompt-viewer-branches.md`: the context now says the undo steps are noise and what is wanted is chess-like variations; it carries the hard example's real outline; item 1 is a format 1.3 with nested "branch" steps (try, outcome, own steps, possibly nested), with flat start/end markers as the alternative to compare; a new item 2 raises the viewer's position model (today one number, used by the slider and ?step=n; with variations, a path). The solver side is unchanged until the viewer settles 1.3. Meta: the hand-over now carries the user's own model (variations) instead of Claude's first frame (a flat list).

### 2026-12-14 00:21 · User · tooling
Asked for a prompt file for the viewer session explaining the change of direction, asked whether the format is the viewer's to give, and asked Claude to propose one.

### 2026-12-14 00:21 · Claude · tooling
Answered: the format belongs to the viewer (its schema is the contract, per its own CLAUDE.md), so the solver side proposes and the viewer reviews [Deduction]. Wrote `docs/prompt-viewer-format-1.3.md`: what changed (the command, the undo steps judged useless, the hard example), the decision (variations as in chess, one file), and a proposed format 1.3: a "branch" step with "try", "outcome" (invalid / exhausted / stopped) and its own nested "steps", starting from the position before it with the try applied and changing nothing on its line; optional "attempt": true on an assign that was a winning guess; optional "wave"; 1.0-1.2 still accepted. Listed the questions for the viewer (does a branch count as a position, a path in the URL such as ?step=84.12, any solving logic), and the order of work, asking it to review the format before implementing. Meta: Claude proposes a contract for a tool it does not own, and says so.

### 2026-12-14 00:24 · User · tooling
Reported that the viewer work is in progress and pasted the viewer session's review of format 1.3: agrees that a branch is a position of its line; paths in the URL (?step=84, 84.0 = try placed, 84.12, 84.20.3); no solving logic; outcomes and "attempt" shown as given, never checked; "wave" declared now, used later (consecutive steps with the same number form a wave); proposes an optional top-level "result" (solved / noSolution / stopped); old step types stay valid in branches; "try" kept in JSON, "tried" inside its code.

### 2026-12-14 00:24 · Claude · tooling
Reviewed the viewer's answers: all acceptable from the solver side. Confirmed the solver can write "result" (solution -> solved, no solution -> noSolution, limit reached or interrupted -> stopped; a model error writes no file). Raised one point on "wave": in the solver, each branch counts its waves from 1, so on the main line the numbers would restart after each successful attempt; proposed that the solver renumbers waves continuously along each line, so that "wave 8" is unambiguous. Gave the user a short reply to paste back. Meta: the two Claude sessions negotiate a contract through the user, who carries the messages.

### 2026-12-14 00:34 · User · tooling
Pointed Claude to the viewer's new schema (`/home/g/wks/sudoku-viewer/public/schema/trace.schema.json`, format 1.3, still uncommitted in the viewer's repository).

### 2026-12-14 00:34 · Claude · tooling
Read the schema: it holds everything agreed (branch with try / outcome / nested steps, optional attempt, wave, result). Rewrote `Sudoku.Trace` and `mix sudoku.solve` to write ONE 1.3 file: the main line (path to the solution, or the starting branch when there is none), each failed attempt as a `branch` step after the waves of the branch where it was tried, nested for sub-attempts, with no undo steps; `attempt: true` on the main line's successful guesses; waves numbered along each line counting only waves that changed something, restarting at 1 in each branch; outcomes "invalid" (the engine's own interpreter judges the branch's last grid), "exhausted" (has children) or "stopped" (the solve ended inside it). The hard example gives exactly the expected shape (L1C3 = 6 failed, L1C3 = 9, L4C6 = 3 failed, L4C6 = 4); 245 steps instead of 318. Checked five traces (solved, deep with nested variations, no solution, limit reached, easy) with the viewer's working-tree schema and loader: accepted; and checked the check is not empty (a try on a given cell is rejected). Rewrote the trace tests (8) with an independent 1.3 replayer. 125 tests, 0 failures. Updated `CLAUDE.md` and the one-pager; the two viewer prompts were left as written, as records. Meta: the contract negotiated between two Claude sessions through the user is now implemented on the producer side and checked with the consumer's own code.

### 2026-12-14 00:35 · User · process
Asked to commit and push.

### 2026-12-14 00:35 · Claude · process
Did nothing: the solver project is not a git repository (no history, no remote). Asked the user whether to create one and where to push, and whether the example traces at the root (`easy.json`, `hard-all.json`, ... from the old v1.2 command) belong in it. Left the viewer's repository alone, since its uncommitted 1.3 work belongs to the other session. Meta: a routine request hit a fact nobody had checked; the project had never been under version control.

### 2026-12-14 00:36 · User · process
Agreed to create the repository and a first commit, without the JSON traces at the root.

### 2026-12-14 00:36 · Claude · process
Added `/*.json` to `.gitignore` (the root traces stay on disk, untracked), ran `git init`, checked the files for secrets (none), and made the first commit (`fd328b1`, 136 files, branch `master`). Not pushed: there is no remote yet; asked the user where to push. Meta: the project enters version control after the first engine, so its history before that lives only in this journal.

### 2026-12-14 00:38 · User · process
Chose a public GitHub repository, and asked for several licence options so that the work cannot simply be taken.

### 2026-12-14 00:38 · Claude · process
Created https://github.com/GabrielKast/sudoku-solver-csp (public) with `gh` and pushed both commits. Proposed licence options [General knowledge, not legal advice]: no licence (all rights reserved), AGPL-3.0, GPL-3.0, MPL-2.0, MIT/Apache-2.0, CC BY-NC-SA 4.0 for the documents, PolyForm Noncommercial; recommended AGPL-3.0 for the code with CC BY-NC-SA 4.0 for the documents and journal. Nothing chosen or committed yet. Meta: publishing raises an ownership question the project had not met before.

### 2026-12-14 00:41 · User · process
Chose AGPL-3.0 for the code and CC BY-NC-SA 4.0 for the documents (options B and F).

### 2026-12-14 00:41 · Claude · process
Added `LICENSE` (AGPL-3.0, verbatim text from GitHub's licence API), `LICENSE-docs` (CC BY-NC-SA 4.0, verbatim legal code from creativecommons.org), and a "License" section in the README: copyright Gabriel Kastenbaum 2026, which licence covers which files, and what is not covered (test grids keep their sources' terms; OpenSpec skills are MIT). Committed and pushed. Meta: the project's ownership is now written down, separating the code from the talk material.

### 2026-12-14 00:43 · User · tooling
Asked that lists in the JSON trace be written on one line ([1, 2, 3]) instead of one item per line.

### 2026-12-14 00:43 · Claude · tooling
Checked the files before changing code: `diabolical.json` (written by the 1.3 command) already has every list on one line (`"candidates": [1,4,5,6,7]`, one puzzle row per line), as do the old v1.2 files; only the spacing differs from the viewer's own examples (`[1, 4, 5]`). Asked the user which file or tool showed lists over several lines (an editor reformatting, perhaps), and offered to add the space after commas. Meta: a reported symptom checked against the files before touching the code.

### 2026-12-14 00:44 · User · tooling
Found that VS Code shows the lists on one line; the line breaks came from opening the file with `less`.

### 2026-12-14 00:44 · Claude · tooling
Explained that `less` wraps lines longer than the terminal, so a long step looks split; `less -S` cuts long lines instead (scroll sideways with the arrows). No code change. Meta: the "bug" was in the viewing tool, not in the file.

### 2026-12-14 00:45 · User · process
Asked to commit and push the journal.

### 2026-12-14 00:45 · Claude · process
Committed the journal entries since the licences (the JSON formatting question and the `less` explanation) and pushed to GitHub. Meta: routine publication of the raw material.

### 2026-12-14 13:10 · User · process
Asked Claude to read the latest files to find out where development stands.

### 2026-12-14 13:10 · Claude · process
Read the last commits, the end of the journal and the one-pager, and summed up the state: the first engine is built and archived, trace format 1.3 is written and accepted by the viewer, the repository is public on GitHub with its licences, and no OpenSpec change is open. Noticed that the one-pager still says 122 tests where the journal says 125. Meta: picking up the work at the start of a session, from the files and not from memory.

### 2026-12-14 13:13 · User · architecture
Bothered that, at the start of a replay, the viewer walks through every empty cell one by one to set its candidates; asked whether, in a CSP spirit, this step could be avoided or made automatic, beyond simply writing the candidates into the JSON.

### 2026-12-14 13:13 · Claude · architecture
Checked a 1.3 trace (`diabolical.json`): wave 1 is 53 "eliminateCandidate" steps, one per empty cell, because the trace starts every empty cell at 1 to 9 and the engine's first wave applies the givens. Explained that this first wave is real CSP work (the givens' consequences), already done at once in the engine; the one-by-one effect comes from the trace laying a wave out cell by cell. Proposed three options: (A) the viewer plays a whole wave as one step, using the "wave" field already in 1.3; (B) a starting candidates field in the file, i.e. "wave 0" computed before the replay; (C) the viewer computes the candidates itself, ruled out because it was agreed the viewer holds no solving logic. Recommended A, for the viewer to decide since it owns the format. Nothing changed. Meta: a display annoyance turned into a question about what a wave means on screen.

### 2026-12-14 13:16 · User · architecture
Corrected Claude: what bothers them is not the 53 steps on screen but adding something specific to a generic engine.

### 2026-12-14 13:16 · Claude · architecture
Checked the code: the engine has no special step for the starting candidates. `CSP.Model.starting_states/1` gives a cell with a starting value the state "solved", and every other cell its starting candidates (1 to 9 for Sudoku, set by `Sudoku.model/1`); the first wave is the interpreter applying the rules to that grid, like any later wave. So the "update all candidates" step is ordinary propagation, already generic and automatic; nothing Sudoku-specific is in `apps/csp`. Of the earlier options, B (starting candidates in the file) would only touch `Sudoku.Trace`, and could take the engine's first-wave grid instead of computing anything. Meta: Claude had answered the wrong worry; the user's correction moved the question from display back to where the boundary between generic and specific lies.

### 2026-12-14 13:21 · User · tooling
Said Claude's answer did not settle it, and pasted the viewer session's proposal: a pure module (`src/replay/moves.ts`) that turns a line of steps into list rows: a move (assign or unassign) with the eliminations before it folded under it, a group of eliminations alone when no placement follows, and a variation (branch) whose rows are computed only when unfolded.

### 2026-12-14 13:21 · Claude · tooling
Reviewed the proposal against `diabolical.json`, wave by wave: it touches neither the engine nor the trace, which answers the concern about keeping the generic engine clean. Raised one point: folding eliminations under the NEXT placement suggests a cause that does not exist. Wave 1 is 53 eliminations, wave 2 three placements, so all 53 would sit under the first placement of wave 2; in wave 10 (A e e e A e e e A) eliminations sit under a placement of the same wave, while everything in a wave happens at once and comes from the previous wave. Proposed grouping by the "wave" field the trace already carries (one row per wave: its placements, then "n eliminations", unfoldable). For the viewer to decide. Meta: a display idea checked against real trace data before agreeing to it.

### 2026-12-14 13:26 · User · tooling
Pasted the viewer session's answer: it adopts one row per wave (click = grid at the end of the wave, ▸ unfolds its steps, variations unchanged), and asks three things: a neutral fallback for traces without "wave" (each placement on its own row, consecutive eliminations grouped apart), whether a successful attempt (attempt: true) shares its wave with other steps, and the path of a 1.3 trace to try in the browser.

### 2026-12-14 13:26 · Claude · tooling
Answered from the solver side. (1) The fallback is fine: it suggests no cause. (2) A successful attempt is always alone in its wave, by construction: the branch's first grid is its parent's calm grid with only the try placed, so that wave holds just the assign; checked on `diabolical.json` (waves 4 and 6) and on a fresh hard trace (waves 7 and 16). Attempts are marked only on the main line; inside a variation the try is the branch's "try" field. (3) Wrote `hard-1.3.json` at the root (untracked, like the other traces) with the hard example, next to `diabolical.json`; both have waves and two failed variations. Meta: the producer answers the consumer's questions with checks on real files, not from memory of the code.

### 2026-12-14 13:44 · User · tooling
Pasted the viewer session's closing note on format 1.3: nothing to change on the solver side; the contract is the published schema (gabrielkast.github.io/sudoku-replay-viewer/schema/trace.schema.json); "wave" expected on every non-branch step, branches included; the successful attempt gets its own ★ row; "result" shown at the end of the main line; outcome and result never checked; both solver files checked valid and displayed; how to validate a file with jsonschema; how to show a trace online (?trace=<url>&step=84.20, served with CORS, e.g. raw.githubusercontent.com or a Gist).

### 2026-12-14 13:44 · Claude · tooling
Checked the note against the solver's output: `diabolical.json` and `hard-1.3.json` carry the published schema address, version 1.3 and a result, and every non-branch step has a "wave", nested branches included. Validated both against the published schema (fetched, run with jsonschema in a throwaway environment): valid. No code change. Meta: the contract negotiated between the two sessions is closed, and checked on the consumer's published schema rather than taken on its word.

### 2026-12-14 13:47 · User · documentation
Agreed to update `CLAUDE.md` and the one-pager.

### 2026-12-14 13:47 · Claude · documentation
`CLAUDE.md`: the `mix sudoku.solve` entry now gives the published schema address, the viewer-only check (a branch's try cell must be empty), and how to show a trace online (`?trace=<file URL>&step=84.20`, served with CORS). One-pager: the trace paragraph now points to the published format instead of "the viewer's work in progress", says each step has its wave so the viewer shows one row per wave, explains how to show a file online, and the test count is fixed (125: 49 engine, 76 Sudoku, checked with `mix test`). Meta: documentation catching up with a contract closed between two sessions.

### 2026-12-14 13:53 · User · process
Asked to commit and push.

### 2026-12-14 13:53 · Claude · process
Committed `CLAUDE.md`, the one-pager and the journal (status check, the generic-engine question, the per-wave display agreed with the viewer, the closing check of format 1.3) and pushed to GitHub. Meta: routine publication.

### 2026-12-14 13:54 · User · tooling
Asked to see again the commands that write the example traces (easy, medium, hard, diabolical), to regenerate them.

### 2026-12-14 13:54 · Claude · tooling
Gave the four `mix sudoku.solve` commands from `CLAUDE.md` (first grid of each Sudoku Exchange level file), noting that the level is called "medium" in the files. Nothing run. Meta: a reminder, no change.

### 2026-12-14 13:56 · User · tooling
Asked to delete `hard-1.3.json` (no longer useful) and every old 1.2 trace.

### 2026-12-14 13:56 · Claude · tooling
Checked the version of each JSON file at the root, then deleted `hard-1.3.json` and the four 1.2 traces (`easy.json`, `easy-all.json`, `hard.json`, `hard-all.json`); none was tracked by git. Only `diabolical.json` (1.3) is left. Meta: clean-up before regenerating the examples.

### 2026-12-14 14:08 · User · architecture
Looking at the regenerated `hard.json`, asked why wave 2 holds eight placements and no elimination, while each move should be "one cell filled plus n eliminations"; and said there should also be eliminations on their own, of two kinds: fixing a candidate that becomes the solution, and tuples (one elimination leading to two or three elsewhere). Asked whether Claude agrees.

### 2026-12-14 14:08 · Claude · architecture
Checked on the file and the interpreter. Wave 1: 54 eliminations, no cell left with one candidate. Wave 2: the eight placements all come from "only place" (e.g. L1C1 = 3, candidates {1, 3, 6, 9}, the only 3 of its block); there is no elimination because wave 1 placed no new value. A placement's eliminations come one wave later (wave 3), since the interpreter reads a wave's results to produce the next orders; a cell left with one candidate is solved at once and shows as a placement. Partly agreed: every placement does lead to eliminations, but not in the same wave, and the trace holds grids, not causes. On tuples: the engine has no such deduction (only elimination by a placed value and "only place"), so they cannot appear. Nothing changed. Meta: the user's mental model of a "move" (placement + its consequences) meets the engine's model (a wave of simultaneous answers to the previous wave).

### 2026-12-14 14:16 · User · architecture
Agreed that a wave should become "a move and its consequences": one event (a cell becomes a singleton, or loses a candidate, e.g. L3C2 goes from 4 to 3 candidates) that sends a list of orders, run 1 to n ("remove the 5 from every cell linked to L3C4"). Said it is a big engine change, worth doing later with OpenSpec, and asked first: does this match the literature, and does Claude think it works?

### 2026-12-14 14:16 · Claude · architecture
Analysed the idea with `docs/csp-literature-review.md`. Literature: today's waves are Mackworth's AC-2 (two lists, "spreading wave"); one event at a time with its consequences is AC-3's queue and Tack's "agenda of changed variables" (variable-centred propagation); Apt's chaotic iteration allows any order of application [sourced in the review]; recording the cause of each removal is what SAT/CP solvers call reasons or explanations, and what human-style Sudoku solvers show as a step [General knowledge, not consulted]. Does it work: yes in principle (only removals, so it ends, and the order changes the path, not the solutions) [Deduction]. Points to settle: what a mere loss of a candidate triggers (with today's rules only "only place", often nothing); depth-first or queue order for new events; a cell told twice to remove the same value; how much of D3-D7 changes. Proposed two levels: (1) keep waves but tag each order with its cause, so the trace can show moves; (2) really run one move at a time, a queue instead of waves, which reopens D3-D7. Nothing decided, nothing changed. Meta: a display wish turns into a question about the engine's propagation order, checked against the sources gathered for the first design.

### 2026-12-14 14:20 · User · architecture
Shared an intuition: (1) only the piece that turns the grid into orders (the interpreter) would need to change, since it is "how one goes from one state to the next" in the CSP; (2) sending an order already means sending a wave, several orders at once, so an order could be "a removal and its consequences". Asked whether Claude agrees on both points.

### 2026-12-14 14:20 · Claude · architecture
Checked `CSP.Order`, `CSP.Store` and `CSP.Receiver`. Point 2: agreed, and already true: an order today is "remove {7} in row 3, column 4 and block 2, except L3C4", i.e. one cause and its direct eliminations; a wave carries all the orders produced from the previous wave. Point 1: almost: the interpreter would choose one order (one cause) per wave, but it keeps nothing between waves and only sees the cells changed in the last wave, so the causes not yet sent need a waiting list, which fits in the receiver, and "calm" becomes "no order and nothing waiting". Addresser, cells and announcements stay as they are; then each wave is one move, and the viewer's one-row-per-wave display shows moves with no trace change. Waiting orders stay correct because candidates only shrink [Deduction]. Cost: many more waves, probably slower [Hypothesis]. Nothing changed. Meta: the user locates the change in the engine's own vocabulary; checking the code shows their "order" already is a move.

### 2026-12-14 14:25 · User · architecture
Made four requests about the coming change: (1) keep a second version of the solver, to show that the implementation can change while everything else keeps working, since the rules are untouched; (2) could the waiting list (the queue that empties little by little) serve both kinds of solver; (3) is it right to speak of two kinds of solver, to be answered first; (4) switch from one to the other with a small parameter when generating, as a demo effect.

### 2026-12-14 14:25 · Claude · architecture
Answered question 3 only, as asked. From the outside (the talk, the demo), "two solvers" works; inside, it is one solver with two ways to schedule propagation: model, rules, addresser, cells, announcements, tree of attempts and front door are the same, only the order in which consequences are sent differs ("everything in one wave", Mackworth's AC-2, versus "one move per wave", AC-3's queue). Noted that the waiting list may join both: wave mode takes everything waiting, move mode takes one [Original proposal - to verify], which already touches question 2, and that the brief's planned sweep engine (AC-1) would be a third way of the same kind. Asked the user which words to use, and left questions 1, 2 and 4 for the next turn. Meta: naming things before building them; the user's "two solvers" becomes "one engine, two propagation orders" if they agree.

### 2026-12-14 14:28 · User · architecture
Chose the words "two implementations of the solver with different propagation modes" and asked for questions 1, 2 and 4. Asked where the queue would live: not inside the solver but just before it, otherwise one might as well write two solvers, one with a queue and one without; same question for the stop ("calm"): defined in the solver or elsewhere?

### 2026-12-14 14:28 · Claude · architecture
Read the wave loop (`CSP.Receiver.close_wave/2`): the receiver runs the interpreter and decides, from its verdict, whether to send the next wave or stop. Answered: the queue fits between the interpreter and the addresser, in that loop; the interpreter stays exactly as it is (it already produces every order from the last wave, which go into the queue), and the propagation mode only says how many orders to take per wave (all = today, one = move by move). Calm moves out of the interpreter to the loop: "no new order and nothing waiting", which in wave mode is exactly today's calm [Deduction]. Q1: the two implementations become two replaceable mode modules, like the choice rule, and the proof that "everything else works" is the same test suite and the 84 grids passing in both modes with the same answers (the differential tests asked for in the brief). Q2: one queue for both. Q4: an option such as `Sudoku.solve(line, propagation: :move)` and a flag on `mix sudoku.solve`; in move mode each wave is one move, so the viewer shows moves with no format change. Open points listed: queue order, cost in waves. Nothing changed. Meta: the user places the queue "just before"; the code shows where "before" is.

### 2026-12-14 14:34 · User · architecture
Doubted the queue after the interpreter: the piece that makes orders should itself produce a wave as a meaningful, ordered series, placements first then plain removals, applied atomically: "put this value in this cell and apply the eliminations linked to it" (the common case), or "do these eliminations" (e.g. the first move: remove the 3 from these columns, the 5 from ...). Asked whether a wave built that way is a big change or only a change of that piece, and allowed Claude to say they had misunderstood.

### 2026-12-14 14:34 · Claude · architecture
Clarified the word: the piece the user calls "the solver" here is the interpreter (`CSP.Interpreter`). Read `CSP.Cell.react/4`: a cell applies all orders of a wave at once and answers once, so a wave is already atomic; "remove" and "keep only" commute, so the order inside a wave gives meaning (for reading, the trace), not a different result [Deduction]. Answered: building a move "placement + its eliminations" in one wave is an interpreter change only, when the interpreter itself found the placement ("only place"); when a cell falls to its last candidate, only the cell knows it, so its eliminations are the next move, of the "do these eliminations" kind. One move per wave also needs somewhere for the other moves to wait; proposed two ways: a queue of whole moves (atomicity kept), or no queue at all: the interpreter re-reads the whole grid each time and picks one move, since pending work is visible in the grid (a solved value still present in a neighbour, a value with one place left); then calm stays in the interpreter. Flagged the cost: reading the whole grid departs from "re-check only what changed". Nothing changed. Meta: the user's doubt about the queue leads to a design where the grid itself is the waiting list.

### 2026-12-14 14:42 · User · architecture
Did not follow Claude's two options (queue of whole moves, grid as waiting list) and proposed their own model: a queue just BEFORE the interpreter. At the start, the grid goes through the rules, which return a list of things to do; e.g. a cell that already has its value gives "place the value", which the interpreter turns into "place it and remove that value from its row, column and block". Asked what Claude thinks.

### 2026-12-14 14:42 · Claude · architecture
Agreed, and said the user's model is better than Claude's: the queue holds causes (announcements: "L1C2 is 8", "L3C2 lost the 5"), not orders, and the interpreter turns ONE cause into ONE atomic move. Checked `CSP.Interpreter`: it already works from the set of cells that changed (eliminations from those cells, "only place" in their groups), so given one cell it computes exactly that cell's move; nearly unchanged [Deduction]. This is AC-3's queue and Tack's "agenda of changed variables" [sourced in the literature review]; Mackworth's "without adding twice what is already waiting" answers the case of a cell queued twice. Givens: a given cell already starts solved, so the start queue holds one "L1C2 is 8" per given, each giving a pure elimination move. Wave mode is the same queue emptied all at once, which is exactly today's behaviour. To be atomic as the user wants, "only place" would also add the removals of the placed value in the same move. Calm becomes "queue empty". Nothing changed. Meta: the user's own model replaces Claude's two options; the existing interpreter turns out to fit it almost as is.

### 2026-12-14 14:45 · User · architecture
Confirmed the model and stated the atomicity rule: whenever the interpreter produces "keep only" with a single value (e.g. "L3C4: keep only 5"), it automatically adds the linked orders, i.e. the eliminations of that value.

### 2026-12-14 14:45 · Claude · architecture
Agreed and restated it as a general engine rule, with nothing Sudoku-specific: "keep only {v}" on a cell comes with "remove {v} in that cell's groups, except it", using the groups of rules that eliminate (both kinds). Noted the two remaining details for the spec: a cell that falls to its last candidate by itself is still found by the cell, so its eliminations stay the next move; and when the placed cell later announces "solved with 5", the same removals come back and change nothing, so that move is empty (the trace already hides waves that change nothing; the spec should say whether such a cause is dropped). Suggested `/clear` then `/openspec-propose`. Nothing changed. Meta: the user fixes the atomicity rule in their own words; the model is ready to be written down.

### 2026-12-14 14:51 · User · architecture
Point 1, refined: a cell that finds a single candidate left after eliminations only reports it; the receiver passes it through the queue to the interpreter, which fixes the result ("L3C5: 3"); so cells must also handle a "fix the result" order, not only "keep only". Point 2: when L3C4 announces "I am 5", it is the interpreter's job to know whether to send an order (keep only 5 and remove the linked 5s). Asked Claude's view.

### 2026-12-14 14:51 · Claude · architecture
Read `CSP.CellState`: today a cell with one candidate left declares itself solved (`new/1`). Agreed with point 1: all deduction moves to the interpreter, cells only obey, in line with D2 (rules outside the cells) [Deduction]; the move becomes "L3C5: fix 3 + remove 3 from its groups", still one move, so no extra wave; in the trace it reads "eliminate down to [3]" then "assign", the user's earlier wording. Supported by Gecode's separate `eq` operation (take a value) [sourced, review §2.13]. Noted it changes the cells (a new order, and `CellState` no longer solving itself), not only the interpreter, and that a cell then has three states: candidates, one candidate left, fixed. Agreed with point 2: the interpreter, which keeps nothing between moves, can decide from the grid: send "remove 5" only if a neighbour still has the 5, otherwise no order, so duplicates vanish without memory [Deduction]. Nothing changed. Meta: the user moves the last deduction out of the cells; the cells become pure executors.

### 2026-12-14 14:52 · User · process
Asked to commit and push the journal.

### 2026-12-14 14:52 · Claude · process
Committed the journal (trace clean-up, the wave-by-wave reading of `hard.json`, and the design of the move-by-move propagation mode: queue of causes before the interpreter, atomic moves, the interpreter fixing results, duplicates settled from the grid) and pushed to GitHub. Meta: routine publication of the raw material, before the OpenSpec proposal.

### 2026-12-14 14:53 · User · process
Asked whether Claude should prepare a prompt before `/clear` and `/openspec-propose`.

### 2026-12-14 14:53 · Claude · process
Wrote `docs/prompt-8.md` in the style of the previous prompts: the step (propose a change for a second implementation of the solver with a "move by move" propagation mode, propose only, then stop), what to read (today's journal entries, the specs, the archived design, the literature review sections, the code), the seven points the user decided (goal, queue of causes before the interpreter, atomicity, the interpreter fixes results, duplicates settled from the grid, givens, a parameter to switch modes), the hypotheses to check, and the open questions to leave to the user. Not committed. Meta: the conversation's state is moved into a file before clearing it, as the OpenSpec workflow asks.

### 2026-12-14 14:54 · User · process
Asked to commit before clearing the session.

### 2026-12-14 14:54 · Claude · process
Committed `docs/prompt-8.md` and the journal, and pushed to GitHub. Meta: the session ends with its state in files, ready for `/clear` and `/openspec-propose`.

### 2026-12-14 14:55 · User · process
Before clearing, asked whether all this implementation discussion should have happened inside OpenSpec, and whether a second OpenSpec phase now starts to define the specs.

### 2026-12-14 14:55 · Claude · process
Answered: partly yes. Read the explore skill: `/openspec-explore` is "a stance, not a workflow", with no required output, never writing code; today's discussion was explore in all but name, and it did respect that (no code written). What was missing: the skill's frame (named as exploration from the start) and capture into OpenSpec files; the state went to the journal and `docs/prompt-8.md` instead, which the proposal will turn into artifacts. Yes for the second point: not a phase 2 of the first change (archived) but a new change with its own cycle propose, apply, archive; its specs will be delta specs that modify `wave-propagation` (calm, cells no longer solving themselves, the "fix" order) and may add a spec for propagation modes; archiving merges them into `openspec/specs/`. Meta: the user notices the discussion slipped out of the method's frame; a point for the talk (exploration starts as a chat before anyone names it).

### 2026-12-14 14:56 · Claude · process
After `/clear`, read `docs/prompt-8.md` at the user's request and summed it up without starting the proposal. Meta: a fresh session reloads its state from a file, and waits for the go before acting.

### 2026-12-14 15:03 · User · specs
Ran `/openspec-propose` with `docs/prompt-8.md`: propose a change adding a second propagation mode, "move by move", next to today's wave mode; propose only, then stop for review.

### 2026-12-14 15:03 · Claude · specs
Created the change `openspec/changes/add-move-propagation-mode/` after reading the journal of 14:08–14:52, both specs, the archived design, the literature review (§2.1, §2.3, §2.5, §2.13) and the code (receiver, interpreter, cell, cell state, order, trace, mix task). Proposal: queue of causes before the interpreter, wave mode (take all) and move mode (take one), atomic moves, cells fixed only by the new order "fix" (three states), duplicates settled from the grid, givens fixed, a `propagation:` option; out of scope: tuples, trace format, parallelism, speed. Design D17–D22, three hypotheses with how each is checked (H1 split into H1a "queue alone, same grids" and H1b "after decisions 3–5, same answers"), six open questions with options and a proposed answer. Found a conflict to settle: with only the givens in the starting queue (decision 6), the generic problem A, B, C (no given) no longer finds C by "only place" in the waves; proposed to put every other cell after the givens (Q6). Specs: new `propagation-modes`; delta of `wave-propagation` (two requirements removed and re-added under new names, because the validator keeps scenario names and the old ones said "solved"). Tasks: 5 groups, the queue first as a pure refactor checked against a recorded reference. `openspec validate --strict` passes. No code. Meta: the user's design, worked out in conversation, becomes a contract; reading the specs against it surfaced a conflict between a user decision and an existing generic scenario.

### 2026-12-14 15:25 · User · specs
Reviewed the proposal: Q1, placements first; everything else OK (Q2–Q6 as proposed, including the starting queue "givens first, then every other cell").

### 2026-12-14 15:25 · Claude · specs
Recorded the answers. Spec `propagation-modes`: the queue keeps placements (cells fixed or left with one candidate) before every other cause, first in first out within each kind, and a waiting cell that becomes a placement moves forward; four scenarios for the queue, one more for move mode ("a placement is taken before a waiting removal"). Design: D17 gains the rule, D20 and D21 marked as the user's, the open questions turned into "settled at review". Tasks 1.2 and 3.1 checks updated. `openspec validate --strict` passes. No code. Meta: the review settles the open choices in one turn; the user's earlier wish ("placements first, then plain removals") becomes the queue's order.

### 2026-12-14 15:28 · User · process
Asked whether a prompt should be prepared for the next step.

### 2026-12-14 15:28 · Claude · process
Wrote `docs/prompt-9.md` in the style of `prompt-6.md`: apply group 1 of `add-move-propagation-mode` only (the queue in wave mode), record today's behaviour first (task 1.1), stop and show the differences if the reference is not matched (H1a), show the interpreter's diff (H2), leave cells and "fix" to group 2, one task at a time, then wait. Not committed. Meta: the session's state moves into a file before `/clear`, as in every previous step; the user had to remind Claude of the project's own habit.

### 2026-12-14 15:28 · User · process
Asked to commit before clearing the session.

### 2026-12-14 15:28 · Claude · process
Committed the change `add-move-propagation-mode` (proposal, specs, design, tasks), `docs/prompt-9.md` and the journal, and pushed to GitHub. Meta: the session ends with its state in files, ready for `/clear` and `/openspec-apply-change`.

### 2026-12-14 15:29 · User · process
After `/clear`, asked Claude to read the latest `docs/prompt*` file (number 9).

### 2026-12-14 15:29 · Claude · process
Read `docs/prompt-9.md` (apply group 1 of `add-move-propagation-mode`, the queue in wave mode only) and summarised it back; no work started, waiting for the user's go. Meta: a fresh session picks up its state from the prompt file before acting.

### 2026-12-14 15:32 · User · implementation
Ran `/openspec-apply-change add-move-propagation-mode` (prompt 9: group 1 only). For task 1.1, chose a readable text reference in `apps/sudoku/test/reference/`, with every branch of the four example grids.

### 2026-12-14 15:32 · Claude · implementation
Task 1.1 done: recorded today's behaviour before any engine change. `corpus.txt` holds one line per test grid (answer, attempts, dropped, total waves, waves of the winning branch, solution: 82 solutions, 1 no solution, 1 model error); `easy/medium/hard/diabolical.txt` hold every grid of every branch, wave by wave, as 9×9 candidates with `*` on the cells that changed (1, 2, 5 and 5 branches). Written by `Sudoku.Reference` (test support, Sudoku side); `reference_test.exs` compares a fresh solve with the files, and rewrites them only with `RECORD_REFERENCE=1`. Three runs give the same picture; whole suite passes (49 + 81 tests, 5 of them new). Meta: before a refactor, freeze the observable behaviour in a form a human can diff; the hidden choices (format, scope) went to the user instead of being decided silently.

### 2026-12-14 15:34 · User · implementation
Named the queue of causes `CSP.Causes` (offered: `CSP.CauseQueue`, `CSP.Causes`, `CSP.Agenda`).

### 2026-12-14 15:34 · Claude · implementation
Task 1.2 done: `CSP.Causes`, the queue of causes as plain data in the generic engine. Two lists, placements (cells fixed or left with one candidate) before the others, first in first out in each; a waiting cell keeps its place, a waiting cell that becomes a placement moves to the end of the placements; take all (wave mode) or take the first (move mode). Six tests, the four scenarios of the spec plus take all / take first; whole suite passes (55 + 81). Not used by the receiver yet. Meta: the new piece is built and tested alone before it is plugged in, as for the cells' calculation layer.

### 2026-12-14 15:36 · Claude · implementation
Task 1.3 done: `CSP.Interpreter.run/4` takes the causes as a new input; it still checks (invalid, solved) the groups of the cells that changed, and deduces (elimination, only place) only from the causes. `run/3` stays, with the changed cells as causes (Claude's choice, reported: existing callers and tests unchanged). Diff: 28 lines added, 16 removed, about half of them the module doc; the code change is one input, a `groups_of` helper, and two lists of groups instead of one (H2: the interpreter almost does not change, holds). Three new tests from the spec; one failed at first because the test guessed the order of the groups (row, column, block), fixed in the test. Whole suite passes, reference included (55 + 84). Meta: H2 is checked by the size and shape of a diff, shown to the user.

### 2026-12-14 15:37 · Claude · implementation
Task 1.4 done: the receiver keeps the queue of causes. After each wave it adds the cells that changed (every cell after the first wave, as before), takes every waiting cause (wave mode), runs the interpreter on them; causes that give no order send no wave and the next ones are taken; calm when the interpreter has no order and the queue is empty. H1a holds: the whole suite passes and the reference of task 1.1 is matched exactly (84 grids: answers, solutions, counters; four example grids: every grid of every branch, wave by wave), on four runs. The reference test was itself checked: one cell changed by hand in `hard.txt` makes it fail (a first try changed nothing, because the line chosen held no `=8`); the file was restored. Group 1 done (4/20). Meta: a refactor proven neutral against a frozen picture of behaviour, and the picture's test proven able to fail.

### 2026-12-14 15:46 · User · process
Asked to commit and push group 1, then to go on without asking, except for real questions.

### 2026-12-14 15:46 · Claude · process
Committed group 1 of `add-move-propagation-mode` (reference, `CSP.Causes`, interpreter with causes, receiver with the queue) and pushed. Meta: the user loosens the pace rule for the rest of this change: tasks are chained, questions only when a choice is truly open.

### 2026-12-14 15:54 · Claude · implementation
Group 2 done (tasks 2.1–2.6), chained without stopping as the user asked. Cells have three states (several candidates, one candidate left, fixed); `CellState.new/1` no longer fixes; new order "fix" (`Order.fix/2`); words `solved`/`solved?` of a cell renamed `fixed`/`fixed?` (the choice rules keep their names, which are the user's). Givens start fixed; "solved" means every cell fixed. Interpreter: one move per cause: a fixed cause removes its value only in the groups where another cell still has it; a cause left with one candidate gives "fix" plus those removals; "only place" adds the removals of the value in the same move. Two choices made and reported: "only place" skips a cell that already holds only that value (otherwise the spec scenario "3.2, nothing around it → fix 7 alone" would also get a "keep only {7}" that changes nothing); the same order found twice in a move is sent once. Tests updated because they described the old behaviour: 3 in `cell_state_test`, 1 in `data_test`, 3 in `cell_process_test` (one candidate left is no longer "solved"), 1 in `interpreter_test` (its column 2 and block 1 still had the 7, so decision 3 now removes it there: aligned with the spec's GIVEN), 1 in `branch_test` (an attempt's "keep only" leaves the cell not fixed, D21). New: 7 move tests (`moves_test.exs`), 1 model test, 4 cell-state tests. H1b holds: the 84 grids give the same answers and solutions as the 1.1 reference; attempts (337) and dropped (232) unchanged; total waves 2593 → 2286, waves of the winning branches 1531 → 1351. Hard grid, starting branch, 7 → 6 waves: before, "only place" fixed L1C1 = 3 at wave 3 and its 3 left row 1 at wave 4; now wave 3 carries "keep only {3}" with "remove 3 in row 1 and column 1", and wave 4 fixes L1C1. The reference was recorded again as the baseline for group 3 (the 1.1 version is in commit 28db5ce). Whole suite passes (59 + 92). Meta: a change of the cells' behaviour shown neutral on answers and measured on paths; the old tests that broke were sorted into "described the old behaviour" and checked against the spec, not adjusted blindly.

### 2026-12-14 15:57 · Claude · implementation
Tasks 3.1–3.4 done: move mode and the switch. `CSP.Propagation` is a behaviour with two modules of a few lines each, `Wave` (take every waiting cause) and `Move` (take the first); the option `propagation: :wave | :move` (default `:wave`) goes from `Sudoku.solve/2` and `CSP.Solver.solve/2` through the tree to every receiver. The receiver adds the changed cells in the cells' order; causes that give no order send no wave. The starting branch counts every cell as a cause, givens first (they are fixed, so placements); an attempt branch counts only what its first wave really changed (the tried cell). New observer message `{:causes_taken, receiver, wave, causes}`. 12 new tests (6 generic, 6 on the hard grid) for the scenarios of the spec: start of the hard grid (27 givens then the 54 other cells), one given at a time (the move of 1.2 removes the 8 exactly from the open cells of row 1, column 2, block 1), placement before a waiting removal (6.3: fix 5), A, B, C with no given in both modes (C fixed with 3 by the waves), an empty move sends no wave (one wave only, causes A, B, C taken one after the other), every branch takes at most one cause per wave in move mode, an attempt's queue starts with the tried cell alone. Wave mode after the change: same counters on the 84 grids and same grids wave by wave; only the change marks of the attempts' first wave differ (the tried cell instead of all 81), recorded again in the reference. Whole suite passes (65 + 98). Meta: the user's "two implementations" are two short files next to each other; the queue order and the starting queue make the difference.

### 2026-12-14 16:01 · Claude · implementation
Task 3.5 done: every test module that solves runs once per mode (ExUnit `parameterize`, Elixir 1.19): labels, receiver process, solver (A, B, C "no solution" in both modes), branch, compare rules, corpus (84 grids with the independent checker), history (candidates only shrink), search limit, search process, search stop, solve, trace. Wave-only on purpose: `reference_test` (exact paths) and `propagation_test` (each test names its mode). New test: the 84 grids solved in both modes give the same answer and the same solution, checked by the independent validator. Attempts and dropped are the same in both modes on every test run, as expected from Apt's theorem (same grid at calm whatever the order, so the same choices) [Deduction, observed]. Whole suite: 72 + 128 test runs pass, about 21 s. One pre-existing test (`cell_attachment_test`, a cell stops with its receiver) failed once under load with the default 100 ms wait; given a 2 s wait like the other process tests, reported. Meta: "the implementation changes, everything else keeps working" becomes literal: the same tests, run against two implementations.

### 2026-12-14 16:01 · Claude · implementation
Task 4.1 done: `calm_test.exs` checks D21's deduction on real solves of the hard and diabolical grids, in both modes: every grid at calm (the last grid of a branch from which an attempt was started) holds only cells with several candidates and fixed cells, never a cell left with one candidate. 4 test runs pass. Meta: a deduction of the design turned into a check on real data.

### 2026-12-14 16:03 · Claude · implementation
Task 4.1's check committed with group 5's work. Task 5.1 done. Read the viewer schema (the published file, identical to the viewer's local `public/schema/trace.schema.json`): `candidateList` is "Candidate digits, without duplicates. May be empty.", `maxItems` 9, no `minItems`, so an `eliminateCandidate` with one candidate is accepted. The trace already showed "one candidate left" as `eliminateCandidate` down to `[v]` and "fix" as `assign` in a later wave (the trace reads the cell state; no change was needed for that). Found and fixed a defect: inside a failed attempt, the tried cell got a second `assign` in wave 1, duplicating the `try` (the engine fixes the tried cell one move after "keep only"); the branch's picture now starts with the try placed. The independent replayer of the trace tests did not catch it because it accepted an `assign` on a cell holding a digit; it now rejects it, and fails on the old code (checked by undoing the fix). New test: every `assign` of the easy grid follows an `eliminateCandidate` down to that value. The four example traces were regenerated (`mix sudoku.solve`, as in `CLAUDE.md`) and validated with jsonschema against the published schema: valid; the validator rejects a duplicated candidate. Meta: the format promise was checked on the consumer's contract, and a hole in our own test oracle was found by looking at real output rather than at test results.

### 2026-12-14 17:32 · Claude · implementation
Task 5.2 done: `mix sudoku.solve "<81 characters>" [name] [--propagation wave|move]`, default `wave`; prints the mode with the answer; an unknown mode is refused with the usage. On the hard grid: wave 33 waves, 213 steps on the main line; move 120 waves, 452 steps; same 4 attempts, 2 dropped. `hard-wave.json` is byte for byte `hard.json` (default is wave mode); `hard-move.json` is valid against the published schema.

### 2026-12-14 17:32 · Claude · implementation
Task 5.3 done: both modes measured on the 84 grids (one solve at a time, each timed three times, median kept; machine of the user, `MIX_ENV=test`). Per level, sums over the grids except the median and max columns:

| Level (file) | Mode | Grids | Total waves | Attempts | Dropped | Time total (ms) | Median (ms) | Max (ms) |
|---|---|---|---|---|---|---|---|---|
| easy | wave | 20 | 194 | 0 | 0 | 546 | 27 | 39 |
| easy | move | 20 | 1730 | 0 | 0 | 1132 | 53 | 91 |
| medium | wave | 20 | 307 | 12 | 4 | 663 | 31 | 65 |
| medium | move | 20 | 1801 | 12 | 4 | 1183 | 55 | 86 |
| hard | wave | 20 | 574 | 84 | 41 | 1230 | 43 | 327 |
| hard | move | 20 | 2217 | 84 | 41 | 1884 | 78 | 360 |
| diabolical | wave | 20 | 607 | 94 | 45 | 1362 | 59 | 184 |
| diabolical | move | 20 | 2181 | 94 | 45 | 1954 | 97 | 211 |
| Norvig | wave | 2 | 603 | 147 | 141 | 1260 | 1236 | 1236 |
| Norvig | move | 2 | 914 | 147 | 141 | 1388 | 1331 | 1331 |
| derived (no solution) | wave | 1 | 1 | 0 | 1 | 10 | 10 | 10 |
| derived (no solution) | move | 1 | 1 | 0 | 1 | 9 | 9 | 9 |

H3 holds: move mode is slower, 1.1 to 2.1 times the time, with 1.5 to 9 times the waves; attempts and dropped are identical in every row. Observation, not explained: the time grows much less than the number of waves (easy: 9 times the waves, 2 times the time) [Hypothesis: a move's wave is cheaper to interpret, one cause instead of many; not measured]. The malformed grid (model error) is left out. Meta: a hypothesis of the design checked by a measure on a reproducible corpus, with its limits written next to it.

### 2026-12-14 17:34 · Claude · implementation
Task 5.4 done: `docs/project-one-pager.md` (the move-by-move mode in plain words: cause, queue of causes, placements first, move, the two modes, three cell states, "fix", calm as an empty queue; glossary rows for "fix", fixed / one candidate left, cause, move, propagation mode; the example table updated with today's steps and one-run times; the demo commands and a summary of the measures; tests counted as runs, 72 + 134; a row in "where we are") and `CLAUDE.md` (project state: the change is built and waits for review; the `--propagation` option of the command; an architecture bullet for D17–D22; the order "fix"). Every command written in both files was run as written and works (a first check stopped early because of two mistakes in Claude's own shell loop, a `grep` that missed "1 test" and a zsh loop that did not split words; rerun command by command). All 20 tasks done; `openspec validate --strict` passes. Meta: the documentation is checked by running it.

### 2026-12-14 17:50 · User · process
Asked to put `hard-wave.json` and `hard-move.json` in a Gist.

### 2026-12-14 17:50 · Claude · process
Created a secret Gist (reachable by its address, not listed) with both traces: https://gist.github.com/GabrielKast/38ecee486cccab9b7a7c6f6d6944f3c0. Checked that the raw files are identical to the local ones and served with CORS for the viewer. Meta: the two modes become shareable side by side for the review.

### 2026-12-14 17:56 · User · process
Asked where things stand.

### 2026-12-14 17:56 · Claude · process
Summarised: change `add-move-propagation-mode` built (20/20 tasks, pushed), traces of both modes in a Gist, waiting for the user's review in the viewer before archiving; journal entries since the last commit not committed yet. Meta: a status point between building and validating.

### 2026-12-14 17:56 · User · process
Asked to commit and push the journal.

### 2026-12-14 17:56 · Claude · process
Committed and pushed the journal entries since `9a1dcc4` (the Gist, the status point, this request). Meta: the session's state is in files and on GitHub, ready for the review and a `/clear`.

### 2026-12-14 17:57 · User · process
Reported having quite a few bugs from the review, and asked how to proceed.

### 2026-12-14 17:57 · Claude · process
Proposed a way to handle them: collect every report first in one file before fixing anything, sort them, then fix one at a time with a test that fails before the fix, inside the change, which is not archived yet. Waiting for the reports. Meta: the review comes back with defects; the step is organising the feedback before acting on it.

### 2026-12-14 18:15 · User · review
Review of the move-mode trace of the hard grid in the viewer (screenshot): 1.1 the rows still say "Vague 1…n"; 1.2 steps 1 to 27 (only eliminations) should be one step at the start; 1.3 wave 31 makes no sense: eliminations before the assign, and they eliminate 6, 9 and 1 while a 5 is assigned, as if found after another change; the same for every wave = move.

### 2026-12-14 18:15 · Claude · review
Recorded the reviews in `docs/review-move-mode.md` with the user's words, an analysis and where each comes from; nothing fixed. Checked by replaying `hard-move.json`: 1.1 comes from the viewer and the format (the trace only has `wave`, and does not name its mode). 1.2 is what the design asked for (the givens' moves one per wave, scenario "One given at a time", H3). 1.3: the user is right that the eliminations are about another value. The move of L6C3 (one candidate left, 5) had no 5 to remove, and also held "only place" in block 4 (L4C3 keep only {1}, remove 1 in column 3). Block 4's 1 had been left with one place since wave 19, when L6C3 lost its 1; L6C3 waited as an ordinary cause, became a placement at wave 25 and was taken at wave 31, carrying its old consequence with it. That follows design D17 (a cause is a cell read with its current state; recording what happened was set aside) and Q1 (placements first). The order of the lines is the trace's (row by row). Options listed for the user to decide. Meta: the user's reading of the output found a gap between the design ("a move is one cause and its consequences") and the user's own model of a move; the tests could not see it, since they test the design.

### 2026-12-14 18:19 · User · process
Asked again for the addresses of the two traces in the Gist and the path of the journal.

### 2026-12-14 18:19 · Claude · process
Gave the Gist page, the two viewer links and the journal's path. Meta: a pointer request during the review.

### 2026-12-14 18:24 · User · process
Asked which is the name of the latest version: move by move, or wave mode.

### 2026-12-14 18:24 · Claude · process
Answered: there is one version of the solver with both modes; move by move is the new one, wave mode is the original and stays the default. Meta: vocabulary check, version versus mode.

### 2026-12-14 18:25 · User · review
Chose to start with review 1.3, "what is a move", focusing on move mode.

### 2026-12-14 18:25 · Claude · domain-understanding
Opened the discussion: today a cause is a cell read with its current state, so one move can carry an old consequence (wave 31: "L6C3 is 5" also carries "L6C3 lost the 1", from wave 19). Put the question in the user's words: is a cause a cell, or something that happened to a cell ("L6C3 is 5", "L6C3 lost the 1")? Noted that the cell already knows what it lost when it answers a wave, so the announcement could say it without keeping the grid [Deduction]. Two sub-questions asked. No file changed. Meta: back to the domain model, from a defect found in the output.

### 2026-12-14 18:29 · User · domain-understanding
Decided: "A cause is what happens to a cell! Either a constraint not followed, or a message back from a cell that has just mutated, changed."

### 2026-12-14 18:29 · Claude · domain-understanding
Recorded the decision in `docs/review-move-mode.md` (1.3): a cause is an event, not a cell; this reverses D17's choice. Asked what "a constraint not followed" means, with candidate readings, and asked again the open sub-question (several values lost in one wave). Meta: the user's definition replaces the design's; one of its two kinds is not yet understood by Claude, so it is asked rather than guessed.

### 2026-12-14 18:38 · User · domain-understanding
Parked "a constraint not followed" ("another subject, keep it in mind"). On L4C3 losing two values in one wave: surprised; "lost the 4 and the 6" is possible if one candidate is left, but does not see how two candidates can go at once; fixing the meaning of "cause" will help. Asked to fix the cause first, and to come back to both points with a stable version and new JSON traces.

### 2026-12-14 18:38 · Claude · domain-understanding
Recorded both parked points in `docs/review-move-mode.md` and in Claude's project memory, with one fact for later: L4C3 lost two values at once through "only place" ("keep only {1}"). Proposed the next step: revise the change's design, specs and tasks for "a cause is an event" before any code. Meta: the user sequences the work: fix the definition, ship, look again.

### 2026-12-14 18:39 · User · process
Asked to write prompt 10, commit and push.

### 2026-12-14 18:39 · Claude · process
Wrote `docs/prompt-10.md`: `/openspec-update-change add-move-propagation-mode` to revise the change's proposal, design, specs and tasks for "a cause is what happens to a cell" (reverses D17), no code; what the revision must cover (announcement contents, kinds of causes and their moves, queue order, wave mode checked against the reference, new tasks including the cause's step first in the trace and regenerating the Gist); parked points left out; then wait for review. Committed with `docs/review-move-mode.md` and the journal, and pushed. Meta: the session's state moves into files before `/clear`.

### 2026-12-14 18:41 · Claude · process
Started prompt 10 (`/openspec-update-change add-move-propagation-mode`): read the review 1.3, the journal entries, the change's proposal, design, specs and tasks, and the code (`CSP.Event`, `CSP.Cell`, `CSP.CellState`, `CSP.Causes`, `CSP.Interpreter`, `CSP.Receiver`, `CSP.Propagation`, the reference files, `Sudoku.Trace.diff/3`). No file of the change written yet. The user interrupted to ask for the working directory (`/home/g/wks/sudoku-solver-csp`). Meta: reading phase before the drafts; a pause asked by the user.

### 2026-12-14 18:45 · Claude · architecture
Drafted the revision of `add-move-propagation-mode` for "a cause is what happens to a cell" in a scratch file, not yet in the change (the skill asks for confirmation before writing): new decision D23 (three kinds of causes: "X is v", "X is fixed with v", "X lost the v", each with its move; placements first with events; "already waiting" and "moves forward" disappear), D17/D18 bullets reversed, spec scenarios rewritten (wave 31 of the hard grid as a scenario), H1c (wave mode must match the reference without re-recording), group 6 of tasks (11 tasks, trace order and Gist included). Four choices left open with a recommendation: Q7 what the announcement carries, Q8 one cause per value lost, Q9 the starting queue, Q10 the trace's first step. Literature found already in the review: "I lost the 7" / "I am solved" were Tack's `dmc` / `asn` events, the first design's own announcement. Meta: a reversed design decision is re-planned as drafts with open options, before any file or code changes.

### 2026-12-14 18:56 · User · domain-understanding
Corrected what "the queue" means: what goes into the interpreter is just a FIFO queue. "Placements first" is about what an interpreter produces (nothing, or a list of actions): in that list of actions, placements come before eliminations. Asked Claude to take it into account and ask the questions again, changed if needed.

### 2026-12-14 18:56 · Claude · domain-understanding
Took the correction: the queue of causes becomes plain first in, first out (this reverses the Q1 (b) reading built into D17 and `CSP.Causes`, two lists); "placements before eliminations" moves to the order of the actions in a move. Asked the questions again: what that order is for (writing order, one wave per move, or placements sent before eliminations), whether "keep only" counts as a placement, the order in which one wave's events enter the queue, and Q7–Q9 adjusted; Q10 (trace order) now follows from the order of the actions. Drafts not updated yet, waiting for the answers. Meta: Claude had placed the user's ordering rule in the wrong part of the pipeline; the user's model puts it on the output of the interpreter, not on its input.

### 2026-12-14 19:07 · User · domain-understanding
Answered the questions: A (a) placements before eliminations is for reading, "fixing a number matters more than removing candidates"; B (a) "keep only" is a placement; C (a) cells' order, and for one cell its losses then what it became; D (a) the cell says what happened; E "whatever, the simplest for now, I see no use case"; F (a) the start written as events.

### 2026-12-14 19:07 · Claude · architecture
Wrote the full revision of the change in a scratch copy of `openspec/` (not yet in the repository, waiting for the user's confirmation): new D23 (a cause is what happens to a cell; three kinds and their moves; FIFO queue; a move lists placements first; the start as events), notes on D17, D18, D21, Q1, Q6; Q7–Q9 and A–C recorded as answered; H1c (wave mode must match the reference without re-recording); both spec deltas rewritten (wave 31 as a scenario, new requirement "a move lists its placements before its eliminations", the history keeps each wave's orders); group 6 of tasks (12 tasks). E taken as one cause per value lost, the simplest by Claude's reading, flagged in the design. `openspec validate --strict` passes on the copy (after shortening two requirements the validator found too long). Meta: the drafts are checked by the tool before the user reads them, so the review is about meaning, not format.

### 2026-12-14 19:08 · Claude · architecture
With the user's go-ahead, copied the revised proposal, design (D23), both spec deltas and tasks (group 6, 12 tasks open) into `openspec/changes/add-move-propagation-mode/`; `openspec validate --strict` passes in the repository. No code changed; nothing committed. Next: `/openspec-apply-change` for group 6, after `/clear`. Meta: the plan is back ahead of the code; the 20 done tasks describe the first version, group 6 the user's corrected model.

### 2026-12-14 19:12 · User · process
Asked to write prompt 11, commit and push.

### 2026-12-14 19:12 · Claude · process
Wrote `docs/prompt-11.md`: `/openspec-apply-change add-move-propagation-mode` for group 6 (tasks 6.1–6.12): what to read (D23, H1c, review 1.3, the journal from 18:15), the user's decisions in their words (a cause is what happens to a cell; FIFO queue; placements first inside a move, for reading), the checks that stop the work (H1c against the reference without re-recording, the interpreter's diff, every move about its cause's value), the Gist update allowed, parked points left out, tasks chained. Committed with the revised change and the journal, and pushed. Meta: the session's state moves into files before `/clear`.
