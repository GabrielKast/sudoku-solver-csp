defmodule Sudoku.GridsTest do
  use ExUnit.Case, async: true

  alias CSP.Model
  alias Sudoku.{TestGrids, Text}

  test "every grid of the set loads: well-formed ones are read, the malformed one is rejected" do
    entries = TestGrids.all()

    for entry <- entries do
      assert entry.expected in [:solution, :no_solution, :model_error],
             "#{entry.file}:#{entry.line} has no expected answer"

      case entry.expected do
        :model_error ->
          assert {:error, _} = Text.read(entry.puzzle), "#{entry.file}:#{entry.line}"

        _ ->
          assert {:ok, model} = Text.read(entry.puzzle), "#{entry.file}:#{entry.line}"
          assert length(Model.cells(model)) == 81
      end
    end

    # 4 x 20 from the Sudoku Exchange bank, 2 from Norvig, 2 derived.
    assert length(entries) == 84
  end

  test "the set holds an easy grid, a harder grid, the two 5s in row 4, and a malformed grid" do
    [grid1, grid2] = TestGrids.load("norvig.txt")
    [two_fives, malformed] = TestGrids.load("derived.txt")

    assert grid1.puzzle =~ ~r/^003020600/ and grid1.expected == :solution
    assert grid2.puzzle =~ ~r/^4\.\.\.\.\.8\.5/ and grid2.expected == :solution

    {:ok, model} = Text.read(two_fives.puzzle)
    fives = for {{:cell, 4, _}, 5} <- Model.starting_values(model), do: 5
    assert length(fives) == 2
    assert two_fives.expected == :no_solution

    assert String.length(malformed.puzzle) == 80 and malformed.expected == :model_error
  end

  test "every published solution keeps its puzzle's starting values" do
    for %{solution: solution} = entry <- TestGrids.all(), solution != nil do
      assert String.length(solution) == 81

      for {given, solved} <- Enum.zip(String.graphemes(entry.puzzle), String.graphemes(solution)),
          given not in [".", "0"] do
        assert given == solved, "#{entry.file}:#{entry.line}"
      end
    end
  end
end
