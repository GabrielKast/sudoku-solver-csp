defmodule CSP.SolverTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.{Model, Rule, Solver}

  test "A, B, C each {1, 2}, one rule no value twice -> no solution, through the same parts as Sudoku",
       %{
         propagation: propagation
       } do
    model =
      Model.new([{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2]}], %{}, [
        Rule.new("A B C", :all_different, ["A", "B", "C"])
      ])

    assert {:no_solution, counters} = Solver.solve(model, propagation: propagation)
    assert counters.attempts == 2
    assert counters.dropped == 3
  end

  test "A, B, C {1, 2}, {1, 2}, {1, 2, 3}, exactly once {1, 2, 3} -> a solution", %{
    propagation: propagation
  } do
    model =
      Model.new([{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2, 3]}], %{}, [
        Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])
      ])

    assert {:solution, grid, _counters} = Solver.solve(model, propagation: propagation)
    assert Enum.sort(for c <- ["A", "B", "C"], do: CSP.Store.cell(grid, c).value) == [1, 2, 3]
  end

  test "a malformed model -> model error, nothing started" do
    model = Model.new([{"A", [1, 2]}], %{"A" => 5}, [])
    assert Solver.solve(model, observer: self()) == {:model_error, [{:value_not_allowed, "A", 5}]}
    refute_receive {:branch_started, _, _, _}, 100
  end
end
