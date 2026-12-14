defmodule Sudoku.CompareRulesTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.Heuristic.{FewestThenMostSolvedSeen, FewestThenMostUnsolvedSeen}
  alias Sudoku.TestGrids

  @moduletag timeout: 600_000

  defp kind(answer), do: elem(answer, 0)

  test "both choice rules give the same kind of final answer on every grid, with no budget", %{
    propagation: propagation
  } do
    for entry <- TestGrids.all() do
      yours =
        Sudoku.solve(entry.puzzle, heuristic: FewestThenMostSolvedSeen, propagation: propagation)

      classic =
        Sudoku.solve(entry.puzzle,
          heuristic: FewestThenMostUnsolvedSeen,
          propagation: propagation
        )

      assert kind(yours) == kind(classic), "#{entry.file}:#{entry.line}"
    end
  end
end
