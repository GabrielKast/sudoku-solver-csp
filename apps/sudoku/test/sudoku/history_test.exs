defmodule Sudoku.HistoryTest do
  use ExUnit.Case, async: true

  alias CSP.{History, Solver}
  alias Sudoku.{TestGrids, Text}

  setup do
    [_, grid2] = TestGrids.load("norvig.txt")
    {:ok, model} = Text.read(grid2.puzzle)
    %{model: model}
  end

  test "grids are recorded with their labels during a solve", %{model: model} do
    {:ok, history} = History.start_link()
    assert {:solution, _, counters} = Solver.solve(model, history: history)

    labels = History.branches(history)
    assert length(labels) == counters.attempts + 1
    assert %{branch: 0, parent: nil, tried: :start} = hd(labels)

    # Every branch's grids are numbered 1, 2, ... in order; branch 0 has as many
    # grids as its waves.
    for %{branch: b} <- labels do
      waves = for {w, _} <- History.grids(history, b), do: w
      assert waves == Enum.to_list(1..length(waves))
    end
  end

  test "same puzzle with and without the history -> same answer and same solution", %{
    model: model
  } do
    {:ok, history} = History.start_link()
    assert Solver.solve(model, history: history) == Solver.solve(model)
  end

  test "the history stopped halfway -> the solve still ends with the same answer", %{model: model} do
    Process.flag(:trap_exit, true)
    {:ok, history} = History.start_link()
    {:ok, tree} = Solver.start(model, history: history, observer: self())

    # Stop the history once the first attempt (branch 1) has started.
    assert_receive {:branch_started, _, %{branch: 1}, _}, 5_000
    GenServer.stop(history)

    assert_receive {:search_answer, ^tree, answer}, 30_000
    assert answer == Solver.solve(model)
  end

  test "candidates only shrink: every pair of successive grids of every branch", %{model: model} do
    {:ok, history} = History.start_link()
    assert {:solution, _, _} = Solver.solve(model, history: history)

    pairs =
      for %{branch: b} <- History.branches(history),
          [{_, before}, {_, next}] <- Enum.chunk_every(History.grids(history, b), 2, 1, :discard),
          do: {before, next}

    assert pairs != []

    for {before, next} <- pairs, {cell, old} <- before.cells do
      new = CSP.Store.cell(next, cell)
      assert MapSet.subset?(new.candidates, old.candidates)
      if old.value, do: assert(new.value == old.value)
    end
  end
end
