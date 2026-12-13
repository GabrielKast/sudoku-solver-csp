defmodule Sudoku.ModelCheckTest do
  use ExUnit.Case, async: true

  alias CSP.{Model, ModelCheck, Rule}
  alias Sudoku.{TestGrids, Text}

  test "rule row 3 names cell 10.3, which does not exist" do
    model = Sudoku.model()

    rules =
      Enum.map(Model.rules(model), fn
        %Rule{name: {:row, 3}} = rule -> %{rule | cells: rule.cells ++ [{:cell, 10, 3}]}
        rule -> rule
      end)

    assert {:error, problems} = ModelCheck.check(%{model | rules: rules})
    assert {:unknown_cell, {:row, 3}, {:cell, 10, 3}} in problems

    assert ModelCheck.describe({:unknown_cell, {:row, 3}, {:cell, 10, 3}}, &Text.label/1) ==
             "rule row 3 names cell L10C3, which does not exist"

    # Row 3 now also has 10 cells for 9 values (design D16).
    assert {:values_do_not_match_cells, {:row, 3}, 9, 10} in problems
  end

  test "value 12 in 1.1 and cell 4.4 named twice are reported together" do
    model = Sudoku.model(%{{:cell, 1, 1} => 12})
    model = %{model | cells: model.cells ++ [{:cell, 4, 4}]}

    assert {:error, problems} = ModelCheck.check(model)
    assert {:value_not_allowed, {:cell, 1, 1}, 12} in problems
    assert {:cell_named_twice, {:cell, 4, 4}} in problems
    assert length(problems) == 2
  end

  test "the grid with two 5s in row 4 is not a model error" do
    [two_fives, _malformed] = TestGrids.load("derived.txt")
    {:ok, model} = Text.read(two_fives.puzzle)
    assert ModelCheck.check(model) == :ok
  end
end
