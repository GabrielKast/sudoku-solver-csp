defmodule CSP.ReceiverCountTest do
  use ExUnit.Case, async: true

  alias CSP.{CellState, Event, Receiver, Store}

  defp event(cell, changed, state),
    do: %Event{cell: cell, wave: 1, changed: changed, state: state}

  test "80 announcements out of 81 -> wait; the 81st -> the grid" do
    cells = for r <- 1..9, c <- 1..9, do: {:cell, r, c}
    [last | first_80] = Enum.shuffle(cells)
    events = Map.new(first_80, &{&1, event(&1, false, CellState.new(1..9))})

    assert Receiver.count(events, 81) == :wait

    events = Map.put(events, last, event(last, true, CellState.solved(4)))
    assert {:complete, %Store{} = grid} = Receiver.count(events, 81)
    assert map_size(grid.cells) == 81
    assert Store.cell(grid, last) == CellState.solved(4)
    assert grid.changed == MapSet.new([last])
  end

  test "the announcements of A, B, C in another order give the same grid" do
    a = event("A", false, CellState.new([1, 2]))
    b = event("B", false, CellState.new([1, 2]))
    c = event("C", true, CellState.solved(3))

    complete = fn list -> Receiver.count(Enum.into(list, %{}, &{&1.cell, &1}), 3) end

    assert {:complete, grid} = complete.([a, b, c])
    assert complete.([c, a, b]) == {:complete, grid}
    assert grid.changed == MapSet.new(["C"])
  end
end
