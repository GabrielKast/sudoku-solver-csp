defmodule CSP.IndexTest do
  use ExUnit.Case, async: true

  alias CSP.{Index, Model, Rule}

  defp abc do
    Model.new(
      [{"A", [1, 2]}, {"B", [1, 2]}, {"C", [1, 2, 3]}],
      %{},
      [Rule.new("A B C", :all_different, ["A", "B", "C"])]
    )
  end

  test "on A, B, C: A is in one group, this group holds A, B and C, A sees B and C" do
    index = Index.build(abc())
    assert Index.groups_of(index, "A") == ["A B C"]
    assert Index.cells_in(index, "A B C") == ["A", "B", "C"]
    assert Index.seen_by(index, "A") == ["B", "C"]
  end

  test "a cell in two groups sees each cell once, and a cell in no group sees nobody" do
    model =
      Model.new(
        [{"A", [1]}, {"B", [1]}, {"C", [1]}, {"D", [1]}],
        %{},
        [
          Rule.new("g1", :all_different, ["A", "B"]),
          Rule.new("g2", :all_different, ["B", "C", "A"])
        ]
      )

    index = Index.build(model)
    assert Index.groups_of(index, "A") == ["g1", "g2"]
    assert Index.seen_by(index, "A") == ["B", "C"]
    assert Index.groups_of(index, "D") == []
    assert Index.seen_by(index, "D") == []
  end
end
