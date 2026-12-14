defmodule Sudoku.SearchLimitTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.{Index, Model, Search}
  alias Sudoku.{TestGrids, Text}

  setup %{propagation: propagation} do
    Process.flag(:trap_exit, true)
    [_, grid2] = TestGrids.load("norvig.txt")
    {:ok, model} = Text.read(grid2.puzzle)
    %{model: model, opts: [propagation: propagation]}
  end

  defp solve(model, opts) do
    {:ok, tree} =
      Search.start_link(
        Model.starting_states(model),
        Model.rules(model),
        Index.build(model),
        opts
      )

    assert_receive {:search_answer, ^tree, answer}, 30_000
    answer
  end

  test "the harder grid with a budget smaller than the attempts it needs -> limit reached", %{
    model: model,
    opts: opts
  } do
    {:solution, _, needed} = solve(model, opts)
    assert needed.attempts > 1
    budget = needed.attempts - 1

    assert {:limit_reached, counters} = solve(model, [budget: budget] ++ opts)
    assert counters.attempts == budget
  end

  test "same grid, same budget, twice -> same answer and same counters", %{
    model: model,
    opts: opts
  } do
    first = solve(model, [budget: 3] ++ opts)
    assert {:limit_reached, _} = first
    assert solve(model, [budget: 3] ++ opts) == first
  end
end
