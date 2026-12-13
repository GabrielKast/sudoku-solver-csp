defmodule CSP.ModelCheckTest do
  use ExUnit.Case, async: true

  alias CSP.{Model, ModelCheck, Rule}

  defp abc(rules \\ [Rule.new("A B C", :all_different, ["A", "B", "C"])], values \\ %{}) do
    Model.new([{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2, 3]}], values, rules)
  end

  test "a well-formed model is OK" do
    assert ModelCheck.check(abc()) == :ok
  end

  test "a rule naming a cell that does not exist" do
    model = abc([Rule.new("A B D", :all_different, ["A", "B", "D"])])
    assert {:error, [{:unknown_cell, "A B D", "D"}]} = ModelCheck.check(model)
  end

  test "several problems are reported together" do
    model =
      Model.new(
        [{"A", [1, 2]}, {"B", [1, 2]}, {"B", [1, 2]}],
        %{"A" => 12, "Z" => 1},
        [Rule.new("odd", :magic, ["A", "B"])]
      )

    assert {:error, problems} = ModelCheck.check(model)

    assert problems == [
             {:cell_named_twice, "B"},
             {:value_not_allowed, "A", 12},
             {:starting_value_for_unknown_cell, "Z", 1},
             {:unknown_rule_kind, "odd", :magic}
           ]
  end

  test "a rule kind is known when the caller says so" do
    model = abc([Rule.new("odd", :magic, ["A"])])
    assert ModelCheck.check(model, [:all_different, :magic]) == :ok
  end

  test "two equal starting values in a group is not a model error" do
    model = abc([Rule.new("A B C", :all_different, ["A", "B", "C"])], %{"A" => 1, "B" => 1})
    assert ModelCheck.check(model) == :ok
  end

  test "an exactly_once rule must have as many values as cells" do
    assert ModelCheck.check(abc([Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])])) == :ok

    assert ModelCheck.check(abc([Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2])])) ==
             {:error, [{:values_do_not_match_cells, "A B C", 2, 3}]}
  end

  test "problems are described as sentences, with names turned into text by the caller" do
    assert ModelCheck.describe({:unknown_cell, "row 3", "10.3"}, & &1) ==
             "rule row 3 names cell 10.3, which does not exist"
  end
end
