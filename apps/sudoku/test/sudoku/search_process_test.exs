defmodule Sudoku.SearchProcessTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.{Heuristic, Index, Model, Order, Receiver, Search, Store}
  alias Sudoku.{TestGrids, Text}

  setup do
    Process.flag(:trap_exit, true)
    :ok
  end

  defp model(puzzle) do
    {:ok, model} = Text.read(puzzle)
    model
  end

  defp every_rule_holds?(grid, model) do
    Enum.all?(Model.rules(model), fn rule ->
      Enum.sort(for c <- rule.cells, do: Store.cell(grid, c).value) == Enum.sort(rule.values)
    end)
  end

  test "an attempt works on a copy and leaves its parent untouched", %{propagation: propagation} do
    [_, grid2] = TestGrids.load("norvig.txt")
    model = model(grid2.puzzle)
    index = Index.build(model)
    opts = [rules: Model.rules(model), index: index, propagation: propagation]

    {:ok, parent} = Receiver.start_link(Model.starting_states(model), opts)
    assert_receive {:outcome, ^parent, :calm, calm, _}, 5_000

    # Copy the parent's cells by asking them again, as the tree does.
    ref = Receiver.request_states(parent)
    assert_receive {:states, ^ref, states}, 5_000
    assert Enum.all?(states, fn {cell, s} -> Store.cell(calm, cell) == s end)

    cell = Heuristic.choose(calm, index, Model.cells(model))
    value = Enum.min(Store.cell(calm, cell).candidates)

    {:ok, child} =
      Receiver.start_link(
        states,
        opts ++ [first_orders: [Order.keep_only(cell, [value])], first_wave: :changes]
      )

    assert_receive {:outcome, ^child, _verdict, child_grid, _}, 5_000
    # The child's waves changed its own cells...
    refute child_grid == calm
    Receiver.stop(child)

    # ...and the parent's cells are still those of its calm grid.
    ref = Receiver.request_states(parent)
    assert_receive {:states, ^ref, after_child}, 5_000
    assert after_child == states
  end

  test "the harder grid (Norvig's grid2) -> solution, and every rule holds on the returned grid",
       %{propagation: propagation} do
    [_, grid2] = TestGrids.load("norvig.txt")
    model = model(grid2.puzzle)

    {:ok, tree} =
      Search.start_link(Model.starting_states(model), Model.rules(model), Index.build(model),
        propagation: propagation
      )

    assert_receive {:search_answer, ^tree, {:solution, grid, counters}}, 30_000
    assert every_rule_holds?(grid, model)

    assert Enum.all?(Model.starting_values(model), fn {cell, v} ->
             Store.cell(grid, cell).value == v
           end)

    assert counters.attempts > 0
  end
end
