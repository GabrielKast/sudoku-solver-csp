# Review of the move-by-move mode (change `add-move-propagation-mode`)

The user's feedback on the traces of the hard grid in both modes (Gist of 2026-12-14, `hard-wave.json`, `hard-move.json`), opened in the Sudoku Replay Viewer. Each entry keeps the user's words (translated from French), then Claude's analysis, then where the problem comes from and what is still to decide. Nothing is fixed yet.

Where a problem can come from: **engine** (a wrong deduction or order), **trace** (what `Sudoku.Trace` writes for the viewer), **viewer** (another project: only a note can be written for it), **design** (the behaviour was intended by the design and the user wants it changed: design and specs change first).

## 1. Trace `hard-move.json`

### 1.1 The rows still say "Vague 1 … n"

**User (2026-12-14):** "There is still 'Vague 1…n' in the rows shown to the right of the Sudoku." (Screenshot: "Vague 1 · 14 éliminations", "Vague 28 · L8C6 ← 2", "Vague 31 · L6C3 ← 5 · 2 éliminations".)

**Analysis:** the trace gives each step a `wave` number, and the viewer writes "Vague n" from it [Established: the screenshot and the format 1.3 schema, whose only numbering field is `wave`]. The trace does not say which mode produced it, so the viewer cannot write "Coup n" in move mode [Deduction].

**Comes from:** viewer and format. The format belongs to the viewer (its schema is the contract).

**To decide:** keep "Vague" in both modes, or ask the viewer for a way to say "move" (for example a top-level field naming the mode, or a label), which means a new format version proposed to the viewer session.

### 1.2 Steps 1 to 27 should be one step at the start

**User (2026-12-14):** "For the solver: steps 1 to 27 (only eliminations) should be in one single step at the beginning."

**Analysis:** waves 1 to 27 of the main line are the moves of the 27 givens, one per wave, and they hold only eliminations [Established: in `hard-move.json`, every step of waves 1 to 27 is an `eliminateCandidate`]. This is what the design and the spec ask for: the starting queue holds the givens first (Q6 a), move mode takes one cause per wave, scenario "One given at a time" (spec `propagation-modes`), and design H3 even expects "its first 27 waves alone are the 27 givens' moves".

**Comes from:** design. Not a bug of the code; the user now wants another behaviour at the start.

**To decide:** how to group them. Options seen so far [Original proposal - to verify]:
- (a) the first wave of a solve takes every given at once, in both modes; move mode starts taking one cause at a time after it. In wave mode nothing changes;
- (b) the same, but only in the trace (the engine keeps one move per given, the trace merges waves 1 to 27 into one row). The engine and the trace would then disagree;
- (c) another grouping the user has in mind.

### 1.3 A move whose eliminations have nothing to do with its assign (wave 31, and the same for every wave = move)

**User (2026-12-14):** about wave 31:

```
{"type": "eliminateCandidate", "row": 0, "col": 2, "candidates": [6,9], "wave": 31},
{"type": "eliminateCandidate", "row": 3, "col": 2, "candidates": [1], "wave": 31},
{"type": "assign", "row": 5, "col": 2, "value": 5, "wave": 31},
```

"This wave makes no sense at all. First, the eliminations come before an assign. Second, the eliminations have nothing to do with the assign: 6, 9 and 1 are eliminated while a 5 is assigned. It looks like the eliminations were found for another reason, after another change than 'assign 5'. At least everything is in column 3. Same for every wave = move."

**Analysis** (checked by replaying `hard-move.json` up to wave 30):
- Wave 31 is the move of the cause L6C3, which had one candidate left, 5. Its move is "L6C3: fix 5" plus the removals of the 5, but no other cell of row 6, column 3 or block 4 still had the 5, so there was nothing to remove [Established: replay].
- The two eliminations come from **"only place" in block 4**: after wave 30 the 1 is possible only in L4C3 within block 4. So the move also holds "L4C3: keep only {1}" (L4C3 goes from {1, 4, 6} to {1}) and "remove 1 in column 3, except L4C3" (L1C3 goes from {1, 6, 9} to {6, 9}) [Established: replay]. The user read it right: these eliminations are about the 1, not the 5.
- Why they are in L6C3's move: block 4's 1 was left with a single place at **wave 19**, when L6C2 and L6C3 lost their 1 [Established: replay]. Both cells then went into the queue as ordinary causes and waited. At wave 25 L6C3 fell to one candidate, became a placement, and was taken at wave 31, before the older causes. When a cause is taken, the interpreter reads the cell's **current** state and also looks for "only place" in its groups. So the move of "L6C3 is 5" also carries the consequence of "L6C3 lost the 1", twelve waves later [Deduction from design D17 and D18].
- This follows the design: D17 chose "a cause is a cell name, read with its current state" and set aside "a cause records what happened (lost the 5)"; the spec says the interpreter deduces "elimination and fixing from those cells, only place in their groups". With placements first (Q1), the old part of a cause can wait a long time and come out with an unrelated placement.
- The order of the lines (eliminations before the assign) comes from the trace: within a wave, `Sudoku.Trace` writes the cells row by row, so L1C3 and L4C3 (rows 1 and 4) come before L6C3 (row 6) [Established: `Sudoku.Trace.diff/3`]. Nothing says which cell is the cause.
- The rows show the candidates left, not the value removed ("[6, 9]" for "lost the 1"): that is the format, whose `candidates` is "the full list after the step (not a difference)" [Established: schema, `candidatesStep`].

**Comes from:** design (what a move holds), and trace (the order of the lines within a wave). The display of the candidates left is the viewer's format.

**To decide:**
- What a move holds. Options [Original proposal - to verify]:
  - (a) a move is only what follows from the cause's latest change: a placement gives "fix" and its removals, and nothing else; "only place" in the groups is a separate kind of cause, queued when a cell **loses** a value. This means a cause records what happened (the alternative set aside in D17), and it changes the specs;
  - (b) keep the cell as the cause, but split its move in two when the cell is a placement: first "fix" and its removals, and the "only place" part goes back into the queue as an ordinary cause;
  - (c) keep the behaviour and only make it readable in the trace (cause first, then its consequences).
- The order of the lines in a wave: the cause's step first, then the rest (a trace change, small, independent of the choice above).

**Decision (user, 2026-12-14):** "A cause is what happens to a cell! Either a constraint not followed, or a message back from a cell that has just mutated, changed." So a cause is not a cell name: it is something that happened. This reverses design D17's choice ("a cause is a cell name, read with its current state"), whose set-aside alternative was "a cause records what happened".

Parked by the user (2026-12-14), to come back to once the cause is fixed and a stable version gives new JSON traces:
- **"A constraint not followed"**, the other kind of cause: "another subject, keep it in mind". Readings offered, none chosen: (a) a constraint not yet applied (the givens at the start), (b) a violated constraint, (c) a rule left with a single place for a value.
- **A cell losing several values in one wave** (L4C3 from {1, 4, 6} to {1}). User: "that surprises me; fixing the meaning of 'cause' will help. 'Lost the 4 and the 6' is quite possible if one candidate is left at the end. But I do not see in which case two candidates can be removed at once." Fact for later [Established: replay of `hard-move.json`]: here it is "only place": the move sent "L4C3: keep only {1}", which takes away the 4 and the 6 together.

Next: fix the cause (design and specs of the change first, then code), then regenerate the traces.

## Status

| # | Comes from | Decision needed | Fixed |
|---|---|---|---|
| 1.1 | viewer / format | yes | no |
| 1.2 | design | yes | no |
| 1.3 | design + trace | yes | no |
