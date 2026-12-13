defmodule CSPTest do
  use ExUnit.Case, async: true

  test "the generic engine does not depend on the Sudoku app" do
    deps = Mix.Project.config()[:deps]
    assert Mix.Project.config()[:app] == :csp
    refute Enum.any?(deps, fn dep -> elem(dep, 0) == :sudoku end)
  end
end
