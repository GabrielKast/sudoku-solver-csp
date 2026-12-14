defmodule CSP.CellState do
  @moduledoc """
  The state of one cell, one of three (design D1, D19):

  - several candidates;
  - one candidate left, not fixed: the cell only reports it;
  - fixed with its value: only the order "fix" makes a cell fixed.

  A cell left with no candidate is not fixed and has an empty set of
  candidates.

  `value` is the fixed value, or `nil` when the cell is not fixed.
  `candidates` is always the set of values still possible (for a fixed
  cell, the set holding its value).
  """

  @enforce_keys [:candidates, :value]
  defstruct [:candidates, :value]

  @type t :: %__MODULE__{candidates: MapSet.t(), value: term() | nil}

  @doc "A cell state from its candidates, not fixed, even with one candidate left."
  @spec new(Enumerable.t()) :: t()
  def new(candidates), do: %__MODULE__{candidates: MapSet.new(candidates), value: nil}

  @doc "A cell fixed with `value`."
  @spec fixed(term()) :: t()
  def fixed(value), do: %__MODULE__{candidates: MapSet.new([value]), value: value}

  @spec fixed?(t()) :: boolean()
  def fixed?(%__MODULE__{value: value}), do: value != nil

  @doc "True when the cell has one candidate left and is not fixed."
  @spec one_left?(t()) :: boolean()
  def one_left?(%__MODULE__{value: nil, candidates: set}), do: MapSet.size(set) == 1
  def one_left?(%__MODULE__{}), do: false

  @doc "True when the cell has no candidate left."
  @spec empty?(t()) :: boolean()
  def empty?(%__MODULE__{candidates: set}), do: MapSet.size(set) == 0

  @doc """
  Applies orders to a cell's state, as a calculation (design D1, D3, D19).

  `:remove` takes the given candidates away; `:keep_only` takes away every
  candidate not in the list; `:fix` keeps only its value and fixes the cell
  with it. All three only take candidates away, so the order in which they
  are applied does not change the result. The cell ends fixed when it was
  fixed, or received "fix", and still has that value as its only candidate;
  a "fix" of a value the cell no longer has, or a "fix 5" with a "remove 5"
  in the same wave, leaves it with no candidate. The orders' targets are not
  read here: choosing the orders that carry this cell's name is the cell's
  job.
  """
  @spec apply_orders(t(), [CSP.Order.t()]) :: t()
  def apply_orders(%__MODULE__{} = state, orders) do
    set =
      Enum.reduce(orders, state.candidates, fn
        %CSP.Order{action: :remove, values: values}, acc ->
          MapSet.difference(acc, values)

        %CSP.Order{action: action, values: values}, acc when action in [:keep_only, :fix] ->
          MapSet.intersection(acc, values)
      end)

    fixing? = state.value != nil or Enum.any?(orders, &(&1.action == :fix))

    case MapSet.to_list(set) do
      [only] when fixing? -> %__MODULE__{candidates: set, value: only}
      _ -> %__MODULE__{candidates: set, value: nil}
    end
  end
end
