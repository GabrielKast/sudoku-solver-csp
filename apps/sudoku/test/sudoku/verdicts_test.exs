defmodule Sudoku.VerdictsTest do
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.CellState
  alias Sudoku.TestGrids

  test "invalid: 2.5 is not solved and has no candidate left" do
    result = run(store(%{{:cell, 2, 5} => CellState.new([])}, [{:cell, 2, 5}]))
    assert result.verdict == :invalid
    assert result.orders == []
  end

  test "invalid: 4.1 and 4.6 both solved with 5 during the same wave" do
    states = %{{:cell, 4, 1} => CellState.solved(5), {:cell, 4, 6} => CellState.solved(5)}
    assert run(store(states, [{:cell, 4, 1}, {:cell, 4, 6}])).verdict == :invalid
  end

  test "invalid: in block 5 no cell is solved with 8 and no cell still has the 8" do
    block5 = for r <- 4..6, c <- 4..6, do: {:cell, r, c}
    states = Map.new(block5, &{&1, CellState.new([1, 2, 3, 4, 5, 6, 7, 9])})
    assert run(store(states, [{:cell, 5, 5}])).verdict == :invalid
  end

  test "solved: every cell is solved and no group holds a value twice" do
    [grid1 | _] = TestGrids.load("norvig.txt")

    states =
      Sudoku.cells()
      |> Enum.zip(String.graphemes(grid1.solution))
      |> Map.new(fn {cell, digit} -> {cell, CellState.solved(String.to_integer(digit))} end)

    result = run(store(states, Sudoku.cells()))
    assert result.verdict == :solved
    assert result.orders == []
  end

  test "calm: no rule gives any new order, and some cells are not solved" do
    result = run(store(%{}, [{:cell, 1, 1}]))
    assert result.verdict == :calm
    assert result.orders == []
  end
end
