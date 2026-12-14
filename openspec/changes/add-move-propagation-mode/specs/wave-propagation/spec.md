# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: A cell understands two orders, "remove" and "keep only"`
- TO: `### Requirement: A cell understands three orders, "remove", "keep only" and "fix"`

- FROM: `### Requirement: The interpreter re-checks only the groups of the cells that changed`
- TO: `### Requirement: The interpreter works from the causes it is given`

## REMOVED Requirements

### Requirement: A cell holds the truth about its own state
**Reason**: Cells no longer declare themselves solved when one candidate is left (user decision 4); a cell now has three states and only the order "fix" fixes it.
**Migration**: See the added requirement "A cell is in one of three states".

### Requirement: Elimination
**Reason**: Elimination now starts from a cause taken from the queue, not from "changed in the last wave", and sends removals only where a neighbour still has the value (user decisions 2 and 5).
**Migration**: See the added requirement "Elimination from a fixed cell".

## MODIFIED Requirements

### Requirement: A cell understands three orders, "remove", "keep only" and "fix"
A cell SHALL understand three orders: "remove {…}" takes those candidates away; "keep only {…}" takes away every candidate not in the list; "fix v" keeps only v and fixes the cell with it, or leaves it with no candidate if v is not among its candidates. All three SHALL only ever take candidates away (design D3, D19).

#### Scenario: Removing a list of candidates
- **GIVEN** cell 4.4 has candidates {1, 2, 5, 6}
- **WHEN** it receives the order "remove {1, 6}"
- **THEN** cell 4.4 has candidates {2, 5} and is not fixed

#### Scenario: Keeping only one candidate
- **GIVEN** cell 3.2 has candidates {1, 7}
- **WHEN** it receives the order "keep only {7}"
- **THEN** cell 3.2 has one candidate left, 7, and is not fixed

#### Scenario: Keeping a candidate the cell no longer has
- **GIVEN** cell 3.2 has candidates {1, 4}
- **WHEN** it receives the order "keep only {7}"
- **THEN** cell 3.2 is not fixed and has no candidate left

#### Scenario: Fixing a cell
- **GIVEN** cell 6.3 has one candidate left, 5
- **WHEN** it receives the order "fix 5"
- **THEN** cell 6.3 is fixed with 5

#### Scenario: Fixing a value the cell no longer has
- **GIVEN** cell 6.3 has candidates {2, 9}
- **WHEN** it receives the order "fix 5"
- **THEN** cell 6.3 is not fixed and has no candidate left

#### Scenario: Fix and remove of the same value in one wave
- **GIVEN** cell 4.1 has one candidate left, 5
- **WHEN** one wave carries "fix 5 → 4.1" and "remove 5 → 4.1, 4.2"
- **THEN** cell 4.1 is not fixed and has no candidate left

### Requirement: Every cell answers every wave exactly once
For each wave, every cell SHALL send exactly one announcement, even when no order of the wave carries its name. The announcement SHALL say whether the cell has changed during this wave, what happened to it in this wave (the values it lost; that it fell to one candidate, or was fixed), and its complete current state. The cell SHALL work this out from its own states before and after the wave; no other part keeps the grid between waves (design D3, D4, D23).

#### Scenario: A cell concerned by an order
- **GIVEN** cell 3.1 has candidates {2, 7, 9}
- **WHEN** a wave carries "remove 7 → 3.1, 3.8, 5.4"
- **THEN** cell 3.1 announces "changed, lost the 7, candidates {2, 9}"

#### Scenario: A cell not concerned by any order
- **GIVEN** cell 9.9 is fixed with 1
- **WHEN** a wave carries no order with the name 9.9
- **THEN** cell 9.9 announces "not changed, fixed with 1"

#### Scenario: A cell concerned by two orders in the same wave
- **GIVEN** cell 5.5 has candidates {2, 3, 7}
- **WHEN** a wave carries "remove 7 → 5.5" and "remove 2 → 5.5, 5.6"
- **THEN** cell 5.5 sends one single announcement: "changed, lost the 2 and the 7, one candidate left, 3, not fixed"

#### Scenario: A cell that is fixed
- **GIVEN** cell 6.3 has one candidate left, 5
- **WHEN** a wave carries "6.3: fix 5"
- **THEN** cell 6.3 announces "changed, fixed with 5", and that it lost nothing

