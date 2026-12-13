defmodule CSP.CellState do
  @moduledoc """
  The state of one cell: either "not solved, with a list of candidates" or
  "solved, with its value" (design D1). A cell left with a single candidate
  is solved with it; a cell left with no candidate is not solved and has an
  empty set of candidates.

  `value` is the solved value, or `nil` when the cell is not solved.
  `candidates` is always the set of values still possible (for a solved cell,
  the set holding its value).
  """

  @enforce_keys [:candidates, :value]
  defstruct [:candidates, :value]

  @type t :: %__MODULE__{candidates: MapSet.t(), value: term() | nil}

  @doc "A cell state from its candidates; one candidate left means solved."
  @spec new(Enumerable.t()) :: t()
  def new(candidates) do
    set = MapSet.new(candidates)

    value =
      case MapSet.to_list(set) do
        [only] -> only
        _ -> nil
      end

    %__MODULE__{candidates: set, value: value}
  end

  @doc "A cell solved with `value`."
  @spec solved(term()) :: t()
  def solved(value), do: new([value])

  @spec solved?(t()) :: boolean()
  def solved?(%__MODULE__{value: value}), do: value != nil

  @doc "True when the cell has no candidate left."
  @spec empty?(t()) :: boolean()
  def empty?(%__MODULE__{candidates: set}), do: MapSet.size(set) == 0

  @doc """
  Applies orders to a cell's state, as a calculation (design D1, D3).

  `:remove` takes the given candidates away; `:keep_only` takes away every
  candidate not in the list. Both only take candidates away, so the order in
  which they are applied does not change the result. The orders' targets are
  not read here: choosing the orders that carry this cell's name is the
  cell's job (task 3.2).
  """
  @spec apply_orders(t(), [CSP.Order.t()]) :: t()
  def apply_orders(%__MODULE__{candidates: set}, orders) do
    orders
    |> Enum.reduce(set, fn
      %CSP.Order{action: :remove, values: values}, acc -> MapSet.difference(acc, values)
      %CSP.Order{action: :keep_only, values: values}, acc -> MapSet.intersection(acc, values)
    end)
    |> new()
  end
end
