# Prompt 7 (paste after /clear)

```
Step: correct the documents that still say cells should NOT be processes.
This is the separate step announced in the proposal of the archived change
(section "Correction to existing documents"). One small step, then stop.

Read first:
- openspec/changes/archive/2026-12-13-first-event-architecture/proposal.md
  ("Correction to existing documents") and design.md (D1: cells are
  processes, decided by the user; D11: how a branch is stopped; D16: two
  kinds of rules)
- the last entries of journal_sudoku_solver.md, including the
  retrospective of the first implementation session
- CLAUDE.md, section "Intended architecture (not yet decided ...)", which
  still says "Variables should not be BEAM processes by default" and lists
  candidate module names that now exist under other names
- csp_event_driven_solver_prompt.md (the technical brief, in French), at
  least lines ~355-370 (architecture D), ~503 ("Ne pas faire des variables
  des processus BEAM par défaut"), ~621, ~704, ~793, ~815, ~838 and ~903

How to work:
- First list, in my words, every passage that contradicts D1, with what
  you would change; do not edit yet. Separate real contradictions from
  passages that stay true (for example, "event-driven does not by itself
  require processes" is still true).
- The technical brief is a source document I wrote. Ask me before editing
  it: edit in place, or add a dated note that points to D1, or leave it as
  it is and only record the correction elsewhere.
- CLAUDE.md is guidance for future sessions: propose to replace the
  "not yet decided" section with what was decided and built (umbrella apps,
  the module names actually used, the glossary in docs/project-one-pager.md),
  and show me the new text before writing it.
- Pose each question with a concrete example; check any option against the
  documents before offering it (lessons of the retrospective).
- Code, names and documents in English; talk to me in French.

Update the journal after every exchange.

When the correction is done, update the progress table of
docs/project-one-pager.md, tell me, and wait.
```
