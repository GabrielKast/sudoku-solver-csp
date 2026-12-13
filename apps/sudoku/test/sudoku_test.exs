defmodule SudokuTest do
  use ExUnit.Case, async: true

  test "the Sudoku model can reach the generic engine" do
    assert Code.ensure_loaded?(CSP)
  end
end
