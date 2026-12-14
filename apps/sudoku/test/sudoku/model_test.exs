defmodule Sudoku.ModelTest do
  use ExUnit.Case, async: true

  alias CSP.{Index, Model}

  test "81 cells and 27 rules, all \"exactly once\" 1 to 9" do
    model = Sudoku.model()
    assert length(Model.cells(model)) == 81
    assert length(Model.rules(model)) == 27

    assert Enum.all?(
             Model.rules(model),
             &(&1.kind == :exactly_once and &1.values == MapSet.new(1..9) and
                 length(&1.cells) == 9)
           )

    assert Model.candidates(model, {:cell, 1, 1}) == MapSet.new(1..9)
  end

  test "cell 3.4 is in row 3, column 4 and block 2, and sees 20 cells" do
    index = Index.build(Sudoku.model())
    assert Index.groups_of(index, {:cell, 3, 4}) == [{:row, 3}, {:column, 4}, {:block, 2}]
    assert length(Index.seen_by(index, {:cell, 3, 4})) == 20
  end

  test "names are sortable terms" do
    assert Enum.sort([{:cell, 3, 4}, {:cell, 1, 9}, {:cell, 3, 1}]) ==
             [{:cell, 1, 9}, {:cell, 3, 1}, {:cell, 3, 4}]
  end

  test "a given starts fixed: 1.2 given with 8 in the hard grid" do
    {:ok, model} =
      Sudoku.Text.read(
        "080200400570000100002300000820090005000715000700020041000006700003000018007009050"
      )

    states = Map.new(CSP.Model.starting_states(model))
    assert states[{:cell, 1, 2}] == CSP.CellState.fixed(8)
    refute CSP.CellState.fixed?(states[{:cell, 1, 1}])
  end
end
