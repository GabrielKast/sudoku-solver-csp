defmodule Sudoku.TextTest do
  use ExUnit.Case, async: true

  alias CSP.Model
  alias Sudoku.Text

  test "labels" do
    assert Text.label({:cell, 3, 4}) == "L3C4"
    assert Text.label({:row, 3}) == "row 3"
    assert Text.label({:column, 4}) == "column 4"
    assert Text.label({:block, 2}) == "block 2"
  end

  test "reads a one-line grid: digits are starting values, '.' is empty" do
    line = "7" <> String.duplicate(".", 79) <> "1"
    assert {:ok, model} = Text.read(line)
    assert Model.starting_values(model) == %{{:cell, 1, 1} => 7, {:cell, 9, 9} => 1}
    assert length(Model.cells(model)) == 81
  end

  test "'0' is an empty cell too" do
    assert {:ok, model} = Text.read("0" <> String.duplicate(".", 79) <> "1")
    assert Model.starting_values(model) == %{{:cell, 9, 9} => 1}
  end

  test "rejects a line of the wrong length or with an unknown character" do
    assert {:error, {:length, 80}} = Text.read(String.duplicate(".", 80))
    assert {:error, {:character, "x"}} = Text.read("x" <> String.duplicate(".", 80))
  end
end
