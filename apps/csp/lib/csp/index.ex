defmodule CSP.Index do
  @moduledoc """
  The index: a small shared directory built once from the rules, consulted
  by both the interpreter and the addresser (design D4).

  It answers "which groups contain this cell?", "which cells are in this
  group?", and "which cells does this cell see?". Two cells see each other
  when they share a rule (design Context, D14). A group is named by the
  name of its rule.

  The index never changes during a solve, and knows nothing about the state
  of the cells.
  """

  alias CSP.{Model, Rule}

  @enforce_keys [:groups_of, :cells_in, :seen_by]
  defstruct [:groups_of, :cells_in, :seen_by]

  @type t :: %__MODULE__{
          groups_of: %{Model.cell() => [term()]},
          cells_in: %{term() => [Model.cell()]},
          seen_by: %{Model.cell() => [Model.cell()]}
        }

  @doc "Builds the index from a model's cells and rules."
  @spec build(Model.t()) :: t()
  def build(%Model{} = model) do
    cells = Model.cells(model)
    rules = Model.rules(model)

    cells_in = Map.new(rules, fn %Rule{name: name, cells: members} -> {name, members} end)

    groups_of =
      Map.new(cells, fn cell ->
        {cell, for(%Rule{name: name, cells: members} <- rules, cell in members, do: name)}
      end)

    seen_by =
      Map.new(cells, fn cell ->
        seen =
          groups_of
          |> Map.fetch!(cell)
          |> Enum.flat_map(&Map.fetch!(cells_in, &1))
          |> MapSet.new()
          |> MapSet.delete(cell)

        # Kept in the cells' order, so that results are reproducible.
        {cell, Enum.filter(cells, &MapSet.member?(seen, &1))}
      end)

    %__MODULE__{groups_of: groups_of, cells_in: cells_in, seen_by: seen_by}
  end

  @doc "The groups that contain this cell, in the rules' order."
  @spec groups_of(t(), Model.cell()) :: [term()]
  def groups_of(%__MODULE__{groups_of: g}, cell), do: Map.fetch!(g, cell)

  @doc "The cells of this group, as the rule names them."
  @spec cells_in(t(), term()) :: [Model.cell()]
  def cells_in(%__MODULE__{cells_in: c}, group), do: Map.fetch!(c, group)

  @doc "The cells this cell sees (sharing at least one rule), in the cells' order, without itself."
  @spec seen_by(t(), Model.cell()) :: [Model.cell()]
  def seen_by(%__MODULE__{seen_by: s}, cell), do: Map.fetch!(s, cell)
end
