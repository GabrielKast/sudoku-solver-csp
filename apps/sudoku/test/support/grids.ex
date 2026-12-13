defmodule Sudoku.TestGrids do
  @moduledoc """
  Loads the test grids of `test/grids/*.txt`.

  Each file says where its grids come from. Lines starting with `#` are
  comments, except `# expected: <answer>`, which sets the expected final
  answer for the entries that follow. An entry is one line: a puzzle,
  optionally followed by a space and its solution.
  """

  @dir Path.expand("../grids", __DIR__)

  @doc "Every entry of every grid file, as a list of maps."
  def all do
    @dir
    |> Path.join("*.txt")
    |> Path.wildcard()
    |> Enum.sort()
    |> Enum.flat_map(&load/1)
  end

  @doc "The entries of one file, e.g. `load(\"norvig.txt\")`."
  def load(file) do
    path = Path.expand(file, @dir)

    path
    |> File.read!()
    |> String.split("\n")
    |> Enum.with_index(1)
    |> Enum.reduce({nil, []}, fn {line, number}, {expected, entries} ->
      case String.trim(line) do
        "" ->
          {expected, entries}

        "# expected: " <> answer ->
          {String.to_atom(answer), entries}

        "#" <> _ ->
          {expected, entries}

        text ->
          {puzzle, solution} =
            case String.split(text) do
              [puzzle] -> {puzzle, nil}
              [puzzle, solution] -> {puzzle, solution}
            end

          entry = %{
            file: Path.basename(path),
            line: number,
            puzzle: puzzle,
            solution: solution,
            expected: expected
          }

          {expected, [entry | entries]}
      end
    end)
    |> elem(1)
    |> Enum.reverse()
  end
end
