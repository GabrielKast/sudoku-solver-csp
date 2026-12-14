defmodule CSP.CausesTest do
  @moduledoc """
  The queue of causes (spec propagation-modes, "The cells that changed in a
  wave become causes in a queue"; design D17). Cells are named as in the
  spec ("1.5"); the queue knows nothing about Sudoku.
  """

  use ExUnit.Case, async: true

  alias CSP.{Causes, CellState, Store}

  defp grid(cells), do: Store.new(Map.new(cells, fn {n, c} -> {n, CellState.new(c)} end), [])

  defp queue(cells, grid), do: Causes.add(Causes.new(), cells, grid)

  test "Two cells changed: they go at the end, in the order given" do
    grid = grid([{"1.5", [2, 6, 9]}, {"3.8", [1, 4]}, {"6.8", [2, 5, 7]}])
    causes = ["1.5"] |> queue(grid) |> Causes.add(["3.8", "6.8"], grid)

    assert Causes.to_list(causes) == ["1.5", "3.8", "6.8"]
  end

  test "A placement goes before the other causes" do
    grid = grid([{"1.5", [2, 6, 9]}, {"3.8", [1, 4]}, {"6.3", [5]}])
    causes = ["1.5", "3.8"] |> queue(grid) |> Causes.add(["6.3"], grid)

    assert Causes.to_list(causes) == ["6.3", "1.5", "3.8"]
  end

  test "A cell already waiting is not added twice, keeps its place, and is read when taken" do
    before = grid([{"3.8", [1, 4, 7]}, {"1.5", [2, 6, 9]}])
    later = grid([{"3.8", [1, 4]}, {"1.5", [2, 6, 9]}])
    causes = ["3.8", "1.5"] |> queue(before) |> Causes.add(["3.8"], later)

    assert Causes.to_list(causes) == ["3.8", "1.5"]
    # A cause is only a name: its newest state is whatever the grid holds.
    assert {["3.8"], _} = Causes.take_first(causes)
    assert Store.cell(later, "3.8").candidates == MapSet.new([1, 4])
  end

  test "A waiting cell that becomes a placement moves forward" do
    before = grid([{"6.3", [5]}, {"1.5", [2, 6, 9]}, {"3.8", [1, 4]}])
    later = grid([{"6.3", [5]}, {"1.5", [2, 6, 9]}, {"3.8", [4]}])
    causes = ["6.3", "1.5", "3.8"] |> queue(before) |> Causes.add(["3.8"], later)

    assert Causes.to_list(causes) == ["6.3", "3.8", "1.5"]
  end

  test "take all: every cause in order, and the queue is empty" do
    grid = grid([{"1.5", [2, 6, 9]}, {"6.3", [5]}])
    {taken, rest} = ["1.5", "6.3"] |> queue(grid) |> Causes.take_all()

    assert taken == ["6.3", "1.5"]
    assert Causes.empty?(rest)
  end

  test "take the first: one cause, the rest keeps waiting" do
    grid = grid([{"1.5", [2, 6, 9]}, {"3.8", [1, 4]}, {"6.3", [5]}])
    causes = queue(["1.5", "3.8", "6.3"], grid)

    assert {["6.3"], causes} = Causes.take_first(causes)
    assert {["1.5"], causes} = Causes.take_first(causes)
    assert {["3.8"], causes} = Causes.take_first(causes)
    assert {[], ^causes} = Causes.take_first(causes)
    assert Causes.empty?(causes)
  end
end
