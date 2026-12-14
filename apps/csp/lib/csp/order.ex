defmodule CSP.Order do
  @moduledoc """
  An order: a message sent to cells (design D3, D19). Three kinds, all
  carrying a set of candidates and all only ever taking candidates away:

  - `:remove` — these candidates are impossible;
  - `:keep_only` — these are the only possible candidates;
  - `:fix` — this one value is the cell's, and the cell is fixed with it
    (always aimed at one cell).

  An order is aimed either at groups, with cells as exceptions
  (`{:groups, groups, except}`, e.g. "remove {7} in row 3, column 4 and
  block 2, except 3.4"), or at one cell (`{:cell, cell}`, e.g.
  "3.2: keep only {7}"). Turning groups into cell names is the addresser's
  job (design D4).
  """

  @enforce_keys [:action, :values, :target]
  defstruct [:action, :values, :target]

  @type action :: :remove | :keep_only | :fix
  @type target :: {:groups, [term()], [term()]} | {:cell, term()}
  @type t :: %__MODULE__{action: action(), values: MapSet.t(), target: target()}

  @doc "\"remove {values} in groups, except cells\"."
  @spec remove(Enumerable.t(), [term()], [term()]) :: t()
  def remove(values, groups, except \\ []) do
    %__MODULE__{action: :remove, values: MapSet.new(values), target: {:groups, groups, except}}
  end

  @doc "An order aimed at one cell: `action` is `:remove` or `:keep_only`."
  @spec to_cell(term(), action(), Enumerable.t()) :: t()
  def to_cell(cell, action, values) when action in [:remove, :keep_only] do
    %__MODULE__{action: action, values: MapSet.new(values), target: {:cell, cell}}
  end

  @doc "\"cell: keep only {values}\"."
  @spec keep_only(term(), Enumerable.t()) :: t()
  def keep_only(cell, values), do: to_cell(cell, :keep_only, values)

  @doc "\"cell: fix value\": keep only that value and be fixed with it (design D19)."
  @spec fix(term(), term()) :: t()
  def fix(cell, value),
    do: %__MODULE__{action: :fix, values: MapSet.new([value]), target: {:cell, cell}}
end
