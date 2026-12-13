defmodule CSP.Rule do
  @moduledoc """
  A rule: a law linking several cells, kept outside the cells (design D2).

  A rule has a `name` chosen by whoever describes the problem (orders aim
  at groups by this name, e.g. "remove {7} in <name>"), a `kind` that the
  interpreter knows, and the `cells` it names. Two kinds (design D16):

  - `:all_different`: "no value twice";
  - `:exactly_once`: "each of these `values` exactly once". The rule
    carries its values, e.g. 1 to 9 for a Sudoku row.
  """

  @enforce_keys [:name, :kind, :cells]
  defstruct [:name, :kind, :cells, values: nil]

  @type t :: %__MODULE__{name: term(), kind: atom(), cells: [term()], values: MapSet.t() | nil}

  @doc "A rule of kind `kind` (`:all_different` or any kind without values)."
  @spec new(term(), atom(), [term()]) :: t()
  def new(name, kind, cells), do: %__MODULE__{name: name, kind: kind, cells: cells}

  @doc "A rule \"each of `values` exactly once\" over `cells`."
  @spec exactly_once(term(), [term()], Enumerable.t()) :: t()
  def exactly_once(name, cells, values) do
    %__MODULE__{name: name, kind: :exactly_once, cells: cells, values: MapSet.new(values)}
  end
end
