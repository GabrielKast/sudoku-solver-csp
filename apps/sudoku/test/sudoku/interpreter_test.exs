defmodule Sudoku.InterpreterTest do
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.{CellState, Order}

  describe "elimination" do
    test "3.4 just solved with 7 gives remove {7} in row 3, column 4 and block 2, except 3.4" do
      result = run(store(%{{:cell, 3, 4} => CellState.fixed(7)}, [{:cell, 3, 4}]))
      assert result.verdict == :orders

      assert result.orders == [
               Order.remove([7], [{:row, 3}, {:column, 4}, {:block, 2}], [{:cell, 3, 4}])
             ]
    end

    test "3.4 solved in an earlier wave, which did not change, gives no order" do
      result = run(store(%{{:cell, 3, 4} => CellState.fixed(7)}, []))
      assert result.orders == []
    end
  end

  describe "only place" do
    test "the 7 of row 3 only in 3.2 {1, 7} and 3.8 {4, 7}; 3.8 loses the 7 -> 3.2: keep only {7}" do
      # Every other cell of row 3, column 2 and block 1 is open without the 7.
      no_seven = CellState.new([1, 2, 3, 4, 5, 6, 8, 9])

      others =
        for cell <-
              Enum.uniq(
                for(c <- 1..9, do: {:cell, 3, c}) ++
                  for(r <- 1..9, do: {:cell, r, 2}) ++
                  for(r <- 1..3, c <- 1..3, do: {:cell, r, c})
              ),
            into: %{},
            do: {cell, no_seven}

      # After the wave, 3.8 has lost the 7 and is fixed with 4.
      states =
        Map.merge(others, %{
          {:cell, 3, 2} => CellState.new([1, 7]),
          {:cell, 3, 8} => CellState.fixed(4)
        })

      result = run(store(states, [{:cell, 3, 8}]))

      assert Order.keep_only({:cell, 3, 2}, [7]) in result.orders

      # No "remove {7}" because of 3.2: no other cell of its groups has the 7.
      refute Enum.any?(result.orders, &(&1.action == :remove and &1.values == MapSet.new([7])))

      # The 4 of 3.8 is eliminated from its groups.
      assert Order.remove([4], [{:row, 3}, {:column, 8}, {:block, 3}], [{:cell, 3, 8}]) in result.orders
    end
  end
end
