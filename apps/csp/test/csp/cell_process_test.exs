defmodule CSP.CellProcessTest do
  use ExUnit.Case, async: true

  alias CSP.{Cell, CellState, Event}

  test "3.8 {4, 7}, a wave with no order -> 3.8: not changed, not fixed, candidates {4, 7}" do
    {:ok, cell} = Cell.start_link({:cell, 3, 8}, CellState.new([4, 7]))
    Cell.send_wave(cell, self(), 1, [])

    assert_receive {:event, %Event{cell: {:cell, 3, 8}, wave: 1, changed: false, state: state}}
    refute CellState.fixed?(state)
    assert state.candidates == MapSet.new([4, 7])
  end

  defp labelled(order, recipients), do: %CSP.LabelledOrder{order: order, recipients: recipients}

  defp wave(name, state, orders) do
    {:ok, cell} = Cell.start_link(name, state)
    Cell.send_wave(cell, self(), 1, orders)
    assert_receive {:event, %Event{cell: ^name} = event}
    # Exactly one announcement per wave.
    refute_receive {:event, _}, 50
    event
  end

  defp remove_7,
    do:
      labelled(CSP.Order.remove([7], [:some_group]), [
        {:cell, 3, 1},
        {:cell, 3, 8},
        {:cell, 5, 4}
      ])

  test "3.1 {2, 7, 9}, wave remove 7 -> 3.1, 3.8, 5.4 -> changed, {2, 9}" do
    event = wave({:cell, 3, 1}, CellState.new([2, 7, 9]), [remove_7()])
    assert event.changed
    assert event.state == CellState.new([2, 9])
  end

  test "9.9 fixed with 1, no order with its name -> not changed, fixed with 1" do
    event = wave({:cell, 9, 9}, CellState.fixed(1), [remove_7()])
    refute event.changed
    assert event.state == CellState.fixed(1)
  end

  test "6.6 {4, 7} ignores an order that does not carry its name" do
    event = wave({:cell, 6, 6}, CellState.new([4, 7]), [remove_7()])
    refute event.changed
    assert event.state == CellState.new([4, 7])
  end

  test "5.5 {2, 3, 7}, remove 7 -> 5.5 and remove 2 -> 5.5, 5.6 -> one single announcement, one candidate left, 3, not fixed" do
    orders = [
      labelled(CSP.Order.remove([7], [:g1]), [{:cell, 5, 5}]),
      labelled(CSP.Order.remove([2], [:g2]), [{:cell, 5, 5}, {:cell, 5, 6}])
    ]

    event = wave({:cell, 5, 5}, CellState.new([2, 3, 7]), orders)
    assert event.changed
    assert event.state == CellState.new([3])
    refute CellState.fixed?(event.state)
  end

  test "the same with a cell named A: the cell needs no Sudoku" do
    orders = [labelled(CSP.Order.remove([1], ["A B C"], ["B"]), ["A", "C"])]
    event = wave("A", CellState.new([1, 2]), orders)
    assert event.changed
    assert event.state == CellState.new([2])
  end

  test "3.8 {4, 7, 9} keeps its state from one wave to the next" do
    name = {:cell, 3, 8}
    {:ok, cell} = Cell.start_link(name, CellState.new([4, 7, 9]))

    Cell.send_wave(cell, self(), 1, [labelled(CSP.Order.remove([9], [:g]), [name])])
    assert_receive {:event, %Event{wave: 1, changed: true, state: state1}}
    assert state1 == CellState.new([4, 7])

    Cell.send_wave(cell, self(), 2, [labelled(CSP.Order.remove([7], [:g]), [name])])
    assert_receive {:event, %Event{wave: 2, changed: true, state: state2}}
    assert state2 == CellState.new([4])

    Cell.send_wave(cell, self(), 3, [labelled(CSP.Order.fix(name, 4), [name])])
    assert_receive {:event, %Event{wave: 3, changed: true, state: state3}}
    assert state3 == CellState.fixed(4)
  end
end
