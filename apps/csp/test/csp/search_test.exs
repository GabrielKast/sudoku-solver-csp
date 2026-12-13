defmodule CSP.SearchTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Index, Model, Order, Rule, Search, Store}

  test "A, B, C each {1, 2}, no value twice: A tried with 1 and 2, both invalid -> no solution" do
    rule = Rule.new("A B C", :all_different, ["A", "B", "C"])
    model = Model.new([{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2]}], %{}, [rule])
    calm = Store.new(Map.new(["A", "B", "C"], &{&1, CellState.new([1, 2])}), [])

    {nb, _} = Search.start(Model.cells(model), Index.build(model))
    {nb, actions} = Search.report(nb, 0, {:calm, calm, 1})
    assert actions == [{:start, 1, 0, [Order.keep_only("A", [1])]}]

    {nb, actions} = Search.report(nb, 1, {:invalid, 2})
    assert actions == [{:stop, 1}, {:start, 2, 0, [Order.keep_only("A", [2])]}]

    {_nb, actions} = Search.report(nb, 2, {:invalid, 2})
    assert [{:stop, 2}, {:stop, 0}, {:answer, {:no_solution, counters}}] = actions
    assert counters.attempts == 2
  end
end
