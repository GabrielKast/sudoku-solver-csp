# Spec Delta

## Purpose

Describes the queue of causes that sits before the interpreter, and the two propagation modes that take causes from it: wave mode (all waiting causes at once) and move mode (one cause per wave), which must give the same answers.

## ADDED Requirements

### Requirement: The cells that changed in a wave become causes in a queue
After each wave, every cell that announced "changed" SHALL be added to the branch's queue of causes, unless already waiting. The queue SHALL keep placements first: a cell fixed or left with one candidate is a placement and SHALL wait before every other cause. Within each kind, a new cause SHALL go at the end and a waiting cause SHALL keep its place. The interpreter SHALL read a cause's current state from the grid when the cause is taken.

#### Scenario: Two cells changed
- **GIVEN** the queue holds 1.5 {2, 6, 9}, and in the last wave only cells 3.8 {1, 4} and 6.8 {2, 5, 7} announced "changed"
- **WHEN** the wave is closed
- **THEN** the queue holds 1.5, 3.8, 6.8, in this order

#### Scenario: A placement goes before the other causes
- **GIVEN** the queue holds 1.5 {2, 6, 9} and 3.8 {1, 4}, and in the last wave cell 6.3 fell to one candidate, 5
- **WHEN** the wave is closed
- **THEN** the queue holds 6.3, 1.5, 3.8, in this order

#### Scenario: A cell already waiting is not added twice
- **GIVEN** the queue holds 3.8 {1, 4, 7} then 1.5 {2, 6, 9}, and in the last wave 3.8 announced "changed" again, now {1, 4}
- **WHEN** the wave is closed
- **THEN** the queue still holds 3.8 then 1.5, and 3.8 is read with its newest state when it is taken

#### Scenario: A waiting cell that becomes a placement moves forward
- **GIVEN** the queue holds 6.3 {5} (a placement), then 1.5 {2, 6, 9} and 3.8 {1, 4}, and in the last wave 3.8 fell to one candidate, 4
- **WHEN** the wave is closed
- **THEN** the queue holds 6.3, 3.8, 1.5, in this order

### Requirement: Causes taken together make one wave
The causes taken from the queue at one time SHALL be given to the interpreter together, and all the orders it produces from them SHALL leave as one wave. When the causes taken give no order, no wave SHALL be sent and the next causes SHALL be taken.

#### Scenario: One cause, one move
- **GIVEN** cell 1.2 is fixed with 8 and is the cause taken
- **WHEN** the interpreter turns it into orders
- **THEN** one wave leaves with "remove 8 in row 1, column 2 and block 1, except 1.2"

#### Scenario: A cause with nothing to do
- **GIVEN** cell 4.4 is the cause taken, it is fixed with 6, and no other cell of its row, column or block still has the 6
- **WHEN** the interpreter turns it into orders
- **THEN** no wave is sent, and the next cause in the queue is taken

### Requirement: Wave mode takes every waiting cause
In wave mode, all the causes waiting in the queue SHALL be taken at once, so each wave carries every order that follows from the previous wave.

#### Scenario: All the givens at once
- **GIVEN** the starting queue of a grid with 27 givens, in wave mode
- **WHEN** the first causes are taken
- **THEN** all of them are taken, and one wave carries the removals of the 27 givens

### Requirement: Move mode takes one cause per wave
In move mode, the first cause in the queue SHALL be taken alone, so each wave carries one move: one cause and its consequences.

#### Scenario: One given at a time
- **GIVEN** the starting queue of a grid whose first given is 1.2 fixed with 8, in move mode
- **WHEN** the first cause is taken
- **THEN** the wave carries only "remove 8 in row 1, column 2 and block 1, except 1.2"

#### Scenario: The causes of a move go to the back of their kind
- **GIVEN** in move mode the queue holds 1.4 then 1.7 (fixed givens), and the move of 1.2 makes 1.1 and 2.3 lose a candidate, each keeping several
- **WHEN** that wave is closed
- **THEN** the queue holds 1.4, 1.7, 1.1, 2.3, and the next wave is the move of 1.4

#### Scenario: A placement is taken before a waiting removal
- **GIVEN** in move mode the queue holds 1.1 {1, 3, 6, 9} and 2.3 {4, 6, 9}, and the move of 1.1 makes 6.3 fall to one candidate, 5
- **WHEN** that wave is closed
- **THEN** the next wave is the move of 6.3: "6.3: fix 5" with the removals of the 5

### Requirement: Calm is an empty queue
A branch's waves SHALL end with "calm" when the queue of causes is empty and the grid is neither solved nor invalid. While causes are waiting, the waves SHALL go on.

#### Scenario: Nothing left to take
- **GIVEN** the last causes taken gave no order, the queue is empty, and cells 5.5 {3, 7} and 2.3 {1, 4, 6} are not fixed
- **WHEN** the receiver looks for the next causes
- **THEN** the branch's waves end with "calm"

#### Scenario: Waiting causes keep the waves going
- **GIVEN** in move mode the last move changed no cell, and 7.7 is still waiting in the queue
- **WHEN** the receiver looks for the next causes
- **THEN** the waves do not end, and 7.7 is taken

### Requirement: The starting queue holds the givens, then every other cell
When a solve starts, the given cells SHALL be fixed with their values, and the starting queue SHALL hold one cause per given, in the cells' order, followed by every other cell, in the cells' order. When an attempt starts, its queue SHALL start empty, and its first wave's changes SHALL fill it.

#### Scenario: The start of the hard grid
- **GIVEN** the hard grid, whose first givens in the cells' order are 1.2 = 8, 1.4 = 2 and 1.7 = 4
- **WHEN** the solve starts
- **THEN** 1.2, 1.4 and 1.7 are fixed, and the queue starts with 1.2, 1.4, 1.7, … for the 27 givens, then 1.1, 1.3, 1.5, … for the other cells

#### Scenario: A problem with no given
- **GIVEN** three cells A {1, 2}, B {1, 2} and C {1, 2, 3}, one rule "A, B and C hold each of the values {1, 2, 3} exactly once", and no given
- **WHEN** the solve starts, in either mode
- **THEN** the starting queue holds A, B, C, and C is fixed with 3 by the waves, before any attempt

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
