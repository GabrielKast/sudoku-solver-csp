defmodule CSP.Interpreter do
  @moduledoc """
  The interpreter applies the rules to a grid and returns the next orders or
  a verdict (design D6, D7). It is a calculation: it keeps nothing from one
  wave to the next, and knows nothing about Sudoku. It names groups, not
  cells; turning groups into cells is the addresser's job (design D4).

  It keeps two jobs apart (design D18): it checks (invalid, solved) the
  groups of the cells that changed in the last wave, and it deduces orders
  only from the causes it is given, the cells taken from the queue of causes
  (`CSP.Causes`). In wave mode the causes are the cells that changed.

  Deductions, one move per cause (design D6, D16, D18):

  - elimination, for rules `:all_different` and `:exactly_once`: a cause
    fixed with a value gives "remove {value}" in each of its groups where
    another cell still has that value, except that cell; nothing when no
    other cell has it;
  - fixing: a cause left with one candidate, not fixed, gives "that cell:
    fix {value}" plus the removals above, in the same move;
  - only place, for rules `:exactly_once` only, in the groups of the causes:
    when one of the rule's values has a single possible cell left in the
    group, and that cell is not fixed and still has other candidates, "that
    cell: keep only {that value}" plus the removals above for that cell, in
    the same move.

  The same order found twice in one move is sent once.

  Verdicts (design D7), in this order of priority:

  - `:invalid` when a cell has no candidate, when two cells of a re-checked
    group are fixed with the same value, or when a value of a re-checked
    `:exactly_once` rule has no possible cell left;
  - `:solved` when every cell is fixed;
  - `:orders` when there are orders, `:calm` otherwise.
  """

  alias CSP.{CellState, Index, Interpretation, Order, Rule, Store}

  @eliminating [:all_different, :exactly_once]

  @doc "Reads a grid with the rules and the index, the causes being the cells that changed."
  @spec run(Store.t(), [Rule.t()], Index.t()) :: Interpretation.t()
  def run(%Store{} = store, rules, %Index{} = index),
    do: run(store, store.changed, rules, index)

  @doc "Reads a grid with the rules and the index, deducing only from `causes`."
  @spec run(Store.t(), Enumerable.t(), [Rule.t()], Index.t()) :: Interpretation.t()
  def run(%Store{} = store, causes, rules, %Index{} = index) do
    by_name = Map.new(rules, &{&1.name, &1})
    causes = causes |> Enum.uniq() |> Enum.sort()
    rechecked = groups_of(store.changed, index)
    rechecked_rules = Enum.map(rechecked, &Map.fetch!(by_name, &1))
    deduced_rules = Enum.map(groups_of(causes, index), &Map.fetch!(by_name, &1))

    cond do
      invalid?(store, rechecked_rules) ->
        verdict(:invalid, [], rechecked)

      Enum.all?(store.cells, fn {_, state} -> CellState.fixed?(state) end) ->
        verdict(:solved, [], rechecked)

      true ->
        orders =
          (Enum.flat_map(causes, &from_cause(store, &1, index, by_name)) ++
             only_place(store, deduced_rules, index, by_name))
          |> Enum.uniq()

        verdict(if(orders == [], do: :calm, else: :orders), orders, rechecked)
    end
  end

  defp groups_of(cells, index),
    do: cells |> Enum.flat_map(&Index.groups_of(index, &1)) |> Enum.uniq() |> Enum.sort()

  defp verdict(verdict, orders, rechecked),
    do: %Interpretation{verdict: verdict, orders: orders, rechecked: rechecked}

  # A cell with no candidate is looked for in every cell; the two group
  # checks only in the re-checked groups (a group can only break when one of
  # its cells changed).
  defp invalid?(store, rules) do
    Enum.any?(store.cells, fn {_, state} -> CellState.empty?(state) end) or
      Enum.any?(rules, &(same_value_twice?(store, &1) or value_without_place?(store, &1)))
  end

  defp same_value_twice?(store, %Rule{kind: kind, cells: cells}) when kind in @eliminating do
    values =
      for cell <- cells,
          state = Store.cell(store, cell),
          CellState.fixed?(state),
          do: state.value

    length(values) != length(Enum.uniq(values))
  end

  defp same_value_twice?(_store, _rule), do: false

  defp value_without_place?(store, %Rule{kind: :exactly_once, cells: cells, values: values}) do
    possible =
      cells
      |> Enum.map(&Store.cell(store, &1).candidates)
      |> Enum.reduce(MapSet.new(), &MapSet.union/2)

    not MapSet.subset?(values, possible)
  end

  defp value_without_place?(_store, _rule), do: false

  # The move of one cause: elimination from a fixed cell, or "fix" plus
  # elimination for a cell left with one candidate.
  defp from_cause(store, cell, index, by_name) do
    state = Store.cell(store, cell)

    cond do
      CellState.fixed?(state) ->
        removals(store, cell, state.value, index, by_name)

      CellState.one_left?(state) ->
        [value] = MapSet.to_list(state.candidates)
        [Order.fix(cell, value) | removals(store, cell, value, index, by_name)]

      true ->
        []
    end
  end

  # "remove {value}" in the groups of `cell` where another cell still has it.
  defp removals(store, cell, value, index, by_name) do
    groups =
      for group <- Index.groups_of(index, cell),
          by_name[group].kind in @eliminating,
          Enum.any?(
            by_name[group].cells,
            &(&1 != cell and MapSet.member?(Store.cell(store, &1).candidates, value))
          ),
          do: group

    if groups == [], do: [], else: [Order.remove([value], groups, [cell])]
  end

  defp only_place(store, rules, index, by_name) do
    for %Rule{kind: :exactly_once, cells: cells, values: values} <- rules,
        value <- Enum.sort(values),
        [cell] <- [Enum.filter(cells, &MapSet.member?(Store.cell(store, &1).candidates, value))],
        state = Store.cell(store, cell),
        not CellState.fixed?(state),
        # A cell already left with only that value waits in the queue: its
        # own move fixes it, and "keep only" would change nothing.
        state.candidates != MapSet.new([value]),
        order <- [Order.keep_only(cell, [value]) | removals(store, cell, value, index, by_name)],
        uniq: true do
      order
    end
  end
end
