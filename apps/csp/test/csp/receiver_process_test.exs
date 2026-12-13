defmodule CSP.ReceiverProcessTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Receiver}

  @abc [
    {"A", CellState.new([1, 2])},
    {"B", CellState.new([1, 2])},
    {"C", CellState.new([1, 2, 3])}
  ]

  setup do
    # The receiver is linked to the test; stopping it with :shutdown must not stop the test.
    Process.flag(:trap_exit, true)
    :ok
  end

  test "a branch for A, B, C runs 3 cells; stopping the receiver stops them all" do
    {:ok, receiver} = Receiver.start_link(@abc)
    cells = Receiver.cell_pids(receiver)

    assert Enum.map(cells, &elem(&1, 0)) == ["A", "B", "C"]
    assert Enum.all?(cells, fn {_, pid} -> Process.alive?(pid) end)

    refs = for {_, pid} <- cells, do: Process.monitor(pid)
    Receiver.stop(receiver)

    for ref <- refs, do: assert_receive({:DOWN, ^ref, :process, _, :shutdown})
    refute Enum.any?(cells, fn {_, pid} -> Process.alive?(pid) end)
  end

  @abc_rule CSP.Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])

  test "first wave: the first grid given to the interpreter lists A, B and C as changed" do
    {:ok, receiver} = Receiver.start_link(@abc, rules: [@abc_rule], observer: self())
    assert_receive {:grid, ^receiver, 1, grid}
    assert grid.changed == MapSet.new(["A", "B", "C"])
    assert CSP.Store.cell(grid, "C") == CellState.new([1, 2, 3])
  end

  test "A, B, C -> calm, C solved with 3, A and B still {1, 2}" do
    {:ok, receiver} = Receiver.start_link(@abc, rules: [@abc_rule])
    assert_receive {:outcome, ^receiver, :calm, grid, waves}
    assert CSP.Store.cell(grid, "C") == CellState.solved(3)
    assert CSP.Store.cell(grid, "A") == CellState.new([1, 2])
    assert CSP.Store.cell(grid, "B") == CellState.new([1, 2])
    # Wave 1 reads; wave 2 carries "C: keep only {3}"; C changed and is solved,
    # so wave 3 carries "remove {3} in A B C, except C", which changes nothing.
    assert waves == 3
  end
end
