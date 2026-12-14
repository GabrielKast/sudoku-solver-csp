# Spec Delta

## Purpose

Describes the queue of causes that sits before the interpreter, whose causes are what happened to the cells, first in, first out; and the two propagation modes that take causes from it: wave mode (all waiting causes at once) and move mode (one cause per wave), which must give the same answers.

## ADDED Requirements

### Requirement: What happens to the cells in a wave becomes causes in a queue
After each wave, each announcement SHALL give one cause per thing that happened to its cell in that wave: "X lost the v" for each value v it lost, "X is v" when it fell to one candidate v, and "X is fixed with v" when it was fixed. A cell SHALL NOT be a cause by itself. The queue SHALL be first in, first out. Within one wave, causes SHALL be added in the cells' order, and for one cell its losses by increasing value, then what it became (design D23).

#### Scenario: Two cells lost a value
- **GIVEN** the queue holds "1.5 lost the 3", and in the last wave 3.8 {1, 4, 7} and 6.8 {2, 5, 7} each lost the 7
- **WHEN** the wave is closed
- **THEN** the queue holds "1.5 lost the 3", "3.8 lost the 7", "6.8 lost the 7", in this order

#### Scenario: One announcement, two causes
- **GIVEN** the queue holds "1.5 lost the 3", and in the last wave 3.8 {4, 7} lost the 7
- **WHEN** the wave is closed
- **THEN** the queue holds "1.5 lost the 3", "3.8 lost the 7", "3.8 is 4", in this order

#### Scenario: A cell fixed by "fix"
- **GIVEN** 6.3 had one candidate left, 5, and the last wave carried "6.3: fix 5"
- **WHEN** the wave is closed
- **THEN** the queue gets "6.3 is fixed with 5", and no loss for 6.3

#### Scenario: Causes are taken in the order they happened (wave 31 of the hard grid)
- **GIVEN** in move mode the queue holds "6.2 lost the 1", then "6.3 lost the 1", then later "6.3 is 5"
- **WHEN** the causes are taken one by one
- **THEN** the moves of "6.2 lost the 1" and "6.3 lost the 1" come before the move of "6.3 is 5", and the move of "6.3 is 5" carries only "6.3: fix 5" and the removals of the 5

### Requirement: Causes taken together make one wave
The causes taken from the queue at one time SHALL be given to the interpreter together, and all the orders it produces from them SHALL leave as one wave. When the causes taken give no order, no wave SHALL be sent and the next causes SHALL be taken.

#### Scenario: One cause, one move
- **GIVEN** the cause taken is "1.2 is fixed with 8"
- **WHEN** the interpreter turns it into orders
- **THEN** one wave leaves with "remove 8 in row 1, column 2 and block 1, except 1.2"

#### Scenario: A cause with nothing to do
- **GIVEN** the cause taken is "4.4 is fixed with 6", and no other cell of its row, column or block still has the 6
- **WHEN** the interpreter turns it into orders
- **THEN** no wave is sent, and the next cause in the queue is taken

### Requirement: Wave mode takes every waiting cause
In wave mode, all the causes waiting in the queue SHALL be taken at once, so each wave carries every order that follows from the previous wave.

#### Scenario: All the givens at once
- **GIVEN** the starting queue of a grid with 27 givens, in wave mode
- **WHEN** the first causes are taken
- **THEN** all of them are taken, and one wave carries the removals of the 27 givens

### Requirement: Move mode takes one cause per wave
In move mode, the first cause in the queue SHALL be taken alone, so each wave carries one move: one cause and only what follows from it. Every order of a move SHALL carry the value of its cause.

#### Scenario: One given at a time
- **GIVEN** the starting queue of a grid whose first given is 1.2 fixed with 8, in move mode
- **WHEN** the causes are taken until a wave leaves
- **THEN** that wave carries only "remove 8 in row 1, column 2 and block 1, except 1.2"

#### Scenario: The causes of a move go to the back of the queue
- **GIVEN** in move mode the queue holds "1.4 is fixed with 2" then "1.7 is fixed with 4", and the move of "1.2 is fixed with 8" makes 1.1 and 2.3 lose the 8, each keeping several candidates
- **WHEN** that wave is closed
- **THEN** the queue holds "1.4 is fixed with 2", "1.7 is fixed with 4", "1.1 lost the 8", "2.3 lost the 8", and the next cause taken is "1.4 is fixed with 2"

