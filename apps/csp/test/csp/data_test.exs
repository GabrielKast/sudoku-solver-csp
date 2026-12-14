defmodule CSP.DataTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Order, Store}

  test "an order aimed at groups, with an exception" do
    order = Order.remove([7], [{:row, 3}, {:column, 4}, {:block, 2}], [{:cell, 3, 4}])
    assert order.action == :remove
    assert order.values == MapSet.new([7])
    assert order.target == {:groups, [{:row, 3}, {:column, 4}, {:block, 2}], [{:cell, 3, 4}]}
  end

  test "an order aimed at one cell" do
    order = Order.keep_only({:cell, 3, 2}, [7])
    assert order.action == :keep_only
    assert order.values == MapSet.new([7])
    assert order.target == {:cell, {:cell, 3, 2}}
  end

  test "cell states: several candidates, one left, fixed, empty" do
    open = CellState.new([1, 2])
    refute CellState.fixed?(open)
    assert open.candidates == MapSet.new([1, 2])

    one_left = CellState.new([3])
    assert CellState.one_left?(one_left)
    refute CellState.fixed?(one_left)
    refute CellState.one_left?(CellState.fixed(3))
    assert CellState.fixed?(CellState.fixed(3)) and CellState.fixed(3).value == 3

    empty = CellState.new([])
    refute CellState.fixed?(empty)
    assert CellState.empty?(empty)
  end

  test "a grid of A, B, C with the cells that changed" do
    store =
      Store.new(
        %{"A" => CellState.new([1, 2]), "B" => CellState.new([1, 2]), "C" => CellState.fixed(3)},
        ["C"]
      )

    assert Store.cell(store, "A") == CellState.new([1, 2])
    assert Store.cell(store, "C").value == 3
    assert Store.changed?(store, "C")
    refute Store.changed?(store, "A")
  end
end
