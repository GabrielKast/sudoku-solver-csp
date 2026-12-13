defmodule Sudoku.SolveTest do
  use ExUnit.Case, async: true

  alias Sudoku.TestGrids

  test "the malformed grid -> model error, and no cell created" do
    [_, malformed] = TestGrids.load("derived.txt")

    assert {:model_error, [{:unreadable, {:length, 80}}]} =
             Sudoku.solve(malformed.puzzle, observer: self())

    refute_receive {:branch_started, _, _, _}, 100
  end

  test "the grid with two 5s in row 4 -> no solution" do
    [two_fives, _] = TestGrids.load("derived.txt")
    assert {:no_solution, counters} = Sudoku.solve(two_fives.puzzle)
    assert counters.attempts == 0
  end

  test "a model with a rule naming cell 10.3 -> model error, and no cell created" do
    model = Sudoku.model()

    rules =
      Enum.map(model.rules, fn
        %{name: {:row, 3}} = rule -> %{rule | cells: rule.cells ++ [{:cell, 10, 3}]}
        rule -> rule
      end)

    assert {:model_error, problems} = CSP.Solver.solve(%{model | rules: rules}, observer: self())
    assert {:unknown_cell, {:row, 3}, {:cell, 10, 3}} in problems
    refute_receive {:branch_started, _, _, _}, 100
  end

  test "an easy grid that the waves solve on their own -> solution after zero attempts" do
    [grid1 | _] = TestGrids.load("norvig.txt")
    assert {:solution, _grid, counters} = Sudoku.solve(grid1.puzzle)
    assert counters.attempts == 0
  end
end
