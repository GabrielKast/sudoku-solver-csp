defmodule Sudoku.SearchStopTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.{Index, Model, Search}
  alias Sudoku.{TestGrids, Text}

  setup %{propagation: propagation} do
    Process.flag(:trap_exit, true)
    [_, grid2] = TestGrids.load("norvig.txt")
    {:ok, model} = Text.read(grid2.puzzle)
    %{model: model, opts: [propagation: propagation]}
  end

  defp start_tree(model, opts) do
    {:ok, tree} =
      Search.start_link(
        Model.starting_states(model),
        Model.rules(model),
        Index.build(model),
        [observer: self()] ++ opts
      )

    tree
  end

  # Monitors every receiver and cell started so far (a process already dead
  # gives :DOWN with :noproc). Returns %{receiver_ref => {receiver, cell_refs}}.
  defp watch_new_branches(acc) do
    receive do
      {:branch_started, receiver, _label, cells} ->
        refs = Enum.map(cells, &Process.monitor/1)
        watch_new_branches(Map.put(acc, Process.monitor(receiver), {receiver, refs}))
    after
      0 -> acc
    end
  end

  defp assert_all_down(branches) do
    for {rref, {_receiver, crefs}} <- branches, ref <- [rref | crefs] do
      assert_receive {:DOWN, ^ref, :process, _, reason}, 5_000
      assert reason in [:shutdown, :noproc, :killed]
    end
  end

  # Waits for the answer while monitoring every branch as it starts.
  defp collect_until_answer(tree, acc, dropped_before_answer) do
    receive do
      {:branch_started, receiver, _label, cells} ->
        refs = Enum.map(cells, &Process.monitor/1)
        acc = Map.put(acc, Process.monitor(receiver), {receiver, refs})
        collect_until_answer(tree, acc, dropped_before_answer)

      {:DOWN, ref, :process, _, :shutdown} when is_map_key(acc, ref) ->
        collect_until_answer(tree, acc, [ref | dropped_before_answer])

      {:search_answer, ^tree, answer} ->
        {answer, acc, dropped_before_answer}
    after
      30_000 -> flunk("no answer")
    end
  end

  test "5.7 a dropped branch: its receiver and its 81 cells stop, and the tree goes on", %{
    model: model,
    opts: opts
  } do
    tree = start_tree(model, opts)
    {answer, branches, dropped} = collect_until_answer(tree, %{}, [])

    assert {:solution, _grid, counters} = answer
    assert counters.dropped > 0
    # Branches were stopped while the solve went on, before the answer.
    assert length(dropped) >= counters.dropped

    for rref <- dropped do
      {_receiver, crefs} = Map.fetch!(branches, rref)
      assert length(crefs) == 81

      for ref <- crefs do
        assert_receive {:DOWN, ^ref, :process, _, reason}, 5_000
        assert reason in [:shutdown, :noproc]
      end
    end
  end

  test "5.8 after a solution, no cell and no receiver is running", %{model: model, opts: opts} do
    tree = start_tree(model, opts)
    {answer, branches, dropped} = collect_until_answer(tree, %{}, [])
    assert {:solution, _, _} = answer
    branches = watch_new_branches(branches)
    assert_all_down(Map.drop(branches, dropped))
    assert_receive {:EXIT, ^tree, :normal}, 5_000
  end

  test "5.8 the tree fails during a solve: no cell and no receiver is left running", %{
    model: model,
    opts: opts
  } do
    tree = start_tree(model, opts)
    assert_receive {:branch_started, receiver, _label, cells}, 5_000
    branches = %{Process.monitor(receiver) => {receiver, Enum.map(cells, &Process.monitor/1)}}

    Process.exit(tree, :kill)
    assert_receive {:EXIT, ^tree, :killed}, 5_000

    branches = watch_new_branches(branches)
    assert_all_down(branches)
  end

  test "5.10 a request to stop from outside -> interrupted, with counters and no grid; nothing left running",
       %{model: model, opts: opts} do
    tree = start_tree(model, opts)
    assert_receive {:branch_started, receiver, _label, cells}, 5_000
    branches = %{Process.monitor(receiver) => {receiver, Enum.map(cells, &Process.monitor/1)}}

    Search.interrupt(tree)

    assert_receive {:search_answer, ^tree, {:interrupted, %CSP.Counters{}}}, 5_000
    assert_receive {:EXIT, ^tree, :normal}, 5_000
    branches = watch_new_branches(branches)
    assert_all_down(branches)
  end
end
