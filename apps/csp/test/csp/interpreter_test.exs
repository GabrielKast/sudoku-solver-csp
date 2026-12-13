defmodule CSP.InterpreterTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Index, Interpreter, Model, Order, Rule, Store}

  defp run(rule, states, changed) do
    cells = Map.keys(states)
    model = Model.new(Enum.map(cells, &{&1, [1, 2, 3, 4]}), %{}, [rule])
    Interpreter.run(Store.new(states, changed), [rule], Index.build(model))
  end

  test "exactly_once: A {1, 2}, B {1, 2}, C {1, 2, 3} -> C: keep only {3}" do
    rule = Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])

    states = %{
      "A" => CellState.new([1, 2]),
      "B" => CellState.new([1, 2]),
      "C" => CellState.new([1, 2, 3])
    }

    assert run(rule, states, ["A", "B", "C"]).orders == [Order.keep_only("C", [3])]
  end

  test "no only place under \"no value twice\": A {1, 2}, B {1, 2}, C {1, 2, 3, 4}" do
    rule = Rule.new("A B C", :all_different, ["A", "B", "C"])

    states = %{
      "A" => CellState.new([1, 2]),
      "B" => CellState.new([1, 2]),
      "C" => CellState.new([1, 2, 3, 4])
    }

    assert run(rule, states, ["A", "B", "C"]).orders == []
  end

  test "elimination also works under \"no value twice\"" do
    rule = Rule.new("A B C", :all_different, ["A", "B", "C"])

    states = %{
      "A" => CellState.solved(1),
      "B" => CellState.new([1, 2]),
      "C" => CellState.new([1, 3])
    }

    assert run(rule, states, ["A"]).orders == [Order.remove([1], ["A B C"], ["A"])]
  end

  test "a calculation: A, B, C run twice gives the same answer, with no Sudoku code involved" do
    rule = Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])

    states = %{
      "A" => CellState.new([1, 2]),
      "B" => CellState.new([1, 2]),
      "C" => CellState.new([1, 2, 3])
    }

    first = run(rule, states, ["A", "B", "C"])
    assert first.verdict == :orders
    assert first.orders == [Order.keep_only("C", [3])]
    assert first.rechecked == ["A B C"]
    assert run(rule, states, ["A", "B", "C"]) == first
  end
end
