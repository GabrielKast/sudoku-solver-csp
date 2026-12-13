defmodule Sudoku.CheckerTest do
  use ExUnit.Case, async: true

  alias Sudoku.{Checker, TestGrids}

  test "accepts the published solution of Norvig's grid1" do
    [grid1 | _] = TestGrids.load("norvig.txt")
    assert Checker.check(grid1.puzzle, grid1.solution) == :ok
  end

  test "rejects the same solution with two values swapped" do
    [grid1 | _] = TestGrids.load("norvig.txt")
    <<a, b, rest::binary>> = grid1.solution
    swapped = <<b, a, rest::binary>>
    assert {:error, reasons} = Checker.check(grid1.puzzle, swapped)
    assert {:columns, 1} in reasons and {:columns, 2} in reasons
  end

  test "rejects a solution that does not keep a starting value" do
    [grid1 | _] = TestGrids.load("norvig.txt")
    # Relabel two digits everywhere: every unit still holds 1 to 9 once,
    # but the starting values are not kept.
    relabelled =
      grid1.solution
      |> String.replace("1", "x")
      |> String.replace("2", "1")
      |> String.replace("x", "2")

    assert {:error, reasons} = Checker.check(grid1.puzzle, relabelled)
    assert Enum.all?(reasons, &match?({:starting_value_lost, _, _}, &1))
  end

  test "accepts every published solution of the grid set" do
    for %{solution: solution} = entry <- TestGrids.all(), solution != nil do
      assert Checker.check(entry.puzzle, solution) == :ok, "#{entry.file}:#{entry.line}"
    end
  end
end
