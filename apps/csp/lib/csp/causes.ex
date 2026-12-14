defmodule CSP.Causes do
  @moduledoc """
  The queue of causes (design D17; the module's name chosen by the user on
  2026-12-14): the cells that changed and whose consequences have not been
  sent yet. Plain data, kept by the receiver of a branch.

  A cause is a cell name; its state is read from the grid when the cause is
  taken, not when it is added.

  Order (user, 2026-12-14, Q1 "placements first"): placements (cells fixed
  or left with one candidate) wait before every other cause; within each
  kind, first in, first out. A cell already waiting is not added twice and
  keeps its place, except that a waiting cell that becomes a placement moves
  to the end of the placements.

  A mode takes causes from the queue: all of them (`take_all/1`, wave mode)
  or the first one (`take_first/1`, move mode).
  """

  alias CSP.{CellState, Store}

  defstruct placements: [], others: []

  @type t :: %__MODULE__{placements: [term()], others: [term()]}

  @doc "An empty queue."
  @spec new() :: t()
  def new, do: %__MODULE__{}

  @doc """
  Adds the cells that changed, in the order given, reading from `grid`
  which of them are placements.
  """
  @spec add(t(), Enumerable.t(), Store.t()) :: t()
  def add(%__MODULE__{} = causes, cells, %Store{} = grid) do
    Enum.reduce(cells, causes, fn cell, acc ->
      cond do
        cell in acc.placements ->
          acc

        placement?(Store.cell(grid, cell)) ->
          %{acc | placements: acc.placements ++ [cell], others: List.delete(acc.others, cell)}

        cell in acc.others ->
          acc

        true ->
          %{acc | others: acc.others ++ [cell]}
      end
    end)
  end

  # A cell fixed, or left with one candidate.
  defp placement?(%CellState{} = state),
    do: CellState.solved?(state) or MapSet.size(state.candidates) == 1

  @doc "Every waiting cause, in order, and the empty queue."
  @spec take_all(t()) :: {[term()], t()}
  def take_all(%__MODULE__{} = causes), do: {to_list(causes), new()}

  @doc "The first waiting cause (as a list of zero or one cell) and the rest."
  @spec take_first(t()) :: {[term()], t()}
  def take_first(%__MODULE__{placements: [first | rest]} = causes),
    do: {[first], %{causes | placements: rest}}

  def take_first(%__MODULE__{others: [first | rest]} = causes),
    do: {[first], %{causes | others: rest}}

  def take_first(%__MODULE__{} = causes), do: {[], causes}

  @doc "True when no cause is waiting."
  @spec empty?(t()) :: boolean()
  def empty?(%__MODULE__{placements: [], others: []}), do: true
  def empty?(%__MODULE__{}), do: false

  @doc "The waiting causes, in the order they will be taken."
  @spec to_list(t()) :: [term()]
  def to_list(%__MODULE__{placements: placements, others: others}), do: placements ++ others
end
