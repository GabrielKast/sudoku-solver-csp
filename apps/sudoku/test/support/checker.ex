defmodule Sudoku.Checker do
  @moduledoc """
  An independent Sudoku checker, written apart from the solver and sharing
  no code with it (no CSP module, no Sudoku model, no Sudoku.Text): it reads
  two lines of 81 characters and checks, with its own row / column / block
  scan, that every row, column and block holds 1 to 9 once, and that the
  starting values of the puzzle are kept.

  Returns `:ok` or `{:error, reasons}`.
  """

  @digits Enum.to_list(1..9)

  def check(puzzle, solution) do
    givens = digits(puzzle)
    values = digits(solution)

    reasons =
      cond do
        length(values) != 81 or Enum.any?(values, &(&1 not in @digits)) ->
          [:not_81_digits]

        true ->
          grid = Enum.chunk_every(values, 9)

          bad_units =
            for {kind, units} <- [rows: grid, columns: transpose(grid), blocks: blocks(grid)],
                {unit, n} <- Enum.with_index(units, 1),
                Enum.sort(unit) != @digits,
                do: {kind, n}

          lost =
            for {{given, value}, i} <- Enum.with_index(Enum.zip(givens, values)),
                given in @digits,
                given != value,
                do: {:starting_value_lost, div(i, 9) + 1, rem(i, 9) + 1}

          bad_units ++ lost
      end

    if reasons == [], do: :ok, else: {:error, reasons}
  end

  # "." and "0" are empty cells, read as nil.
  defp digits(line) do
    for <<char <- String.trim(line)>> do
      if char in ?1..?9, do: char - ?0, else: nil
    end
  end

  defp transpose(rows), do: rows |> Enum.zip() |> Enum.map(&Tuple.to_list/1)

  defp blocks(rows) do
    for band <- Enum.chunk_every(rows, 3),
        stack <- 0..2,
        do: Enum.flat_map(band, &Enum.slice(&1, stack * 3, 3))
  end
end
