defmodule Sudoku do
  @moduledoc """
  The 9x9 Sudoku model, described with the generic engine's words
  (see the `csp` app): 81 cells, values 1 to 9, 27 rules "each of 1 to 9
  exactly once" (9 rows, 9 columns, 9 blocks; design D16).

  In memory, names are plain sortable terms, independent of any display:
  a cell is `{:cell, row, column}`, a group is `{:row, n}`, `{:column, n}`
  or `{:block, n}`. Blocks are numbered 1 to 9, left to right, then top to
  bottom. Turning names into text is done only by `Sudoku.Text`.
  """

  alias CSP.{Model, Rule}

  @values 1..9

  @doc "The 81 cells, row by row."
  def cells, do: for(row <- 1..9, column <- 1..9, do: {:cell, row, column})

  @doc "The block of a cell: 1 to 9, left to right, then top to bottom."
  def block({:cell, row, column}), do: div(row - 1, 3) * 3 + div(column - 1, 3) + 1

  @doc "The 27 rules: 9 rows, 9 columns, 9 blocks."
  def rules do
    rows = for n <- 1..9, do: rule({:row, n}, fn {:cell, r, _} -> r == n end)
    columns = for n <- 1..9, do: rule({:column, n}, fn {:cell, _, c} -> c == n end)
    blocks = for n <- 1..9, do: rule({:block, n}, &(block(&1) == n))
    rows ++ columns ++ blocks
  end

  defp rule(name, member?), do: Rule.exactly_once(name, Enum.filter(cells(), member?), @values)

  @doc """
  The model of a grid, given its starting values as a map `cell => value`.
  Every cell starts with the candidates 1 to 9.
  """
  def model(starting_values \\ %{}) do
    Model.new(Enum.map(cells(), &{&1, @values}), starting_values, rules())
  end

  @doc """
  Solves a grid written as one line (see `Sudoku.Text`). A line that cannot
  be read answers `{:model_error, [{:unreadable, reason}]}` and starts
  nothing; otherwise the answer is `CSP.Solver.solve/2`'s.
  """
  def solve(line, opts \\ []) do
    case Sudoku.Text.read(line) do
      {:ok, model} -> CSP.Solver.solve(model, opts)
      {:error, reason} -> {:model_error, [{:unreadable, reason}]}
    end
  end
end
