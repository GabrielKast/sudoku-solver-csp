# Prompt 5 (paste after /clear)

```
Step: write the tasks of the OpenSpec change `first-event-architecture`.
Do not write any code in this step.

Read first:
- openspec/changes/first-event-architecture/proposal.md and design.md
  (my architecture, decisions D1-D15; all open questions are resolved)
- openspec/changes/first-event-architecture/specs/wave-propagation/spec.md
  and specs/attempt-search/spec.md (validated on 2026-12-11)
- openspec/config.yaml (rule for tasks: small, each checkable by a test
  or a visible result)
- the last entries of journal_sudoku_solver.md, for the context of the
  previous session

Run `openspec instructions tasks --change first-event-architecture --json`
for the expected format.

How to work:
- First, propose only the ORDER of the work, as a short list of groups
  (e.g. "interpreter as a calculation, tested without processes" before
  "cells as processes"), each explained in my words with a Sudoku example.
  Give your recommendation and its reasons, tagged. Then STOP and wait
  for my decision.
- Once I decide the order: write tasks.md, one group at a time if it is
  long, and tell me which tasks are your own additions, not taken from
  the specs or the design.
- Each task must point to the spec requirement or design decision it
  serves, and say how it will be checked (which test, or what I will see).
- Keep in mind: the generic core knows nothing about Sudoku; the choice
  rule (D14) stays isolated; a non-Sudoku test is required; differential
  and benchmark work from the technical brief are out of this change
  unless I say otherwise.

Update the journal after every exchange.

When tasks.md is written and validated by `openspec validate --strict`,
do not start implementing: tell me, and wait for my go.
```
