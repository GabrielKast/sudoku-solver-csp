defmodule Sudoku.SearchTest do
  @moduledoc "The tree's decisions, as a calculation, with no process (tasks 5.1 to 5.5)."
  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.{CellState, Order, Search}

  # A calm grid where only the given cells are open (every other cell solved
  # with 1; validity does not matter to the tree's decisions).
  defp calm(open) do
    solved = Map.new(Sudoku.cells(), &{&1, CellState.solved(1)})

    store(
      Map.merge(solved, Map.new(open, fn {cell, values} -> {cell, CellState.new(values)} end))
    )
  end

  defp new, do: Search.start(Sudoku.cells(), index())

  describe "5.1 the notebook, and trying only on calm" do
    test "the tree starts the starting branch" do
      {_nb, actions} = new()
      assert actions == [{:start, 0, nil, []}]
    end

    test "calm with 5.5 {3, 7} chosen -> start a branch with 5.5 keep only {3}; 7 left; 1 attempt" do
      {nb, _} = new()
      {nb, actions} = Search.report(nb, 0, {:calm, calm(%{{:cell, 5, 5} => [3, 7]}), 4})

      assert actions == [{:start, 1, 0, [Order.keep_only({:cell, 5, 5}, [3])]}]
      assert nb.branches[0].choice == %{cell: {:cell, 5, 5}, remaining: [7]}
      assert nb.counters.attempts == 1
    end

    test "the starting branch reports solved -> solution after 0 attempts" do
      {nb, _} = new()
      grid = calm(%{})
      {_nb, actions} = Search.report(nb, 0, {:solved, grid, 6})
      assert {:answer, {:solution, ^grid, counters}} = List.last(actions)
      assert counters.attempts == 0
    end
  end

  describe "5.2 values one after another, in increasing order" do
    test "5.5 {3, 7}: branch 5.5 is 3 reports invalid -> stop it, start 5.5 keep only {7}, 2 attempts" do
      {nb, _} = new()
      {nb, _} = Search.report(nb, 0, {:calm, calm(%{{:cell, 5, 5} => [3, 7]}), 4})
      {nb, actions} = Search.report(nb, 1, {:invalid, 3})

      assert actions == [{:stop, 1}, {:start, 2, 0, [Order.keep_only({:cell, 5, 5}, [7])]}]
      assert nb.counters.attempts == 2
    end
  end

  describe "5.3 going back one level" do
    test "2.5 is 1 and 2.5 is 6 both invalid -> drop 5.5 is 3, start 5.5 is 7" do
      {nb, _} = new()
      {nb, _} = Search.report(nb, 0, {:calm, calm(%{{:cell, 5, 5} => [3, 7]}), 4})
      # Branch 1 (5.5 is 3) reaches calm and chooses 2.5 {1, 6}.
      {nb, actions} = Search.report(nb, 1, {:calm, calm(%{{:cell, 2, 5} => [1, 6]}), 2})
      assert actions == [{:start, 2, 1, [Order.keep_only({:cell, 2, 5}, [1])]}]

      {nb, actions} = Search.report(nb, 2, {:invalid, 1})
      assert actions == [{:stop, 2}, {:start, 3, 1, [Order.keep_only({:cell, 2, 5}, [6])]}]

      {nb, actions} = Search.report(nb, 3, {:invalid, 1})

      assert actions == [
               {:stop, 3},
               {:stop, 1},
               {:start, 4, 0, [Order.keep_only({:cell, 5, 5}, [7])]}
             ]

      assert nb.counters.attempts == 4
    end
  end

  describe "5.4 the counters" do
    test "start calm after 4 waves, 5.5 is 3 invalid after 3, 5.5 is 7 solved after 5" do
      {nb, _} = new()
      {nb, _} = Search.report(nb, 0, {:calm, calm(%{{:cell, 5, 5} => [3, 7]}), 4})
      {nb, _} = Search.report(nb, 1, {:invalid, 3})
      {_nb, actions} = Search.report(nb, 2, {:solved, calm(%{}), 5})

      assert {:answer, {:solution, _grid, counters}} = List.last(actions)
      assert counters.attempts == 2
      assert counters.dropped == 1
      assert counters.total_waves == 12
      assert counters.winning_waves == 9
      assert counters.deepest == 1
      assert counters.dropped_branches == [%{tried: {{:cell, 5, 5}, 3}, depth: 1, waves: 3}]
    end
  end

  describe "5.5 the final answers" do
    test "a branch reports solved -> solution with its grid and counters, and every living branch stopped" do
      {nb, _} = new()
      {nb, _} = Search.report(nb, 0, {:calm, calm(%{{:cell, 5, 5} => [3, 7]}), 4})
      solved = calm(%{})
      {nb, actions} = Search.report(nb, 1, {:solved, solved, 2})

      # The parent (0) is still alive, waiting; it is stopped, and so is the winner.
      assert actions == [{:stop, 0}, {:stop, 1}, {:answer, {:solution, solved, nb.counters}}]
      assert MapSet.size(nb.alive) == 0
    end

    test "the starting branch fails -> no solution with its counters" do
      {_nb, actions} = Search.report(elem(new(), 0), 0, {:invalid, 1})
      assert [{:stop, 0}, {:answer, {:no_solution, counters}}] = actions
      assert counters.attempts == 0
      assert counters.dropped == 1
      assert counters.total_waves == 1
    end
  end

  describe "5.9 the limit of attempts (calculation)" do
    test "budget 1: the second attempt is refused -> limit reached, counters at 1 attempt, no grid" do
      {nb, _} = Search.start(Sudoku.cells(), index(), budget: 1)
      {nb, _} = Search.report(nb, 0, {:calm, calm(%{{:cell, 5, 5} => [3, 7]}), 4})
      {_nb, actions} = Search.report(nb, 1, {:invalid, 3})

      assert [{:stop, 1}, {:stop, 0}, {:answer, {:limit_reached, counters}}] = actions
      assert counters.attempts == 1
    end
  end
end
