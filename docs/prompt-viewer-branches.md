# Prompt for the viewer: show the solver's attempts as variations

Paste the block below into a new Claude Code session opened in `/home/g/wks/sudoku-viewer`.

```
Context: this viewer replays traces from my CSP solver project
(/home/g/wks/sudoku-solver-csp). Today that solver writes two v1.2 files per
solve (command: mix sudoku.solve "<grid>" <name>):
- <name>.json: the winning path only;
- <name>-all.json: everything, as one flat line: each failed attempt, then
  unassign / restoreCandidate steps that undo it cell by cell, then the next
  attempt.
The undo steps are noise: functionally they say nothing. What I want is what
chess players do with variations: the main line of the game, and at the move
where an attempt was made, a variation that was tried and failed, possibly
with sub-variations inside it. Your job in this session is to evolve the
format and the viewer for that, step by step with me.

Read first: CLAUDE.md, README.md, sudoku_replay_viewer_prompt.md,
public/schema/trace.schema.json, src/model/loadTrace.ts, and
public/examples/norvig-difficile.json (failed attempts and backtracks,
written flat, without saying so).

How the solver works (the words to use with me):
- The solver works in WAVES: in one wave, many cells lose candidates or get
  solved at the same time. Waves stop on "calm" (nothing changes), "invalid"
  (a cell has no candidate left) or "solved".
- At calm without a solution, the TREE OF ATTEMPTS picks a cell and tries one
  value on a copy: a new BRANCH. A branch ends solved, or is dropped (it
  turned invalid, or every value tried below it failed). Then the solver goes
  back to the parent's calm grid and tries the next value.
- The solver knows the whole tree: for each branch, its parent, the cell and
  value tried, its outcome, its steps.

Real example (a "hard" grid, 318 flat steps today):
  steps 1-83     main line: waves to calm
  steps 84-135   try L1C3 = 6 -> invalid           (failed variation)
  steps 136-174  undo, back to calm                (noise)
  steps 175-198  L1C3 = 9 -> calm                  (main line goes on)
  steps 199-236  inside it, try L4C6 = 3 -> invalid (failed variation)
  steps 237-270  undo                              (noise)
  steps 271-318  L4C6 = 4 -> solved                (main line ends)
(L1C3 = row 1, column 3, counted from 1; the viewer's row 0, col 2.)

What to evolve (to discuss with me, one item at a time, options first):
1. Format 1.3, chosen direction: NESTED VARIATIONS. Sketch, to refine:
     "steps": [
       ...main line steps...,
       { "type": "branch",
         "try": {"row": 0, "col": 2, "value": 6},
         "outcome": "invalid",
         "steps": [ ...steps of the failed attempt, may hold branches... ] },
       { "type": "assign", "row": 0, "col": 2, "value": 9 },
       ...
     ]
   The main line is the winning path. A "branch" step changes nothing on
   the main line: after it, the game goes on from the position before it.
   No undo steps. One file is enough (the viewer can show the main line
   alone, or unfold the variations). For "no solution", the main line ends
   on calm and every attempt is a failed branch.
   Alternative to compare: flat markers ("attemptStart" / "attemptEnd" with
   its outcome) where the viewer returns by itself to the position before
   the attempt. Simpler to replay, but the tree is not written in the file.
   Schema notes: additionalProperties is false everywhere; any new field or
   type must be declared in the schema, loadTrace.ts and the docs together
   (CLAUDE.md rule). Keep 1.0-1.2 files accepted. Validation rules to state:
   which fields a branch needs, which outcomes exist, whether a branch's
   first step must be its "try".
2. Position model: today a position is one number n (initial grid plus
   steps 0..n-1), used by the slider and by ?step=n in the URL. With
   variations, a position is a path (e.g. main line step 84, then step 12
   of its variation). Keep the replay deterministic and reversible, and
   decide what the URL holds.
3. Display: show where we are ("Main line" / "Variation: L1C3 = 6, depth 1,
   failed"), the variations available at the current step, and their
   outcome (e.g. colour, or marks on the slider).
4. Navigation: on the main line by default; enter a variation, leave it
   (back to where it was tried), next / previous variation; maybe a small
   tree or list to click on.
5. Optional: play a whole wave as one step ("Next wave"), if steps carry
   their wave.
6. Update tools/norvig_trace.py to write variations too, if cheap, so the
   examples show the feature without my solver.

Rules: the viewer must never contain solving logic (CLAUDE.md); entering
and leaving a variation is replay of given steps, not deduction. Talk to me
in French; code, schema and docs in English (follow the repo's existing
language choices for the README). Pose each question with a concrete
example. Do one item, test it, then stop and wait for me. At the end, write
down the final 1.3 format so I can hand it back to the solver project.
```

## Notes for the solver project (not part of the prompt)

- Today `mix sudoku.solve` writes two v1.2 files: `<name>.json` (winning path) and `<name>-all.json` (flat, with undo steps).
- Direction chosen by the user on 2026-12-14: failed attempts as nested variations, as in chess, with no undo steps. The solver side waits until the viewer has settled its 1.3 format; then one file per solve may be enough.
