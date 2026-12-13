# wave-propagation Specification

## Purpose

Describes how one change spreads through the cells of a branch, wave after wave, using the addresser, the cells, the receiver and the interpreter, until the waves reach calm, the grid turns invalid, or the puzzle is solved (design D1–D7, D10).

## Requirements

### Requirement: A cell holds the truth about its own state
Each cell SHALL hold its own state: either "not solved, with a list of candidates" or "solved, with its value". A cell left with a single candidate SHALL be solved with it. No other part of the solver keeps a stored copy of a cell's state between waves (design D1, D5).

#### Scenario: A cell left with one candidate is solved
- **GIVEN** cell 3.8 is not solved, with candidates {4, 7}
- **WHEN** it receives the order "remove 7"
- **THEN** cell 3.8 is solved with 4

#### Scenario: A cell left with no candidate
- **GIVEN** cell 2.5 is not solved, with candidates {6}
- **WHEN** it receives the order "remove 6"
- **THEN** cell 2.5 is not solved and has no candidate left

### Requirement: A cell understands two orders, "remove" and "keep only"
A cell SHALL understand two orders, each carrying a list of candidates: "remove {…}" takes those candidates away; "keep only {…}" takes away every candidate that is not in the list. Both orders SHALL only ever take candidates away (design D3).

#### Scenario: Removing a list of candidates
- **GIVEN** cell 4.4 is not solved, with candidates {1, 2, 5, 6}
- **WHEN** it receives the order "remove {1, 6}"
- **THEN** cell 4.4 is not solved, with candidates {2, 5}

#### Scenario: Keeping only one candidate
- **GIVEN** cell 3.2 is not solved, with candidates {1, 7}
- **WHEN** it receives the order "keep only {7}"
- **THEN** cell 3.2 is solved with 7

#### Scenario: Keeping a candidate the cell no longer has
- **GIVEN** cell 3.2 is not solved, with candidates {1, 4}
- **WHEN** it receives the order "keep only {7}"
- **THEN** cell 3.2 is not solved and has no candidate left

### Requirement: Every cell answers every wave exactly once
For each wave, every cell SHALL send exactly one announcement, even when no order of the wave carries its name. The announcement SHALL say whether the cell has changed during this wave and give its complete current state (design D3, D4).

#### Scenario: A cell concerned by an order
- **GIVEN** cell 3.1 is not solved, with candidates {2, 7, 9}
- **WHEN** a wave carries "remove 7 → 3.1, 3.8, 5.4"
- **THEN** cell 3.1 announces "changed, not solved, candidates {2, 9}"

#### Scenario: A cell not concerned by any order
- **GIVEN** cell 9.9 is solved with 1
- **WHEN** a wave carries no order with the name 9.9
- **THEN** cell 9.9 announces "not changed, solved with 1"

#### Scenario: A cell concerned by two orders in the same wave
- **GIVEN** cell 5.5 is not solved, with candidates {2, 3, 7}
- **WHEN** a wave carries "remove 7 → 5.5" and "remove 2 → 5.5, 5.6"
- **THEN** cell 5.5 sends one single announcement: "changed, solved with 3"

### Requirement: The addresser labels each order with its recipients
The addresser SHALL add to each order the list of cells it applies to, using only the index "which cell is in which group": it SHALL turn the groups named by the order into the cells of those groups, minus the cells named as exceptions. It SHALL apply no rule and SHALL NOT read the state of the grid. The labelled wave SHALL be sent to all the cells of the branch. Each cell SHALL apply only the orders that carry its name (design D4).

#### Scenario: Labelling an order
- **GIVEN** the interpreter produces "remove 7 in row 3, column 4 and block 2, except 3.4"
- **WHEN** the addresser prepares the wave
- **THEN** the wave carries "remove 7" labelled with the 20 cells of row 3, column 4 and block 2 other than 3.4, and is sent to all 81 cells

#### Scenario: The addresser does not look at the grid
- **GIVEN** cell 3.6 is solved with 2, so it no longer has the 7
- **WHEN** the addresser labels "remove 7 in row 3, column 4 and block 2, except 3.4"
- **THEN** 3.6 is among the recipients, and when the wave arrives it announces "not changed, solved with 2"

#### Scenario: An order aimed at one cell
- **GIVEN** the interpreter produces "3.2: keep only {7}"
- **WHEN** the addresser prepares the wave
- **THEN** the wave carries "keep only {7}" labelled with 3.2 alone

#### Scenario: A cell ignores orders that do not carry its name
- **GIVEN** cell 6.6 has candidates {4, 7}
- **WHEN** it receives a wave carrying only "remove 7 → 3.1, 3.8, 5.4"
- **THEN** cell 6.6 keeps candidates {4, 7} and announces "not changed"

### Requirement: The receiver closes a wave only when every cell has answered
The receiver SHALL wait for one announcement from every cell of its branch, in any order, before it rebuilds the grid. It SHALL rebuild the grid from these announcements alone, without keeping the previous grid. The next wave SHALL leave only after that (design D5).

#### Scenario: Answers arrive in any order
- **GIVEN** a branch of 81 cells and a wave just sent
- **WHEN** 80 announcements have arrived, in any order
- **THEN** the receiver does not rebuild the grid and no new wave leaves

#### Scenario: The last answer closes the wave
- **GIVEN** 80 announcements have arrived for the current wave
- **WHEN** the 81st announcement arrives
- **THEN** the receiver rebuilds the grid from the 81 announcements and runs the interpreter on it

