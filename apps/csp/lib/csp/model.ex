defmodule CSP.Model do
  @moduledoc """
  The description of a problem, in the engine's words only: its cells (in a
  fixed order), the candidates each cell starts with, its starting values,
  and its rules. Nothing here knows about Sudoku (design D2).

  This is plain data. Checking that a model is well formed is the job of the
  entrance check (design D15), not of this module.
  """

  alias CSP.Rule

  @enforce_keys [:cells, :candidates, :starting_values, :rules]
  defstruct [:cells, :candidates, :starting_values, :rules]

  @type cell :: term()
  @type value :: term()
  @type t :: %__MODULE__{
          cells: [cell()],
          candidates: %{cell() => MapSet.t(value())},
          starting_values: %{cell() => value()},
          rules: [Rule.t()]
        }

  @doc """
  Builds a model.

  - `cells`: a list of `{cell, candidates}`, in the cells' order;
  - `starting_values`: a map `cell => value` (may be empty);
  - `rules`: a list of `CSP.Rule`.
  """
  @spec new([{cell(), Enumerable.t()}], %{cell() => value()}, [Rule.t()]) :: t()
  def new(cells, starting_values, rules) do
    %__MODULE__{
      cells: Enum.map(cells, fn {cell, _} -> cell end),
      candidates: Map.new(cells, fn {cell, values} -> {cell, MapSet.new(values)} end),
      starting_values: starting_values,
      rules: rules
    }
  end

  @doc "The cells, in the cells' order."
  @spec cells(t()) :: [cell()]
  def cells(%__MODULE__{cells: cells}), do: cells

  @doc "The candidates a cell starts with."
  @spec candidates(t(), cell()) :: MapSet.t(value())
  def candidates(%__MODULE__{candidates: candidates}, cell), do: Map.fetch!(candidates, cell)

  @doc "The starting values, as a map `cell => value`."
  @spec starting_values(t()) :: %{cell() => value()}
  def starting_values(%__MODULE__{starting_values: values}), do: values

  @doc "The rules."
  @spec rules(t()) :: [Rule.t()]
  def rules(%__MODULE__{rules: rules}), do: rules

  @doc """
  The starting state of every cell, in the cells' order: a cell with a
  starting value is solved with it; any other cell has its starting
  candidates.
  """
  @spec starting_states(t()) :: [{cell(), CSP.CellState.t()}]
  def starting_states(%__MODULE__{} = model) do
    for cell <- model.cells do
      case Map.fetch(model.starting_values, cell) do
        {:ok, value} -> {cell, CSP.CellState.solved(value)}
        :error -> {cell, CSP.CellState.new(candidates(model, cell))}
      end
    end
  end
end
