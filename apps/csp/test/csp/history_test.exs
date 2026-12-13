defmodule CSP.HistoryTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, History, Store}

  test "branch 2, wave 3 is recorded with that label, and read back in wave order" do
    {:ok, history} = History.start_link()
    label = %{branch: 2, parent: 0, tried: {"A", 2}}
    grid = fn n -> Store.new(%{"A" => CellState.new(1..n)}, []) end

    History.record(history, label, 3, grid.(1))
    History.record(history, label, 1, grid.(3))
    History.record(history, label, 2, grid.(2))

    assert History.branches(history) == [label]
    assert History.grids(history, 2) == [{1, grid.(3)}, {2, grid.(2)}, {3, grid.(1)}]
    assert History.grids(history, 7) == []
  end
end
