defmodule Sudoku.CalmTest do
  @moduledoc """
  Checks the deduction of design D21 (change add-move-propagation-mode,
  task 4.1): at calm the queue of causes is empty, so no cell is left with
  one candidate without being fixed, and the copies the tree takes for its
  attempts hold only cells with several candidates and fixed cells.

  A branch reached calm when an attempt was started from it; its calm grid
  is the last grid it sent to the observer (the copy is not sent).
  """

  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.CellState

  @moduletag timeout: 120_000

  @grids [
    hard: "080200400570000100002300000820090005000715000700020041000006700003000018007009050",
    diabolical:
      "083020090000800100029300008000098700070000060006740000300006980002005000010030540"
  ]

  defp collect(acc) do
    receive do
      {:branch_started, r, label, _} -> collect(Map.put(acc, r, {label, nil}))
      {:grid, r, wave, grid} -> collect(Map.update!(acc, r, fn {l, _} -> {l, {wave, grid}} end))
      {:causes_taken, _, _, _} -> collect(acc)
    after
      0 -> Map.values(acc)
    end
  end

  for {name, puzzle} <- @grids do
    test "#{name}: every calm grid holds only cells with several candidates and fixed cells", %{
      propagation: propagation
    } do
      {:solution, _, counters} =
        Sudoku.solve(unquote(puzzle), observer: self(), propagation: propagation)

      branches = collect(%{})
      parents = MapSet.new(for {label, _} <- branches, label.parent != nil, do: label.parent)
      calm = for {label, {_, grid}} <- branches, label.branch in parents, do: grid

      assert counters.attempts > 0
      assert calm != []

      for grid <- calm, {cell, state} <- grid.cells do
        refute CellState.one_left?(state), "#{inspect(cell)} is left with one candidate at calm"
        assert CellState.fixed?(state) or MapSet.size(state.candidates) > 1
      end
    end
  end
end