### Requirement: The addresser labels each order with its recipients
The addresser SHALL add to each order the list of cells it applies to, using only the index "which cell is in which group": it SHALL turn the groups named by the order into the cells of those groups, minus the cells named as exceptions. It SHALL apply no rule and SHALL NOT read the state of the grid. The labelled wave SHALL be sent to all the cells of the branch. Each cell SHALL apply only the orders that carry its name (design D4).

#### Scenario: Labelling an order
- **GIVEN** the interpreter produces "remove 7 in row 3, column 4 and block 2, except 3.4"
- **WHEN** the addresser prepares the wave
- **THEN** the wave carries "remove 7" labelled with the 20 cells of row 3, column 4 and block 2 other than 3.4, and is sent to all 81 cells

#### Scenario: The addresser does not look at the grid
- **GIVEN** cell 3.6 is fixed with 2, so it no longer has the 7
- **WHEN** the addresser labels "remove 7 in row 3, column 4 and block 2, except 3.4"
- **THEN** 3.6 is among the recipients, and when the wave arrives it announces "not changed, fixed with 2"

#### Scenario: An order aimed at one cell
- **GIVEN** the interpreter produces "3.2: keep only {7}"
- **WHEN** the addresser prepares the wave
- **THEN** the wave carries "keep only {7}" labelled with 3.2 alone

#### Scenario: A cell ignores orders that do not carry its name
- **GIVEN** cell 6.6 has candidates {4, 7}
- **WHEN** it receives a wave carrying only "remove 7 → 3.1, 3.8, 5.4"
- **THEN** cell 6.6 keeps candidates {4, 7} and announces "not changed"

### Requirement: Only place
When a cause taken is "X lost the v", for each "exactly once" rule (D16) of X's groups where v has a single possible cell Y left, not fixed and with other candidates, the interpreter SHALL send "Y: keep only {v}" and, in the same move, "remove v" in Y's groups where another cell still has it, except Y. It SHALL look only at v and X's groups. "No value twice" rules SHALL NOT give this deduction, nor SHALL a loss alone remove v elsewhere (design D6, D18, D23).

#### Scenario: The last place for a value in a row
- **GIVEN** in row 3 the 7 is only possible in 3.2 {1, 7} and 3.8 {4, 7}, and no other cell of column 2 or block 1 has the 7
- **WHEN** 3.8 loses the 7, "3.8 lost the 7" is the cause taken, and the interpreter reads the grid
- **THEN** it produces "3.2: keep only {7}", and it does not produce "remove 7" for 3.2

#### Scenario: Only place comes with its removals
- **GIVEN** the cause taken is "2.2 lost the 3", after which block 1's 3 is only possible in 1.1 {1, 3, 6, 9}, and the 3 is still a candidate of 1.8 in row 1
- **WHEN** the interpreter reads the grid
- **THEN** one move holds "1.1: keep only {3}" and "remove 3 in row 1, except 1.1", plus column 1 if another of its cells still has the 3

#### Scenario: Wave 31 of the hard grid
- **GIVEN** the cause taken is "6.3 lost the 1", block 4's 1 is possible only in 4.3 {1, 4, 6}, and 1.3 {1, 6, 9} still has the 1
- **WHEN** the interpreter reads the grid
- **THEN** one move holds "4.3: keep only {1}" and "remove 1 in column 3, except 4.3"

#### Scenario: No only place under "no value twice"
- **GIVEN** cells A {1, 2}, B {1, 2} and C {1, 2, 3, 4}, one rule "A, B and C hold no value twice", and the cause taken is "B lost the 3"
- **WHEN** the interpreter reads the grid
- **THEN** it does not produce "C: keep only {3}", since the rule does not say the 3 must appear

### Requirement: The interpreter works from the causes it is given
The interpreter SHALL deduce orders only from the causes taken, each by its kind: "X is v" gives fixing, "X is fixed with v" gives elimination, "X lost the v" gives "only place" for v in X's groups. It SHALL check for "invalid" in the groups of every cell that changed in the last wave. In wave mode the causes taken are everything that happened in the last wave (design D6, D18, D23).

#### Scenario: Two cells changed
- **GIVEN** in the last wave only cells 3.8 and 6.8 announced "changed", and the causes taken are "3.8 lost the 7" and "6.8 lost the 2"
- **WHEN** the interpreter reads the grid
- **THEN** it looks for an only place for the 7 in row 3, column 8 and block 3, and for the 2 in row 6, column 8 and block 6, and it re-checks row 3, row 6, column 8, block 3 and block 6, and no other group

