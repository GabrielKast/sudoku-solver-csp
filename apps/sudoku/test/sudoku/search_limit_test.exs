defmodule Sudoku.SearchLimitTest do
  use ExUnit.Case, async: true

  alias CSP.{Index, Model, Search}
  alias Sudoku.{TestGrids, Text}

  setup do
    Process.flag(:trap_exit, true)
    [_, grid2] = TestGrids.load("norvig.txt")
    {:ok, model} = Text.read(grid2.puzzle)
    %{model: model}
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
    model: model
  } do
    {:solution, _, needed} = solve(model, [])
    assert needed.attempts > 1
    budget = needed.attempts - 1

    assert {:limit_reached, counters} = solve(model, budget: budget)
    assert counters.attempts == budget
  end

  test "same grid, same budget, twice -> same answer and same counters", %{model: model} do
    first = solve(model, budget: 3)
    assert {:limit_reached, _} = first
    assert solve(model, budget: 3) == first
  end
end