### Requirement: Elimination
When a cell changed during the last wave and is now solved with a value, the interpreter SHALL produce the order "remove that value" in each group of that cell, with that cell as an exception. It SHALL name groups, not cells. A cell solved in an earlier wave, which did not change, SHALL produce no order; otherwise the same order would come back every wave and the waves would never reach calm (design D4, D6).

#### Scenario: A solved cell removes its value from its groups
- **GIVEN** cell 3.4 has just been solved with 7
- **WHEN** the interpreter reads the grid
- **THEN** it produces "remove 7 in row 3, column 4 and block 2, except 3.4"

#### Scenario: A cell solved earlier gives no new order
- **GIVEN** cell 3.4 was solved with 7 three waves ago, and did not change in the last wave
- **WHEN** the interpreter reads the grid
- **THEN** it produces no order because of 3.4

### Requirement: Only place
When a rule says that each of its values appears exactly once in its group (kind "exactly once", design D16), and one of these values has a single possible cell left in that group, the interpreter SHALL send that cell the order "keep only {that value}". A rule that only says "no value twice" SHALL NOT give this deduction. Losing a candidate SHALL NOT, by itself, make the other cells of a group lose that same candidate (design D6).

#### Scenario: The last place for a value in a row
- **GIVEN** in row 3 the 7 is only possible in 3.2 {1, 7} and 3.8 {4, 7}
- **WHEN** 3.8 loses the 7 and the interpreter reads the grid
- **THEN** it produces "3.2: keep only {7}", and it does not produce "remove 7" for 3.2

#### Scenario: No only place under "no value twice"
- **GIVEN** cells A {1, 2}, B {1, 2} and C {1, 2, 3, 4}, and one rule "A, B and C hold no value twice"
- **WHEN** the interpreter reads the grid
- **THEN** it does not produce "C: keep only {3}", since C may also be 4

### Requirement: The interpreter re-checks only the groups of the cells that changed
The interpreter SHALL re-check only the groups that contain at least one cell whose announcement said "changed" during the wave (design D6).

#### Scenario: Two cells changed
- **GIVEN** in the last wave only cells 3.8 and 6.8 announced "changed"
- **WHEN** the interpreter reads the grid
- **THEN** it re-checks row 3, row 6, column 8, block 3 and block 6, and no other group

#### Scenario: First wave of a solve
- **GIVEN** the starting grid, before any wave has run
- **WHEN** the interpreter reads it for the first time
- **THEN** it re-checks every group, as if every cell had changed

### Requirement: The interpreter is a calculation
The interpreter SHALL give the same orders or the same verdict for the same grid, the same set of changed cells and the same rules, and SHALL keep nothing from one wave to the next. It SHALL be usable without any cell or receiver running (design D6).

#### Scenario: Same input, same output
- **GIVEN** a grid, the cells that changed and the Sudoku rules
- **WHEN** the interpreter is run twice on them
- **THEN** both runs give the same orders, or the same verdict

### Requirement: The waves of a branch end on calm, invalid or solved
The waves of a branch SHALL stop on exactly one of three outcomes: **solved** when every cell is solved; **invalid** when the grid cannot lead to a solution; **calm** when the interpreter produces no order and the grid is neither solved nor invalid (design D7).

#### Scenario: Solved
- **GIVEN** a wave after which all 81 cells are solved and no group holds a value twice
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "solved"

#### Scenario: Invalid because a cell has no candidate
- **GIVEN** cell 2.5 is not solved and has no candidate left
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "invalid"

#### Scenario: Invalid because two cells hold the same value in a group
- **GIVEN** cells 4.1 and 4.6 were both solved with 5 during the same wave
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "invalid"

#### Scenario: Invalid because a value has no place left in a group
- **GIVEN** block 5's rule says each of 1 to 9 appears exactly once, and in block 5 no cell is solved with 8 and no cell still has the 8 as a candidate
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "invalid"

#### Scenario: Calm
- **GIVEN** a grid where no rule gives any new order, and some cells are not solved
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "calm"

### Requirement: Candidates only shrink
From one wave to the next, a cell SHALL never gain a candidate. A solved cell SHALL stay solved with the same value until its branch stops (technical brief §10).

#### Scenario: Comparing two successive grids
- **GIVEN** the grids rebuilt at waves n and n+1 of the same branch
- **WHEN** they are compared cell by cell
- **THEN** every cell's candidates at wave n+1 are among its candidates at wave n

### Requirement: Cells and addresser know nothing about Sudoku
Cells, the addresser and the receiver SHALL work only with cells, values, orders and the index given to them. Sudoku knowledge SHALL live only in the rules the interpreter consults. A problem that is not a Sudoku SHALL run through the same waves (design Goals, D2).

#### Scenario: A small problem that is not a Sudoku
- **GIVEN** three cells A, B and C with candidates {1, 2}, {1, 2} and {1, 2, 3}, and one rule "A, B and C hold each of the values {1, 2, 3} exactly once"
- **WHEN** the waves run
- **THEN** C is solved with 3 by "only place", A and B keep {1, 2}, and the waves end with "calm", using the same cells, addresser, receiver and interpreter as for Sudoku, with only the rules and the index changed

### Requirement: The history records each grid without the solver depending on it
After rebuilding a grid, the receiver SHALL publish it to the history, labelled with its branch and wave number. The solver SHALL never wait for the history nor read from it, and SHALL give the same result with or without the history (design D10).

#### Scenario: Grids are recorded with their labels
- **GIVEN** a solve with the history running
- **WHEN** branch 2 rebuilds its grid at wave 3
- **THEN** the history records that grid labelled "branch 2, wave 3"

#### Scenario: Same result without the history
- **GIVEN** the same puzzle solved once with the history and once without it
- **WHEN** both solves end
- **THEN** they give the same final answer and the same solution