#### Scenario: Two cells changed, move mode
- **GIVEN** in the last wave cells 3.8 and 6.8 announced "changed", and only "3.8 lost the 7" is taken as the cause
- **WHEN** the interpreter reads the grid
- **THEN** it deduces orders only about the 7 in row 3, column 8 and block 3, and it checks for "invalid" in row 3, row 6, column 8, block 3 and block 6

#### Scenario: First wave of a solve
- **GIVEN** the starting grid, before any wave has run, in wave mode
- **WHEN** the interpreter reads it for the first time
- **THEN** it re-checks every group, since every cell counts as changed by the first wave, and it deduces only from the starting causes

### Requirement: The interpreter is a calculation
The interpreter SHALL give the same orders or the same verdict for the same grid, the same causes, the same changed cells and the same rules, and SHALL keep nothing from one wave to the next. It SHALL be usable without any cell or receiver running (design D6).

#### Scenario: Same input, same output
- **GIVEN** a grid, the causes taken, the cells that changed and the Sudoku rules
- **WHEN** the interpreter is run twice on them
- **THEN** both runs give the same orders, or the same verdict

### Requirement: The waves of a branch end on calm, invalid or solved
The waves of a branch SHALL stop on exactly one of three outcomes: **solved** when every cell is fixed; **invalid** when the grid cannot lead to a solution; **calm** when the queue of causes is empty and the grid is neither solved nor invalid (design D7, D17).

#### Scenario: Solved
- **GIVEN** a wave after which all 81 cells are fixed and no group holds a value twice
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "solved"

#### Scenario: Invalid because a cell has no candidate
- **GIVEN** cell 2.5 is not fixed and has no candidate left
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "invalid"

#### Scenario: Invalid because two cells hold the same value in a group
- **GIVEN** cells 4.1 and 4.6 were both fixed with 5 during the same wave
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "invalid"

#### Scenario: Invalid because a value has no place left in a group
- **GIVEN** block 5's rule says each of 1 to 9 appears exactly once, and in block 5 no cell is fixed with 8 and no cell still has the 8 as a candidate
- **WHEN** the interpreter reads the grid
- **THEN** the branch's waves end with "invalid"

#### Scenario: Calm
- **GIVEN** a grid where the queue of causes is empty, and some cells are not fixed
- **WHEN** the receiver looks for the next causes
- **THEN** the branch's waves end with "calm"

### Requirement: Candidates only shrink
From one wave to the next, a cell SHALL never gain a candidate. A fixed cell SHALL stay fixed with the same value until its branch stops (technical brief §10).

#### Scenario: Comparing two successive grids
- **GIVEN** the grids rebuilt at waves n and n+1 of the same branch, in either mode
- **WHEN** they are compared cell by cell
- **THEN** every cell's candidates at wave n+1 are among its candidates at wave n, and every cell fixed at wave n is fixed with the same value at wave n+1

### Requirement: Cells and addresser know nothing about Sudoku
Cells, the addresser and the receiver SHALL work only with cells, values, orders and the index given to them. Sudoku knowledge SHALL live only in the rules the interpreter consults. A problem that is not a Sudoku SHALL run through the same waves (design Goals, D2).

#### Scenario: A small problem that is not a Sudoku
- **GIVEN** three cells A, B and C with candidates {1, 2}, {1, 2} and {1, 2, 3}, and one rule "A, B and C hold each of the values {1, 2, 3} exactly once"
- **WHEN** the waves run, in either mode
- **THEN** C is fixed with 3 by "only place", A and B keep {1, 2}, and the waves end with "calm", using the same cells, addresser, receiver and interpreter as for Sudoku, with only the rules and the index changed

### Requirement: The history records each grid without the solver depending on it
After rebuilding a grid, the receiver SHALL publish it to the history, labelled with its branch and wave number, together with the orders of the wave that made it, in the order the interpreter listed them. The solver SHALL never wait for the history nor read from it, and SHALL give the same result with or without the history (design D10, D23).

#### Scenario: Grids are recorded with their labels
- **GIVEN** a solve with the history running
- **WHEN** branch 2 rebuilds its grid at wave 3
- **THEN** the history records that grid labelled "branch 2, wave 3", with the orders that wave carried

#### Scenario: Same result without the history
- **GIVEN** the same puzzle solved once with the history and once without it
- **WHEN** both solves end
- **THEN** they give the same final answer and the same solution

