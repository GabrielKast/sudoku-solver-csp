defmodule CSP.CellStateTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Order}

  # The target of an order is not read by apply_orders/2; any cell name will do.
  defp remove(values), do: Order.to_cell(:any, :remove, values)
  defp keep_only(values), do: Order.keep_only(:any, values)

  test "3.8 {4, 7} minus 7 is solved with 4" do
    assert CellState.apply_orders(CellState.new([4, 7]), [remove([7])]) == CellState.solved(4)
  end

  test "2.5 {6} minus 6 has no candidate left and is not solved" do
    state = CellState.apply_orders(CellState.new([6]), [remove([6])])
    assert CellState.empty?(state)
    refute CellState.solved?(state)
  end

  test "4.4 {1, 2, 5, 6} minus {1, 6} is {2, 5}" do
    state = CellState.apply_orders(CellState.new([1, 2, 5, 6]), [remove([1, 6])])
    assert state == CellState.new([2, 5])
    refute CellState.solved?(state)
  end

  test "3.2 {1, 7} keep only {7} is solved with 7" do
    assert CellState.apply_orders(CellState.new([1, 7]), [keep_only([7])]) == CellState.solved(7)
  end

  test "3.2 {1, 4} keep only {7} has no candidate left" do
    assert CellState.empty?(CellState.apply_orders(CellState.new([1, 4]), [keep_only([7])]))
  end

  test "5.5 {2, 3, 7} with two orders in the same wave is solved with 3, in either order" do
    orders = [remove([7]), remove([2])]
    assert CellState.apply_orders(CellState.new([2, 3, 7]), orders) == CellState.solved(3)

    assert CellState.apply_orders(CellState.new([2, 3, 7]), Enum.reverse(orders)) ==
             CellState.solved(3)
  end

  test "no order leaves the state as it is" do
    assert CellState.apply_orders(CellState.new([4, 7]), []) == CellState.new([4, 7])
  end
end
