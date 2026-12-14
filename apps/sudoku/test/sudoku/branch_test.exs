defmodule Sudoku.BranchTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.{CellState, Index, Model, Receiver, Store}
  alias Sudoku.{TestGrids, Text}

  setup do
    Process.flag(:trap_exit, true)
    :ok
  end

  defp run_branch(puzzle, propagation) do
    {:ok, model} = Text.read(puzzle)

    {:ok, receiver} =
      Receiver.start_link(Model.starting_states(model),
        rules: Model.rules(model),
        index: Index.build(model),
        propagation: propagation
      )

    assert_receive {:outcome, ^receiver, verdict, grid, waves}, 5_000
    {verdict, grid, waves, model}
  end

  # Every rule holds: each group holds each of its values exactly once.
  defp every_rule_holds?(grid, model) do
    Enum.all?(Model.rules(model), fn rule ->
      values = for cell <- rule.cells, do: Store.cell(grid, cell).value
      Enum.sort(values) == Enum.sort(rule.values)
    end)
  end

  test "the easy grid (Norvig's grid1) -> solved, and every rule holds on the returned grid", %{
    propagation: propagation
  } do
    [grid1 | _] = TestGrids.load("norvig.txt")
    {verdict, grid, waves, model} = run_branch(grid1.puzzle, propagation)

    assert verdict == :solved
    assert every_rule_holds?(grid, model)

    assert Enum.all?(Model.starting_values(model), fn {cell, v} ->
             Store.cell(grid, cell) == CellState.fixed(v)
           end)

    assert waves > 1
  end

  test "the grid with two 5s in row 4 -> invalid", %{propagation: propagation} do
    [two_fives, _] = TestGrids.load("derived.txt")
    {verdict, _grid, _waves, _model} = run_branch(two_fives.puzzle, propagation)
    assert verdict == :invalid
  end

  test "a branch starts from any list of cell states: a calm grid, with the chosen cell kept to one value",
       %{propagation: propagation} do
    [_, grid2] = TestGrids.load("norvig.txt")
    {verdict, calm, _waves, model} = run_branch(grid2.puzzle, propagation)
    assert verdict == :calm

    index = Index.build(model)
    cell = CSP.Heuristic.choose(calm, index, Model.cells(model))
    value = Store.cell(calm, cell).candidates |> Enum.min()
    states = for c <- Model.cells(model), do: {c, Store.cell(calm, c)}

    {:ok, attempt} =
      Receiver.start_link(states,
        rules: Model.rules(model),
        index: index,
        first_orders: [CSP.Order.keep_only(cell, [value])],
        first_wave: :changes,
        propagation: propagation,
        observer: self()
      )

    assert_receive {:grid, ^attempt, 1, first}, 5_000
    # "keep only" leaves the tried cell with one candidate, not fixed; the
    # next move fixes it (design D21).
    assert Store.cell(first, cell) == CellState.new([value])
    assert_receive {:outcome, ^attempt, outcome, _grid, _waves}, 5_000
    assert outcome in [:calm, :invalid, :solved]
  end
end