## ADDED Requirements

### Requirement: A cell is in one of three states
Each cell SHALL hold its own state, one of three: "several candidates", "one candidate left, not fixed", or "fixed with its value". A cell SHALL become fixed only through the order "fix"; a cell left with a single candidate SHALL only report it. No other part of the solver keeps a stored copy of a cell's state between waves (design D1, D5, D19).

#### Scenario: A cell left with one candidate only reports it
- **GIVEN** cell 3.8 has candidates {4, 7}
- **WHEN** it receives the order "remove 7"
- **THEN** cell 3.8 has one candidate left, 4, and is not fixed

#### Scenario: A cell left with no candidate
- **GIVEN** cell 2.5 has one candidate left, 6, and is not fixed
- **WHEN** it receives the order "remove 6"
- **THEN** cell 2.5 is not fixed and has no candidate left

#### Scenario: A given starts fixed
- **GIVEN** a grid whose cell 1.2 is given with 8
- **WHEN** the solve starts
- **THEN** cell 1.2 is fixed with 8

### Requirement: Elimination from a fixed cell
When a cause taken is "X is fixed with v", the interpreter SHALL produce the order "remove v" in each group of X where another cell still has v, with X as an exception. It SHALL name groups, not cells. When no other cell of its groups still has the value, it SHALL produce no order. A fixed cell that is not named by a cause taken SHALL produce no order (design D4, D6, D18, D23).

#### Scenario: A fixed cell removes its value from its groups
- **GIVEN** the cause taken is "3.4 is fixed with 7", and other cells of row 3, column 4 and block 2 still have the 7
- **WHEN** the interpreter reads the grid
- **THEN** it produces "remove 7 in row 3, column 4 and block 2, except 3.4"

#### Scenario: Only the groups where the value is still possible
- **GIVEN** the cause taken is "1.1 is fixed with 3", the 3 is still a candidate in row 1 and column 1, and no other cell of block 1 has it
- **WHEN** the interpreter reads the grid
- **THEN** it produces "remove 3 in row 1 and column 1, except 1.1"

#### Scenario: Nothing left to remove
- **GIVEN** the cause taken is "3.4 is fixed with 7", and no other cell of row 3, column 4 and block 2 still has the 7
- **WHEN** the interpreter reads the grid
- **THEN** it produces no order because of 3.4

#### Scenario: A cell fixed earlier gives no new order
- **GIVEN** cell 3.4 was fixed with 7 three waves ago, and no cause taken names it
- **WHEN** the interpreter reads the grid
- **THEN** it produces no order because of 3.4

### Requirement: Fixing a cell left with one candidate
When a cause taken is "X is v" (X left with one candidate, v, not fixed), the interpreter SHALL produce, as one move, "X: fix v" and "remove v" in each group of X where another cell still has it, except X (design D18, D19, D23).

#### Scenario: A cell fell to one candidate
- **GIVEN** the cause taken is "6.3 is 5", and other cells of row 6, column 3 and block 4 still have the 5
- **WHEN** the interpreter reads the grid
- **THEN** one move holds "6.3: fix 5" and "remove 5 in row 6, column 3 and block 4, except 6.3"

#### Scenario: Nothing to remove around it
- **GIVEN** the cause taken is "3.2 is 7", and no other cell of its groups still has the 7
- **WHEN** the interpreter reads the grid
- **THEN** the move holds only "3.2: fix 7"

### Requirement: A move lists its placements before its eliminations
The interpreter SHALL list the orders it produces with every placement ("fix v", "keep only {v}") before every elimination ("remove v"). This order is for reading: the cells SHALL apply the orders of a wave together, and the result SHALL NOT depend on their order (design D19, D23).

#### Scenario: Fixing comes before its removals
- **GIVEN** the cause taken is "6.3 is 5", and other cells of row 6, column 3 and block 4 still have the 5
- **WHEN** the interpreter reads the grid
- **THEN** its orders are, in this order, "6.3: fix 5", then "remove 5 in row 6, column 3 and block 4, except 6.3"

#### Scenario: Several causes in wave mode
- **GIVEN** in wave mode the causes taken are "3.2 is 7" and "6.3 is 5", and the 7 and the 5 are still candidates around them
- **WHEN** the interpreter reads the grid
- **THEN** its orders list "3.2: fix 7" and "6.3: fix 5" first, then the removals of the 7 and of the 5
