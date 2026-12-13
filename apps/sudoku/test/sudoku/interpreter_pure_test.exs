defmodule Sudoku.InterpreterPureTest do
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.{CellState, Model}
  alias Sudoku.{TestGrids, Text}

  test "same grid, same changed cells, same rules, run twice -> same result" do
    {:ok, model} = Text.read(hd(TestGrids.load("norvig.txt")).puzzle)

    states =
      Map.new(Model.starting_values(model), fn {cell, value} ->
        {cell, CellState.solved(value)}
      end)

    grid = store(states, Model.cells(model))
    first = run(grid)
    assert first.verdict == :orders
    assert run(grid) == first
  end
end
