defmodule CSP.RouterTest do
  use ExUnit.Case, async: true

  alias CSP.{Index, LabelledOrder, Model, Order, Router, Rule}

  test "on A, B, C, with no Sudoku: remove {1} in \"A B C\" except A -> B and C" do
    model =
      Model.new([{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2, 3]}], %{}, [
        Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])
      ])

    order = Order.remove([1], ["A B C"], ["A"])

    assert Router.label([order], Index.build(model)) == [
             %LabelledOrder{order: order, recipients: ["B", "C"]}
           ]
  end
end
