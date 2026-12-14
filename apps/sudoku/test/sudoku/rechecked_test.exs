defmodule Sudoku.RecheckedTest do
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.CellState
  alias Sudoku.{TestGrids, Text}

  test "3.8 and 6.8 changed -> row 3, row 6, column 8, block 3, block 6, and no other group" do
    result = run(store(%{}, [{:cell, 3, 8}, {:cell, 6, 8}]))

    assert Enum.sort(result.rechecked) ==
             Enum.sort([{:row, 3}, {:row, 6}, {:column, 8}, {:block, 3}, {:block, 6}])
  end

  # Spec wave-propagation, "The interpreter works from the causes it is given"
  # (change add-move-propagation-mode, task 1.3). 3.8 is fixed with 4 and 6.8
  # with 2; both changed in the last wave.
  @two_changed %{{:cell, 3, 8} => CellState.solved(4), {:cell, 6, 8} => CellState.solved(2)}
  @five_groups Enum.sort([{:row, 3}, {:row, 6}, {:column, 8}, {:block, 3}, {:block, 6}])

  test "two cells changed, both causes -> deduces from both, checks the five groups" do
    store = store(@two_changed, [{:cell, 3, 8}, {:cell, 6, 8}])
    result = CSP.Interpreter.run(store, [{:cell, 3, 8}, {:cell, 6, 8}], rules(), index())

    assert result.rechecked == @five_groups

    assert result.orders == [
             CSP.Order.remove([4], [{:row, 3}, {:column, 8}, {:block, 3}], [{:cell, 3, 8}]),
             CSP.Order.remove([2], [{:row, 6}, {:column, 8}, {:block, 6}], [{:cell, 6, 8}])
           ]

    # Same as today's run/3, whose causes are the cells that changed.
    assert result == run(store)
  end

  test "two cells changed, move mode: only 3.8 taken -> deduces from 3.8 only, checks the five groups" do
    store = store(@two_changed, [{:cell, 3, 8}, {:cell, 6, 8}])
    result = CSP.Interpreter.run(store, [{:cell, 3, 8}], rules(), index())

    assert result.rechecked == @five_groups

    assert result.orders == [
             CSP.Order.remove([4], [{:row, 3}, {:column, 8}, {:block, 3}], [{:cell, 3, 8}])
           ]
  end

  test "a cause outside the changed cells: only place in its groups, no check there" do
    # In row 6 the 7 is only possible in 6.1; row 6 is a group of the cause
    # 6.8, which did not change in the last wave (only 3.8 did).
    no_seven = for c <- 2..9, do: {{:cell, 6, c}, CellState.new(Enum.to_list(1..6) ++ [8, 9])}
    store = store(no_seven, [{:cell, 3, 8}])
    result = CSP.Interpreter.run(store, [{:cell, 6, 8}], rules(), index())

    assert result.rechecked == Enum.sort([{:row, 3}, {:column, 8}, {:block, 3}])
    assert CSP.Order.keep_only({:cell, 6, 1}, [7]) in result.orders
  end

  test "first wave (every cell counted as changed) -> all 27 groups" do
    {:ok, model} = Text.read(hd(TestGrids.load("norvig.txt")).puzzle)
    result = run(store(%{}, CSP.Model.cells(model)))
    assert length(result.rechecked) == 27
  end

  test "a group that was not re-checked is not looked at" do
    # Row 9 holds two 5s, but none of its cells changed: only 3.8's groups are re-checked.
    states = %{{:cell, 9, 1} => CellState.solved(5), {:cell, 9, 2} => CellState.solved(5)}
    result = run(store(states, [{:cell, 3, 8}]))
    refute {:row, 9} in result.rechecked
    refute result.verdict == :invalid
  end
end
