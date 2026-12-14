defmodule Sudoku.MovesTest do
  @moduledoc """
  The interpreter's move for one cause (change add-move-propagation-mode,
  tasks 2.3 to 2.5; spec wave-propagation "Fixing a cell left with one
  candidate", "Elimination from a fixed cell", "Only place"). Every cell not
  named is open with 1 to 9.
  """

  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.{CellState, Interpreter, Order}

  defp move(states, causes), do: Interpreter.run(store(states, causes), causes, rules(), index())

  defp without(cells, value),
    do: Map.new(cells, &{&1, CellState.new(Enum.reject(1..9, fn v -> v == value end))})

  defp row(r), do: for(c <- 1..9, do: {:cell, r, c})
  defp column(c), do: for(r <- 1..9, do: {:cell, r, c})
  defp block1, do: for(r <- 1..3, c <- 1..3, do: {:cell, r, c})

  describe "fixing a cell left with one candidate" do
    test "6.3 fell to 5 -> fix 5 + remove 5 in row 6, column 3 and block 4, except 6.3" do
      result = move(%{{:cell, 6, 3} => CellState.new([5])}, [{:cell, 6, 3}])

      assert result.orders == [
               Order.fix({:cell, 6, 3}, 5),
               Order.remove([5], [{:row, 6}, {:column, 3}, {:block, 4}], [{:cell, 6, 3}])
             ]
    end

    test "3.2 with one candidate left, 7, nothing around it -> fix 7 alone" do
      states =
        (row(3) ++ column(2) ++ block1())
        |> without(7)
        |> Map.put({:cell, 3, 2}, CellState.new([7]))

      assert move(states, [{:cell, 3, 2}]).orders == [Order.fix({:cell, 3, 2}, 7)]
    end
  end

  describe "elimination from a fixed cell" do
    test "3.4 just fixed with 7 -> remove 7 in row 3, column 4 and block 2, except 3.4" do
      result = move(%{{:cell, 3, 4} => CellState.fixed(7)}, [{:cell, 3, 4}])

      assert result.orders == [
               Order.remove([7], [{:row, 3}, {:column, 4}, {:block, 2}], [{:cell, 3, 4}])
             ]
    end

    test "1.1 fixed with 3, no other 3 in block 1 -> remove 3 in row 1 and column 1 only" do
      states = block1() |> without(3) |> Map.put({:cell, 1, 1}, CellState.fixed(3))

      assert move(states, [{:cell, 1, 1}]).orders == [
               Order.remove([3], [{:row, 1}, {:column, 1}], [{:cell, 1, 1}])
             ]
    end

    test "3.4 fixed with 7, no other 7 in its groups -> no order" do
      states =
        (row(3) ++ column(4) ++ for(r <- 1..3, c <- 4..6, do: {:cell, r, c}))
        |> without(7)
        |> Map.put({:cell, 3, 4}, CellState.fixed(7))

      result = move(states, [{:cell, 3, 4}])
      assert result.orders == []
      assert result.verdict == :calm
    end

    test "3.4 fixed with 7 earlier, not a cause -> no order because of it" do
      states = %{{:cell, 3, 4} => CellState.fixed(7)}
      result = Interpreter.run(store(states, [{:cell, 9, 9}]), [{:cell, 9, 9}], rules(), index())
      assert result.orders == []
    end
  end

  describe "only place" do
    test "block 1's 3 only in 1.1 -> keep only {3} with the removals of the 3 in row 1 and column 1" do
      states =
        block1()
        |> without(3)
        |> Map.put({:cell, 1, 1}, CellState.new([1, 3, 6, 9]))
        |> Map.put({:cell, 2, 2}, CellState.new([1, 2, 4]))

      orders = move(states, [{:cell, 2, 2}]).orders

      assert Order.keep_only({:cell, 1, 1}, [3]) in orders
      assert Order.remove([3], [{:row, 1}, {:column, 1}], [{:cell, 1, 1}]) in orders
    end
  end
end
