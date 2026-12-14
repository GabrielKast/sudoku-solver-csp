defmodule CSP.CellAttachmentTest do
  use ExUnit.Case, async: true

  alias CSP.{Cell, CellState}

  # A stand-in receiver: starts one cell attached to it, hands its pid to the
  # test, then waits; on the message :finish, it ends normally by itself.
  defp stand_in_with_cell do
    test = self()

    stand_in =
      spawn(fn ->
        {:ok, cell} = Cell.start_link({:cell, 3, 8}, CellState.new([4, 7]))
        send(test, {:cell, cell})

        receive do
          :finish -> :ok
        end
      end)

    assert_receive {:cell, cell}
    {stand_in, cell}
  end

  test "when the receiver is stopped with :shutdown, its cell stops too" do
    {stand_in, cell} = stand_in_with_cell()
    ref = Process.monitor(cell)

    Process.exit(stand_in, :shutdown)

    # A generous wait: the whole suite runs many processes at once.
    assert_receive {:DOWN, ^ref, :process, ^cell, :shutdown}, 2_000
    refute Process.alive?(cell)
  end

  test "why the rule exists: a receiver that ends normally leaves its cell running" do
    {stand_in, cell} = stand_in_with_cell()
    ref = Process.monitor(stand_in)

    send(stand_in, :finish)

    assert_receive {:DOWN, ^ref, :process, ^stand_in, :normal}
    assert Process.alive?(cell)

    # Clean up the orphan this test made on purpose.
    GenServer.stop(cell)
  end
end
