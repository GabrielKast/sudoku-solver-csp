# attempt-search Specification

## Purpose

Describes how the solver checks the problem it is given, tries a value when the waves of a branch reach calm without a solution, drops the branches that turn invalid, and gives its final answer: solution, no solution, limit reached, interrupted or model error (design D8, D9, D11–D15).

## Requirements

### Requirement: The entrance check rejects a malformed problem before anything starts
Before any cell, receiver or tree of attempts is created, the solver SHALL check the form of the problem once. If it finds a problem, it SHALL answer "model error" with the list of every problem found, with no counts, and SHALL start nothing. It SHALL NOT judge the content of the grid (design D15).

#### Scenario: A rule names a cell that does not exist
- **GIVEN** a problem where the rule "row 3" names cell 10.3
- **WHEN** the solver is asked to solve it
- **THEN** it answers "model error" with the problem "rule row 3 names cell 10.3, which does not exist", and no cell is created

#### Scenario: Several problems are reported together
- **GIVEN** a problem with a starting value 12 in cell 1.1 and cell 4.4 named twice
- **WHEN** the solver is asked to solve it
- **THEN** it answers "model error" with both problems in the list

#### Scenario: A well-formed problem that has no solution is not a model error
- **GIVEN** a well-formed grid with two 5s in row 4 at the start
- **WHEN** the solver is asked to solve it
- **THEN** it does not answer "model error"; it answers "no solution"

### Requirement: A value is tried only when the waves reach calm without a solution
The tree of attempts SHALL try a value only when a branch's waves end with "calm" and the grid is not solved. A wave SHALL never contain a guess, and the tree SHALL never see individual orders (design Goals, D8).

#### Scenario: Waves solve the puzzle on their own
- **GIVEN** an easy grid that the waves solve without any guess
- **WHEN** the solver runs
- **THEN** it answers "solution" after zero attempts

#### Scenario: Calm without a solution
- **GIVEN** a branch whose waves end with "calm" and cell 5.5 still has {3, 7}
- **WHEN** the tree of attempts receives "calm"
- **THEN** it starts a new branch that tries a value for a cell of that grid

### Requirement: The cell to try is the one with the fewest candidates
Among the cells not solved, the tree SHALL choose the one with the fewest candidates. On a tie, it SHALL choose the one that sees the most solved cells (two cells see each other when they share a rule). On a further tie, it SHALL choose the first one in the cells' order (design D14).

#### Scenario: Fewest candidates
- **GIVEN** 2.3 has {1, 4, 6} and 5.5 has {3, 7}
- **WHEN** the tree chooses a cell to try
- **THEN** it chooses 5.5

#### Scenario: Tie on candidates
- **GIVEN** 4.4 and 7.2 both have {3, 8}, 4.4 sees 15 solved cells and 7.2 sees 9, and no cell has fewer candidates
- **WHEN** the tree chooses a cell to try
- **THEN** it chooses 4.4

#### Scenario: Tie on candidates and on solved cells seen
- **GIVEN** 1.2 and 8.8 both have {5, 9} and both see 12 solved cells, and no other cell beats them
- **WHEN** the tree chooses a cell to try
- **THEN** it chooses 1.2, the first one in the cells' order

### Requirement: The choice rule can be replaced alone
The rule that chooses the cell to try SHALL be replaceable without changing any other part of the solver. Replacing it SHALL NOT change which puzzles are solved, only the attempts made on the way (design D14).

#### Scenario: Comparing two choice rules
- **GIVEN** the user's rule and the classic rule (on a tie, the cell that sees the most unsolved cells)
- **WHEN** the same corpus of puzzles is solved with each rule, with no budget of attempts
- **THEN** both give the same kind of final answer ("solution" or "no solution") for every puzzle, and their counts of attempts can be compared

### Requirement: Values of a cell are tried one after another, in increasing order
For the chosen cell, the tree SHALL try its candidates one at a time, in increasing order, each in its own branch, and SHALL move to the next value only when the previous branch has turned invalid. Each new branch SHALL count as one attempt.

#### Scenario: Next value after a dead end
- **GIVEN** the tree chose cell 5.5 with {3, 7}, and branch "5.5 is 3" turned invalid
- **WHEN** the tree goes on
- **THEN** it starts branch "5.5 is 7", and the count of attempts is 2

### Requirement: An attempt works on a copy and leaves its parent untouched
Each attempt SHALL start from a copy of its parent branch's cells, in which the tried cell receives the order "keep only {the tried value}". The parent's cells SHALL not change while the attempt runs, and SHALL stay alive and waiting until the tree no longer needs them (design D9, D13).

