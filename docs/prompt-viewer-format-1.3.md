# Prompt for the viewer: proposed trace format 1.3 (variations)

Paste the block below into the Claude Code session opened in `/home/g/wks/sudoku-viewer`. It updates `docs/prompt-viewer-branches.md` (sent earlier, or not yet) with a change of direction and a concrete format proposal from the solver side.

```
Update from the solver project (/home/g/wks/sudoku-solver-csp). It changes
the direction of what I asked before about showing the solver's attempts.
If you already started on it, stop and read this first; it replaces item 1
(format) of my earlier request, and the rest follows from it.

1. What changed on the solver side
- The solver now has a command, mix sudoku.solve "<grid>" <name>, that
  writes two v1.2 files: <name>.json (winning path only) and <name>-all.json
  (everything, flat). Both pass your schema and your loadTrace.ts.
- In the flat file, after each failed attempt come unassign /
  restoreCandidate steps that undo it cell by cell. I find them useless
  functionally. Real example, a "hard" grid, 318 flat steps:
    1-83     main line: waves to calm
    84-135   try L1C3 = 6 -> invalid            (failed attempt)
    136-174  undo, back to calm                 (noise)
    175-198  L1C3 = 9 -> calm                   (main line goes on)
    199-236  inside it, try L4C6 = 3 -> invalid (failed attempt)
    237-270  undo                               (noise)
    271-318  L4C6 = 4 -> solved                 (main line ends)
  (L1C3 = row 1, column 3, counted from 1; your row 0, col 2.)
- Decision: failed attempts become VARIATIONS, as in chess: the main line
  is the winning path, and each failed attempt hangs where it was tried,
  with its own steps and possibly its own sub-variations. No undo steps.
  One file per solve.

2. Who decides the format
The format belongs to the viewer: your schema is the contract (your
CLAUDE.md). Below is the solver side's PROPOSAL. Check it against your
code and rules, and push back: tell me what you would change and why,
with an example, before implementing anything.

3. Proposed format 1.3

{
  "version": "1.3",
  "puzzle": [[0, 8, 0, 2, 0, 0, 4, 0, 0], ... 9 rows ...],
  "steps": [
    {"type": "eliminateCandidate", "row": 0, "col": 0, "candidates": [1, 3, 6, 9]},
    ...
    {"type": "branch",
     "try": {"row": 0, "col": 2, "value": 6},
     "outcome": "invalid",
     "steps": [ ... the attempt's own steps ... ]},
    {"type": "assign", "row": 0, "col": 2, "value": 9, "attempt": true},
    ...
    {"type": "branch",
     "try": {"row": 3, "col": 5, "value": 3},
     "outcome": "invalid",
     "steps": [ ... ]},
    {"type": "assign", "row": 3, "col": 5, "value": 4, "attempt": true},
    ...
  ]
}

New things, all only in "1.3":
a. Step type "branch": a failed attempt.
   - "try": {row, col, value}: the cell and the value tried. The cell must
     be empty at that point of the line, and not given in the puzzle.
   - "outcome": why it failed:
       "invalid"   - a cell was left with no candidate;
       "exhausted" - it reached calm, and every value tried inside it
                     failed (its own "steps" then end with branch steps);
       "stopped"   - the solve ended inside it (limit or interruption).
   - "steps": what happened inside, starting from the position before the
     branch with "try" applied (the try is NOT repeated as a first assign).
     Same step rules as everywhere, including nested branches.
   - On the line that holds it, a branch changes nothing: the next step
     applies to the position before the branch.
b. Optional field "attempt": true on "assign": this value was a guess that
   worked (the main line's own attempts), not a deduction. Display only.
c. Optional field "wave": n (integer >= 1) on any non-branch step: the wave
   it belongs to, counted from 1 inside each line (main line or branch).
   Display only; it would allow "Next wave". The solver can fill it; you
   may decide to leave it for later.
d. Files 1.0-1.2 stay accepted. unassign / restoreCandidate stay in the
   format (other producers, such as tools/norvig_trace.py, use them), but
   the solver will no longer write them.

For "no solution": the main line ends on calm (or invalid), and the
attempts are top-level branches whose outcomes are all failures.

4. Questions I expect you to answer (with examples)
- Does a branch count as a step of its line (one position where the
  viewer says "here, L1C3 = 6 was tried and failed; enter?")? I propose
  yes: on the main line, Next stops on it, the grid does not change, and
  the user may enter it.
- Position and URL: today a position is one number (?step=n). With
  variations it is a path. Proposal: ?step=84.12 = step 84 of the main line
  is a branch, position 12 inside it; 84.20.3 for a nested one. Keep replay
  deterministic and reversible (position = start + steps on the path).
- Anything in this proposal that would put solving logic in the viewer.
  I think none: entering a variation replays given steps; checking that the
  try's cell is empty is a shape check, like today's rule for candidate
  steps.

5. How to work
Talk to me in French; code, schema and docs in English (follow the repo's
existing language choices). One item at a time: first your review of the
format, then the schema and loadTrace.ts with tests, then the replay
engine, then display and navigation. Stop and wait for me after each. When
the format is final, write it down (README + schema) so I can hand it back
to the solver project, which will then write one 1.3 file per solve.
```
