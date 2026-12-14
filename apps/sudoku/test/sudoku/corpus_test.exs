defmodule Sudoku.CorpusTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias Sudoku.{Checker, TestGrids}

  @moduletag timeout: 600_000

  defp to_line(grid) do
    Enum.map_join(Sudoku.cells(), fn cell ->
      Integer.to_string(CSP.Store.cell(grid, cell).value)
    end)
  end

  test "every grid of the set gives its expected answer, and every solution passes the checker",
       %{propagation: propagation} do
    results =
      TestGrids.all()
      |> Task.async_stream(&{&1, Sudoku.solve(&1.puzzle, propagation: propagation)},
        timeout: :infinity,
        ordered: true
      )
      |> Enum.map(fn {:ok, result} -> result end)

    for {entry, answer} <- results do
      where = "#{entry.file}:#{entry.line}"

      case entry.expected do
        :solution ->
          assert {:solution, grid, _counters} = answer, where
          line = to_line(grid)
          assert Checker.check(entry.puzzle, line) == :ok, where
          if entry.solution, do: assert(line == entry.solution, where)

        :no_solution ->
          assert {:no_solution, _} = answer, where

        :model_error ->
          assert {:model_error, _} = answer, where
      end
    end

    assert length(results) == 84
  end
end
