# Prompt 4 (paste after /clear)

```
Step: settle the three remaining open questions of the OpenSpec change
`first-event-architecture`, before its specs are written.

Read first:
- openspec/changes/first-event-architecture/proposal.md and design.md
  (my architecture, decisions D1-D12 and the open questions; revised on
  2026-12-11: the addresser and the interpreter are calculations run in
  each branch, the receiver runs the loop, the tree of attempts stops a
  dropped branch through its receiver, and gives the final answer)
- docs/csp-literature-review.md only if a point needs a source
  (sections are referenced in design.md)
- the last entries of journal_sudoku_solver.md, for the context of the
  previous session

The three points, to handle ONE AT A TIME, in this order:
1. Where does the tree of attempts live, and what is it made of?
   (open question 4; already decided: it decides to try a value (D8),
   creates the copies, stops the branches it drops (D11), every receiver
   is attached to it, and it gives the final answer (D12))
2. Which cell to try when stuck: fewest candidates (my manual rule), or a
   rule based on unsatisfied constraints, as I suggested? (open question 3)
3. Model error: what the solver answers when the problem it is given is
   malformed from the start, and who detects it. (open question 6)

For each point:
- explain it in my words, with a Sudoku example, and no jargon;
- give the options with their costs, and your recommendation, tagged;
- then STOP and wait for my decision. Do not move to the next point on
  your own.

Once I decide a point: propose the exact text for design.md (and
proposal.md if needed), wait for my validation, then apply it.
Update the journal after every exchange.

When the three points are settled, do not write the specs: tell me, and
wait for my go for the next step.
```
