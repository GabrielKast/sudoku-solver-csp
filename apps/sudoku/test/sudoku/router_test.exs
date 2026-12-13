defmodule Sudoku.RouterTest do
  use ExUnit.Case, async: true

  alias CSP.{Index, LabelledOrder, Order, Router}

  defp index, do: Index.build(Sudoku.model())

  test "remove {7} in row 3, column 4 and block 2, except 3.4 -> the 20 cells other than 3.4" do
    order = Order.remove([7], [{:row, 3}, {:column, 4}, {:block, 2}], [{:cell, 3, 4}])

    assert [%LabelledOrder{order: ^order, recipients: recipients}] =
             Router.label([order], index())

    assert length(recipients) == 20
    assert Enum.sort(recipients) == Enum.sort(Index.seen_by(index(), {:cell, 3, 4}))
    refute {:cell, 3, 4} in recipients
  end

  test "3.2: keep only {7} -> 3.2 alone" do
    order = Order.keep_only({:cell, 3, 2}, [7])

    assert Router.label([order], index()) == [
             %LabelledOrder{order: order, recipients: [{:cell, 3, 2}]}
           ]
  end

  test "the router's inputs contain no grid: 3.6, solved with 2 elsewhere, is still a recipient" do
    # Router.label/2 takes only the orders and the index; there is no grid to give it.
    assert Router.__info__(:functions) |> Keyword.get_values(:label) == [2]
    order = Order.remove([7], [{:row, 3}, {:column, 4}, {:block, 2}], [{:cell, 3, 4}])
    [%LabelledOrder{recipients: recipients}] = Router.label([order], index())
    assert {:cell, 3, 6} in recipients
  end
end
