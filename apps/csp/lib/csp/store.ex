defmodule CSP.Store do
  @moduledoc """
  The grid: a picture of every cell's state at the end of a wave, plus the
  cells that changed during that wave (design D3, D5). It is rebuilt by the
  receiver at every wave and not kept: the cells remain the truth.

  (Named "store", the constraint-programming word for the state of all
  variables; the user's word is "grid".)
  """

  alias CSP.CellState

  @enforce_keys [:cells, :changed]
  defstruct [:cells, :changed]

  @type t :: %__MODULE__{cells: %{term() => CellState.t()}, changed: MapSet.t()}

  @spec new(%{term() => CellState.t()}, Enumerable.t()) :: t()
  def new(cells, changed), do: %__MODULE__{cells: cells, changed: MapSet.new(changed)}

  @doc "The state of one cell."
  @spec cell(t(), term()) :: CellState.t()
  def cell(%__MODULE__{cells: cells}, name), do: Map.fetch!(cells, name)

  @doc "True when the cell changed during the last wave."
  @spec changed?(t(), term()) :: boolean()
  def changed?(%__MODULE__{changed: changed}, name), do: MapSet.member?(changed, name)
end