#### Scenario: A loss checks only its value
- **GIVEN** in move mode the cause taken is "6.3 lost the 1", block 4's 1 is possible only in 4.3 {1, 4, 6}, and row 6's 7 is possible only in 6.5
- **WHEN** the interpreter turns it into orders
- **THEN** the wave carries "4.3: keep only {1}" and "remove 1" in 4.3's groups where another cell still has it, and nothing about the 7

### Requirement: Calm is an empty queue
A branch's waves SHALL end with "calm" when the queue of causes is empty and the grid is neither solved nor invalid. While causes are waiting, the waves SHALL go on.

#### Scenario: Nothing left to take
- **GIVEN** the last causes taken gave no order, the queue is empty, and cells 5.5 {3, 7} and 2.3 {1, 4, 6} are not fixed
- **WHEN** the receiver looks for the next causes
- **THEN** the branch's waves end with "calm"

#### Scenario: Waiting causes keep the waves going
- **GIVEN** in move mode the last move changed no cell, and "7.7 lost the 2" is still waiting in the queue
- **WHEN** the receiver looks for the next causes
- **THEN** the waves do not end, and "7.7 lost the 2" is taken

### Requirement: The starting queue holds what the start gives
When a solve starts, the given cells SHALL be fixed with their values, and the starting queue SHALL hold, in the cells' order: for each cell, "X lost the v" for each value v its rules state that the cell does not have at start, by increasing value, then "X is fixed with v" if it is a given. When an attempt starts, its queue SHALL start empty, and what its first wave did SHALL fill it (design D21, D23).

#### Scenario: The start of the hard grid
- **GIVEN** the hard grid, whose first given in the cells' order is 1.2 = 8, and whose cells 1.1 and 1.3 are not given
- **WHEN** the solve starts
- **THEN** 1.2 is fixed with 8, the queue starts with "1.2 lost the 1", …, "1.2 lost the 7", "1.2 lost the 9", "1.2 is fixed with 8", and no cause names 1.1 or 1.3

#### Scenario: A problem with no given
- **GIVEN** three cells A {1, 2}, B {1, 2} and C {1, 2, 3}, one rule "A, B and C hold each of the values {1, 2, 3} exactly once", and no given
- **WHEN** the solve starts, in either mode
- **THEN** the starting queue holds "A lost the 3", "B lost the 3", and C is fixed with 3 by the waves, before any attempt

#### Scenario: An attempt's queue
- **GIVEN** an attempt tries 5 in cell 2.2 {5, 8, 9}
- **WHEN** its first wave is closed
- **THEN** its queue holds "2.2 lost the 8", "2.2 lost the 9", "2.2 is 5"

### Requirement: The propagation mode is chosen when solving
The solver SHALL accept the propagation mode as an option, wave mode by default. The same mode SHALL be used by every branch of the solve. The mode SHALL know nothing about Sudoku: it only chooses which waiting causes are taken.

#### Scenario: Asking for move mode
- **GIVEN** the hard grid written as one line
- **WHEN** it is solved with the option "propagation: move"
- **THEN** every branch of the solve takes one cause per wave

#### Scenario: Default mode
- **GIVEN** the hard grid written as one line
- **WHEN** it is solved with no propagation option
- **THEN** every branch takes every waiting cause at once (wave mode)

### Requirement: Both modes give the same answers
For the same problem, with no budget of attempts, both modes SHALL give the same kind of final answer, and, when there is a solution, the same solved grid. Their counters, waves and attempts MAY differ.

#### Scenario: The test grids in both modes
- **GIVEN** the 84 test grids
- **WHEN** each is solved in wave mode and in move mode
- **THEN** both modes give the same final answer and the same solution for every grid, and every solution satisfies all 27 rules

#### Scenario: A problem with no solution in both modes
- **GIVEN** three cells A, B and C, each with {1, 2}, and one rule "A, B and C hold no value twice"
- **WHEN** it is solved in wave mode and in move mode
- **THEN** both modes answer "no solution"
