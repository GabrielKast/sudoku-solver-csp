defmodule Sudoku.CompareRulesTest do
  use ExUnit.Case, async: true

  alias CSP.Heuristic.{FewestThenMostSolvedSeen, FewestThenMostUnsolvedSeen}
  alias Sudoku.TestGrids

  @moduletag timeout: 600_000

  defp kind(answer), do: elem(answer, 0)

  test "both choice rules give the same kind of final answer on every grid, with no budget" do
    for entry <- TestGrids.all() do
      yours = Sudoku.solve(entry.puzzle, heuristic: FewestThenMostSolvedSeen)
      classic = Sudoku.solve(entry.puzzle, heuristic: FewestThenMostUnsolvedSeen)
      assert kind(yours) == kind(classic), "#{entry.file}:#{entry.line}"
    end
  end
end
