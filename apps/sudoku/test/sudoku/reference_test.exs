defmodule Sudoku.ReferenceTest do
  @moduledoc """
  Checks the solver against the recorded reference of `test/reference/`
  (change `add-move-propagation-mode`, task 1.1, design H1a).

  To record the reference again, on purpose only:
  `RECORD_REFERENCE=1 mix test apps/sudoku/test/sudoku/reference_test.exs`.
  """

  use ExUnit.Case, async: true

  alias Sudoku.Reference

  @moduletag timeout: 600_000

  defp check(file, text) do
    path = Path.join(Reference.dir(), file)

    if System.get_env("RECORD_REFERENCE") == "1" do
      File.mkdir_p!(Reference.dir())
      File.write!(path, text)
    end

    assert text == File.read!(path), "#{file} differs from the reference"
  end

  test "the 84 grids give the recorded answers, solutions and counters" do
    check("corpus.txt", Reference.corpus())
  end

  for {name, puzzle} <- Reference.examples() do
    test "the #{name} grid gives the recorded grids, wave by wave, in every branch" do
      check("#{unquote(name)}.txt", Reference.waves(unquote(puzzle)))
    end
  end
end
