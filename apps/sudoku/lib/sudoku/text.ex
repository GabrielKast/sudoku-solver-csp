defmodule Sudoku.Text do
  @moduledoc """
  Everything about Sudoku as text, in one place, so that it can be changed
  without touching the model: reading a grid written as one line, and
  turning cell and group names into labels.

  A grid is one line of 81 characters, row by row: a digit 1 to 9 is a
  starting value, `.` or `0` is an empty cell (`0` as in published
  collections such as Project Euler's, chosen by the user on 2026-12-13).
  """

  @doc "The label of a cell or a group: `L3C4`, `row 3`, `column 4`, `block 2`."
  def label({:cell, row, column}), do: "L#{row}C#{column}"
  def label({:row, n}), do: "row #{n}"
  def label({:column, n}), do: "column #{n}"
  def label({:block, n}), do: "block #{n}"

  @doc """
  Reads a grid written as one line of 81 characters.

  Returns `{:ok, model}`, or `{:error, reason}` when the text is not 81
  characters long or holds a character other than a digit or `.`.
  """
  def read(line) when is_binary(line) do
    chars = line |> String.trim() |> String.graphemes()

    cond do
      length(chars) != 81 ->
        {:error, {:length, length(chars)}}

      bad = Enum.find(chars, &(not (&1 == "." or &1 =~ ~r/^[0-9]$/))) ->
        {:error, {:character, bad}}

      true ->
        starting_values =
          Sudoku.cells()
          |> Enum.zip(chars)
          |> Enum.reject(fn {_, char} -> char in [".", "0"] end)
          |> Map.new(fn {cell, char} -> {cell, String.to_integer(char)} end)

        {:ok, Sudoku.model(starting_values)}
    end
  end
end
