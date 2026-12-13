defmodule CSP.ModelTest do
  use ExUnit.Case, async: true

  alias CSP.{Model, Rule}

  # The small problem of the specs: A, B, C, one rule "no value twice".
  defp abc do
    Model.new(
      [{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2, 3]}],
      %{},
      [Rule.new("A B C", :all_different, ["A", "B", "C"])]
    )
  end

  test "reads back the 3 cells of A, B, C, in order, with their candidates" do
    model = abc()
    assert Model.cells(model) == ["A", "B", "C"]
    assert Model.candidates(model, "A") == MapSet.new([1, 2])
    assert Model.candidates(model, "B") == MapSet.new([1, 2])
    assert Model.candidates(model, "C") == MapSet.new([1, 2, 3])
    assert Model.starting_values(model) == %{}
  end

  test "reads back the 1 rule of A, B, C" do
    assert [%Rule{name: "A B C", kind: :all_different, cells: ["A", "B", "C"]}] =
             Model.rules(abc())
  end

  test "keeps starting values" do
    model = Model.new([{"A", [1, 2]}], %{"A" => 2}, [])
    assert Model.starting_values(model) == %{"A" => 2}
  end
end