#### Scenario: The parent is untouched after a dead end
- **GIVEN** the parent branch has cell 5.5 with {3, 7} and cell 2.5 with {1, 6}
- **WHEN** branch "5.5 is 3" removes the 6 from its copy of 2.5 and then turns invalid
- **THEN** the parent's cell 2.5 still has {1, 6}, and branch "5.5 is 7" starts from that state

### Requirement: A dropped branch is stopped as a whole
When a branch turns invalid, the tree SHALL stop its receiver, and every cell of that branch SHALL stop with it (design D11).

#### Scenario: Dropping an invalid branch
- **GIVEN** branch "5.5 is 3" turns invalid at wave 3, because 2.5 has no candidate left
- **WHEN** the tree drops it
- **THEN** its receiver and its 81 cells are no longer running, and the tree starts branch "5.5 is 7"

### Requirement: When every value of a cell fails, its parent branch fails too
If every candidate of the chosen cell has led to an invalid branch, the parent branch SHALL be treated as invalid in turn, and the tree SHALL go on with the parent's own parent. When the starting branch itself fails, the solve ends with "no solution".

#### Scenario: Going back one level
- **GIVEN** branch "5.5 is 3" chose cell 2.5 with {1, 6}, and both "2.5 is 1" and "2.5 is 6" turned invalid
- **WHEN** the tree goes on
- **THEN** branch "5.5 is 3" is dropped as invalid and the tree starts branch "5.5 is 7"

#### Scenario: A small problem that is not a Sudoku and has no solution
- **GIVEN** three cells A, B and C, each with {1, 2}, and one rule "A, B and C hold no value twice"
- **WHEN** the solver runs
- **THEN** every attempt turns invalid and the solver answers "no solution", using the same parts as for Sudoku

### Requirement: The tree of attempts gives the final answer
The solve SHALL end with exactly one final answer, given by the tree of attempts: **solution** with the solved grid and its counters; **no solution** with its counters; **limit reached** with its counters and no grid; **interrupted** with its counters and no grid. "Model error" is given earlier, by the entrance check (design D12, D15).

#### Scenario: Solution
- **GIVEN** a branch whose waves end with "solved"
- **WHEN** the tree receives it
- **THEN** the solver answers "solution" with the 81 solved cells and its counters, and every rule is satisfied by that grid

#### Scenario: No solution
- **GIVEN** a well-formed grid with two 5s in row 4 at the start
- **WHEN** the solver runs
- **THEN** it answers "no solution"

### Requirement: The counters describe the whole solve
The tree of attempts SHALL keep counters during the solve and return them with every final answer except "model error": the number of attempts, the number of branches dropped, the total number of waves over all branches, the number of waves of the winning branch, the deepest level reached in the tree, and for each dropped branch its depth and its number of waves (design D12).

#### Scenario: Counters after one dead end
- **GIVEN** the starting branch reaches calm after 4 waves with 5.5 {3, 7}, branch "5.5 is 3" turns invalid after 3 waves, and branch "5.5 is 7" is solved after 5 waves
- **WHEN** the solver answers "solution"
- **THEN** its counters show 2 attempts, 1 branch dropped, 12 waves in total, 9 waves for the winning branch, a deepest level of 1, and "5.5 is 3": depth 1, 3 waves

### Requirement: The limit counts attempts
The solver SHALL accept a budget of attempts. When the budget runs out before a solution is found or proved impossible, it SHALL answer "limit reached" with its counters and no grid. The same grid with the same budget SHALL always give the same answer (design D12).

#### Scenario: The budget runs out first
- **GIVEN** a grid that needs more than 1,000 attempts, and a budget of 1,000 attempts
- **WHEN** the solver runs
- **THEN** it answers "limit reached" with counters showing 1,000 attempts, and no grid

#### Scenario: Same grid, same budget, same answer
- **GIVEN** the same grid and the same budget
- **WHEN** the solver runs twice
- **THEN** both runs give the same final answer and the same counters

### Requirement: The solve can be interrupted from outside
While the solve runs, the tree SHALL accept a request to stop from outside. It SHALL then answer "interrupted" with its counters and no grid (design D12, D13).

#### Scenario: The user presses "stop" during the demo
- **GIVEN** a solve in progress
- **WHEN** a request to stop arrives
- **THEN** the solver answers "interrupted" with its counters, and no grid

### Requirement: Nothing is left running after a solve
When the solve ends, whatever the final answer, no cell and no receiver SHALL still be running. If the tree of attempts fails, every receiver and every cell SHALL stop with it (design D11, D12).

#### Scenario: After a solution
- **GIVEN** a solve that ends with "solution" while other branches were still alive
- **WHEN** the final answer is given
- **THEN** no cell and no receiver of any branch is still running

#### Scenario: The tree fails
- **GIVEN** a solve in progress with several branches alive
- **WHEN** the tree of attempts fails
- **THEN** no cell and no receiver is left running
