defmodule Sudoku.HeuristicTest do
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.{CellState, Heuristic, Index}

  # Every cell open with {1, ..., 9} unless given; `solved` cells solved with 1
  # (validity does not matter to the choice rule).
  defp grid(open, solved) do
    store(Map.merge(open, Map.new(solved, &{&1, CellState.solved(1)})))
  end

  # `n` cells seen by `a` but not by `b` (nor `b` itself).
  defp seen_only_by(a, b, n) do
    seen_b = Index.seen_by(index(), b)
    index() |> Index.seen_by(a) |> Enum.reject(&(&1 == b or &1 in seen_b)) |> Enum.take(n)
  end

  defp choose(rule \\ Heuristic.default(), grid),
    do: Heuristic.choose(rule, grid, index(), Sudoku.cells())

  test "fewest candidates: 5.5 {3, 7} over 2.3 {1, 4, 6}" do
    grid =
      grid(
        %{{:cell, 2, 3} => CellState.new([1, 4, 6]), {:cell, 5, 5} => CellState.new([3, 7])},
        []
      )

    assert choose(grid) == {:cell, 5, 5}
  end

  defp tie_grid do
    a = {:cell, 4, 4}
    b = {:cell, 7, 2}
    solved = seen_only_by(a, b, 15) ++ seen_only_by(b, a, 9)
    grid = grid(%{a => CellState.new([3, 8]), b => CellState.new([3, 8])}, solved)
    assert length(Enum.filter(Index.seen_by(index(), a), &(&1 in solved))) == 15
    assert length(Enum.filter(Index.seen_by(index(), b), &(&1 in solved))) == 9
    grid
  end

  test "tie on candidates: 4.4 (15 solved seen) over 7.2 (9 solved seen)" do
    assert choose(tie_grid()) == {:cell, 4, 4}
  end

  test "tie on candidates and solved seen: 1.2 over 8.8, the first in the cells' order" do
    a = {:cell, 1, 2}
    b = {:cell, 8, 8}
    solved = seen_only_by(a, b, 12) ++ seen_only_by(b, a, 12)
    grid = grid(%{a => CellState.new([5, 9]), b => CellState.new([5, 9])}, solved)
    assert choose(grid) == {:cell, 1, 2}
  end

  test "the classic rule plugs in without changing any other code, and chooses differently" do
    assert choose(Heuristic.FewestThenMostUnsolvedSeen, tie_grid()) == {:cell, 7, 2}
  end

  test "every cell solved -> no cell to try" do
    grid = store(Map.new(Sudoku.cells(), &{&1, CellState.solved(1)}))
    assert choose(grid) == nil
  end
end
