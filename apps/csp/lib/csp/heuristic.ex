defmodule CSP.Heuristic do
  @moduledoc """
  The choice rule: which cell the tree of attempts tries when a branch's
  waves reach calm without a solution (design D14). Each rule is a module
  that implements this behaviour, so that a rule can be replaced alone; the
  solver is given the module to use.

  Rules:

  - `CSP.Heuristic.FewestThenMostSolvedSeen` (the user's rule, the default);
  - `CSP.Heuristic.FewestThenMostUnsolvedSeen` (the classic tie-break).
  """

  alias CSP.{Index, Store}

  @doc """
  Chooses a cell among the cells not fixed, or returns `nil` when every
  cell is fixed. `cells` is the cells' order, used for the last tie-break.
  """
  @callback choose(Store.t(), Index.t(), cells :: [term()]) :: term() | nil

  @default CSP.Heuristic.FewestThenMostSolvedSeen

  @doc "The default rule."
  def default, do: @default

  @doc "Runs a rule."
  @spec choose(module(), Store.t(), Index.t(), [term()]) :: term() | nil
  def choose(rule \\ @default, store, index, cells), do: rule.choose(store, index, cells)

  @doc false
  # Shared by the rules: the open cells with their position, candidate count
  # and number of fixed cells seen (the "solved" of the rules' names).
  def open_cells(store, index, cells) do
    for {cell, position} <- Enum.with_index(cells),
        state = Store.cell(store, cell),
        not CSP.CellState.fixed?(state) do
      seen = Index.seen_by(index, cell)
      solved_seen = Enum.count(seen, &CSP.CellState.fixed?(Store.cell(store, &1)))

      %{
        cell: cell,
        position: position,
        count: MapSet.size(state.candidates),
        solved_seen: solved_seen,
        unsolved_seen: length(seen) - solved_seen
      }
    end
  end
end
