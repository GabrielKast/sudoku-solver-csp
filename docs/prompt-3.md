# Prompt 3 (paste after /clear)

```
Step: settle three open points of the OpenSpec change `first-event-architecture`.

Read first:
- openspec/changes/first-event-architecture/proposal.md and design.md
  (my architecture, revised on 2026-12-11: cells as processes, addresser,
  receiver, interpreter, waves, tree of attempts, going back by copy, history
  beside the solver; decisions D1-D10 and the open questions)
- docs/csp-literature-review.md only if a point needs a source
  (sections are referenced in design.md)
- the last entries of journal_sudoku_solver.md, for the context of today's
  discussion

The three points, to handle ONE AT A TIME, in this order:
1. Is the interpreter shared by all branches, or is there one per branch?
   (open question 5; the interpreter keeps nothing between waves, D6)
2. Who stops the cells of a branch that is dropped? (risk "a dropped branch
   leaves its cells running", linked to open question 4: where the tree of
   attempts lives)
3. The outcomes "limit reached" and "interrupted": the technical brief (§10)
   wants the solver to report them, besides solution / no solution. Where do
   they belong (waves or tree of attempts) and what do they mean?

For each point:
- explain it in my words, with a Sudoku example, and no jargon;
- give the options with their costs, and your recommendation, tagged;
- then STOP and wait for my decision. Do not move to the next point on your own.

Once I decide a point: propose the exact text for design.md (and
proposal.md if needed), wait for my validation, then apply it.
Update the journal after every exchange.
```
