defmodule CSP.CellStateTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Order}

  # The target of an order is not read by apply_orders/2; any cell name will do.
  defp remove(values), do: Order.to_cell(:any, :remove, values)
  defp keep_only(values), do: Order.keep_only(:any, values)
  defp fix(value), do: Order.fix(:any, value)

  test "3.8 {4, 7} minus 7 has one candidate left, 4, and is not fixed" do
    state = CellState.apply_orders(CellState.new([4, 7]), [remove([7])])
    assert state.candidates == MapSet.new([4])
    assert CellState.one_left?(state)
    refute CellState.fixed?(state)
  end

  test "2.5 {6} minus 6 has no candidate left and is not fixed" do
    state = CellState.apply_orders(CellState.new([6]), [remove([6])])
    assert CellState.empty?(state)
    refute CellState.fixed?(state)
  end

  test "4.4 {1, 2, 5, 6} minus {1, 6} is {2, 5}" do
    state = CellState.apply_orders(CellState.new([1, 2, 5, 6]), [remove([1, 6])])
    assert state == CellState.new([2, 5])
    refute CellState.fixed?(state)
  end

  test "3.2 {1, 7} keep only {7} has one candidate left, 7, and is not fixed" do
    state = CellState.apply_orders(CellState.new([1, 7]), [keep_only([7])])
    assert state == CellState.new([7])
    refute CellState.fixed?(state)
  end

  test "3.2 {1, 4} keep only {7} has no candidate left" do
    assert CellState.empty?(CellState.apply_orders(CellState.new([1, 4]), [keep_only([7])]))
  end

  test "5.5 {2, 3, 7} with two orders in the same wave has one candidate left, 3, in either order" do
    orders = [remove([7]), remove([2])]
    assert CellState.apply_orders(CellState.new([2, 3, 7]), orders) == CellState.new([3])

    assert CellState.apply_orders(CellState.new([2, 3, 7]), Enum.reverse(orders)) ==
             CellState.new([3])
  end

  test "6.3 with one candidate left, 5, receives fix 5 and is fixed with 5" do
    assert CellState.apply_orders(CellState.new([5]), [fix(5)]) == CellState.fixed(5)
  end

  test "6.3 {2, 9} receives fix 5: not fixed, no candidate left" do
    state = CellState.apply_orders(CellState.new([2, 9]), [fix(5)])
    assert CellState.empty?(state)
    refute CellState.fixed?(state)
  end

  test "4.1 with one candidate left, 5, receives fix 5 and remove 5 in one wave: not fixed, no candidate left" do
    for orders <- [[fix(5), remove([5])], [remove([5]), fix(5)]] do
      state = CellState.apply_orders(CellState.new([5]), orders)
      assert CellState.empty?(state)
      refute CellState.fixed?(state)
    end
  end

  test "a fixed cell stays fixed when other candidates are removed around it" do
    assert CellState.apply_orders(CellState.fixed(8), [remove([3])]) == CellState.fixed(8)
  end

  test "no order leaves the state as it is" do
    assert CellState.apply_orders(CellState.new([4, 7]), []) == CellState.new([4, 7])
  end
end
