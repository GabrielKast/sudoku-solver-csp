defmodule Sudoku.RecheckedTest do
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.CellState
  alias Sudoku.{TestGrids, Text}

  test "3.8 and 6.8 changed -> row 3, row 6, column 8, block 3, block 6, and no other group" do
    result = run(store(%{}, [{:cell, 3, 8}, {:cell, 6, 8}]))

    assert Enum.sort(result.rechecked) ==
             Enum.sort([{:row, 3}, {:row, 6}, {:column, 8}, {:block, 3}, {:block, 6}])
  end

  test "first wave (every cell counted as changed) -> all 27 groups" do
    {:ok, model} = Text.read(hd(TestGrids.load("norvig.txt")).puzzle)
    result = run(store(%{}, CSP.Model.cells(model)))
    assert length(result.rechecked) == 27
  end

  test "a group that was not re-checked is not looked at" do
    # Row 9 holds two 5s, but none of its cells changed: only 3.8's groups are re-checked.
    states = %{{:cell, 9, 1} => CellState.solved(5), {:cell, 9, 2} => CellState.solved(5)}
    result = run(store(states, [{:cell, 3, 8}]))
    refute {:row, 9} in result.rechecked
    refute result.verdict == :invalid
  end
end
