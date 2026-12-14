defmodule Sudoku.PropagationTest do
  @moduledoc """
  The propagation modes on the hard grid of `CLAUDE.md` (change
  add-move-propagation-mode, tasks 3.1 to 3.4; spec propagation-modes).
  Seen through the observer: `{:causes_taken, receiver, wave, causes}`.
  """

  use ExUnit.Case, async: true

  import Sudoku.TestStores
  alias CSP.{Causes, CellState, Interpreter, Order, Store}

  @moduletag timeout: 120_000

  @hard "080200400570000100002300000820090005000715000700020041000006700003000018007009050"

  # Solves with an observer and returns the answer and the branches' events:
  # %{receiver => %{label:, takes: [causes], grids: %{wave => grid}}}.
  defp observe(opts) do
    answer = Sudoku.solve(@hard, Keyword.put(opts, :observer, self()))
    {answer, collect(%{})}
  end

  defp collect(acc) do
    receive do
      {:branch_started, r, label, _} ->
        collect(Map.put(acc, r, %{label: label, takes: [], grids: %{}}))

      {:causes_taken, r, _wave, causes} ->
        collect(update_in(acc[r].takes, &(&1 ++ [causes])))

      {:grid, r, wave, grid} ->
        collect(put_in(acc[r].grids[wave], grid))
    after
      0 -> acc
    end
  end

  defp start(branches), do: Enum.find_value(branches, fn {_, b} -> b.label.branch == 0 && b end)

  test "the start of the hard grid: the queue holds the 27 givens, then every other cell, in the cells' order" do
    {{:solution, _, _}, branches} = observe([])
    {:ok, model} = Sudoku.Text.read(@hard)
    givens = Sudoku.cells() |> Enum.filter(&Map.has_key?(CSP.Model.starting_values(model), &1))
    others = Sudoku.cells() -- givens

    [first | _] = start(branches).takes
    assert Enum.take(first, 3) == [{:cell, 1, 2}, {:cell, 1, 4}, {:cell, 1, 7}]
    assert first == givens ++ others
    assert length(givens) == 27
  end

  test "one given at a time: in move mode the first wave after the start is the move of 1.2 (fixed with 8)" do
    {{:solution, _, _}, branches} = observe(propagation: :move)
    branch = start(branches)

    assert [[{:cell, 1, 2}] | _] = branch.takes
    before = branch.grids[1]
    after_move = branch.grids[2]

    # Exactly the open cells of row 1, column 2 and block 1 lost the 8, nothing else.
    groups =
      Enum.uniq(
        for(c <- 1..9, do: {:cell, 1, c}) ++
          for(r <- 1..9, do: {:cell, r, 2}) ++ for(r <- 1..3, c <- 1..3, do: {:cell, r, c})
      )

    open = Enum.reject(groups, &CellState.fixed?(Store.cell(before, &1)))
    assert after_move.changed == MapSet.new(open)

    for cell <- open do
      assert Store.cell(after_move, cell).candidates ==
               MapSet.delete(Store.cell(before, cell).candidates, 8)
    end
  end

  test "a placement is taken before a waiting removal: the next move is 6.3's, fix 5 with its removals" do
    grid =
      store(%{
        {:cell, 1, 1} => CellState.new([1, 3, 6, 9]),
        {:cell, 2, 3} => CellState.new([4, 6, 9]),
        {:cell, 6, 3} => CellState.new([5])
      })

    # 1.1 has just been taken; 2.3 waits; the move of 1.1 made 6.3 fall to 5.
    causes = Causes.add(Causes.new(), [{:cell, 2, 3}], grid) |> Causes.add([{:cell, 6, 3}], grid)
    assert {[{:cell, 6, 3}], _} = CSP.Propagation.Move.take(causes)

    assert Interpreter.run(grid, [{:cell, 6, 3}], rules(), index()).orders == [
             Order.fix({:cell, 6, 3}, 5),
             Order.remove([5], [{:row, 6}, {:column, 3}, {:block, 4}], [{:cell, 6, 3}])
           ]
  end

  test "asking for move mode: every branch takes one cause per wave" do
    {{:solution, _, counters}, branches} = observe(propagation: :move)
    assert counters.attempts > 0
    assert map_size(branches) == counters.attempts + 1

    for {_, branch} <- branches, taken <- branch.takes, do: assert(length(taken) <= 1)
  end

  test "default mode: every branch takes every waiting cause at once (wave mode)" do
    {{:solution, _, _}, branches} = observe([])
    assert length(hd(start(branches).takes)) == 81

    for {_, branch} <- branches, [taken | _] = branch.takes, branch.label.tried != :start do
      # An attempt's queue starts empty: its first wave changed the tried cell only.
      {cell, _value} = branch.label.tried
      assert taken == [cell]
    end
  end

  test "an attempt's queue starts with the tried cell alone, in move mode too" do
    {{:solution, _, _}, branches} = observe(propagation: :move)

    for {_, branch} <- branches, branch.label.tried != :start do
      {cell, _value} = branch.label.tried
      assert hd(branch.takes) == [cell]
    end
  end

  test "both modes give the same final answer and the same solution on the 84 test grids" do
    results =
      Sudoku.TestGrids.all()
      |> Task.async_stream(
        fn entry ->
          {entry, Sudoku.solve(entry.puzzle), Sudoku.solve(entry.puzzle, propagation: :move)}
        end,
        timeout: :infinity
      )
      |> Enum.map(fn {:ok, result} -> result end)

    assert length(results) == 84

    for {entry, wave, move} <- results do
      where = "#{entry.file}:#{entry.line}"
      assert elem(wave, 0) == elem(move, 0), where

      case {wave, move} do
        {{:solution, a, _}, {:solution, b, _}} ->
          assert line(a) == line(b), where
          assert Sudoku.Checker.check(entry.puzzle, line(b)) == :ok, where

        _ ->
          :ok
      end
    end
  end

  defp line(grid),
    do: Enum.map_join(Sudoku.cells(), &Integer.to_string(Store.cell(grid, &1).value))
end
