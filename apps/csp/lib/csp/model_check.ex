defmodule CSP.ModelCheck do
  @moduledoc """
  The entrance check (design D15): reads a model once, before anything
  starts, and returns `:ok` or `{:error, problems}` with every problem found.
  It is a calculation, not a process. It checks the form of the problem, not
  its content: two equal starting values in a group are not its business.

  Each problem is a plain term:

  - `{:cell_named_twice, cell}`
  - `{:unknown_cell, rule_name, cell}`: a rule names a cell that does not exist
  - `{:value_not_allowed, cell, value}`: a starting value that is not among
    the cell's starting candidates
  - `{:starting_value_for_unknown_cell, cell, value}`
  - `{:unknown_rule_kind, rule_name, kind}`
  - `{:values_do_not_match_cells, rule_name, values_count, cells_count}`: an
    `:exactly_once` rule whose number of values differs from its number of
    cells (design D16)

  `describe/2` turns a problem into a sentence; the caller gives the function
  that turns names into text (e.g. `Sudoku.Text.label/1`).
  """

  alias CSP.{Model, Rule}

  @known_kinds [:all_different, :exactly_once]

  @type problem ::
          {:cell_named_twice, term()}
          | {:unknown_cell, term(), term()}
          | {:value_not_allowed, term(), term()}
          | {:starting_value_for_unknown_cell, term(), term()}
          | {:unknown_rule_kind, term(), atom()}
          | {:values_do_not_match_cells, term(), non_neg_integer(), non_neg_integer()}

  @doc """
  Checks a model. `known_kinds` is the list of rule kinds the interpreter
  knows (default `#{inspect(@known_kinds)}`).
  """
  @spec check(Model.t(), [atom()]) :: :ok | {:error, [problem()]}
  def check(%Model{} = model, known_kinds \\ @known_kinds) do
    problems =
      cells_named_twice(model) ++
        unknown_cells(model) ++
        starting_values(model) ++
        unknown_kinds(model, known_kinds) ++
        exactly_once_counts(model)

    if problems == [], do: :ok, else: {:error, problems}
  end

  defp cells_named_twice(model) do
    model
    |> Model.cells()
    |> Enum.frequencies()
    |> Enum.filter(fn {_, count} -> count > 1 end)
    |> Enum.map(fn {cell, _} -> {:cell_named_twice, cell} end)
    |> Enum.sort()
  end

  defp unknown_cells(model) do
    known = MapSet.new(Model.cells(model))

    for %Rule{name: name, cells: cells} <- Model.rules(model),
        cell <- cells,
        not MapSet.member?(known, cell),
        do: {:unknown_cell, name, cell}
  end

  defp starting_values(%Model{candidates: candidates} = model) do
    model
    |> Model.starting_values()
    |> Enum.sort()
    |> Enum.flat_map(fn {cell, value} ->
      case Map.fetch(candidates, cell) do
        :error ->
          [{:starting_value_for_unknown_cell, cell, value}]

        {:ok, set} ->
          if MapSet.member?(set, value), do: [], else: [{:value_not_allowed, cell, value}]
      end
    end)
  end

  defp unknown_kinds(model, known_kinds) do
    for %Rule{name: name, kind: kind} <- Model.rules(model),
        kind not in known_kinds,
        do: {:unknown_rule_kind, name, kind}
  end

  defp exactly_once_counts(model) do
    for %Rule{name: name, kind: :exactly_once, cells: cells, values: values} <- Model.rules(model),
        count = if(values, do: MapSet.size(values), else: 0),
        count != length(cells),
        do: {:values_do_not_match_cells, name, count, length(cells)}
  end

  @doc "A sentence for a problem; `label` turns cell and rule names into text."
  @spec describe(problem(), (term() -> String.t())) :: String.t()
  def describe(problem, label \\ &inspect/1)

  def describe({:cell_named_twice, cell}, label),
    do: "cell #{label.(cell)} is named more than once"

  def describe({:unknown_cell, rule, cell}, label),
    do: "rule #{label.(rule)} names cell #{label.(cell)}, which does not exist"

  def describe({:value_not_allowed, cell, value}, label),
    do: "cell #{label.(cell)} starts with value #{inspect(value)}, which is not allowed"

  def describe({:starting_value_for_unknown_cell, cell, value}, label),
    do: "starting value #{inspect(value)} is given for cell #{label.(cell)}, which does not exist"

  def describe({:unknown_rule_kind, rule, kind}, label),
    do: "rule #{label.(rule)} has kind #{inspect(kind)}, which the interpreter does not know"

  def describe({:values_do_not_match_cells, rule, values, cells}, label),
    do: "rule #{label.(rule)} asks for #{values} values exactly once over #{cells} cells"
end
