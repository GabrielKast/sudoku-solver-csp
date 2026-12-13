defmodule CSP.Cell do
  @moduledoc """
  A cell, in two layers (design D1):

  - a calculation, `react/4`: (the cell's name and state, a wave) -> (its
    new state, its announcement). It holds all the cell's reasoning;
  - a process (a GenServer) started with the cell's name and starting state
    only. It waits for a wave, runs `react/4`, sends the announcement to
    whoever sent the wave, keeps the new state, and waits again.

  A wave is the message `{:wave, sender, number, labelled_orders}`. The cell
  answers `{:event, %CSP.Event{}}` to `sender`. The cell is not told at start
  whom to answer: it knows nothing about its surroundings (design D5).

  A cell is linked to the process that starts it (its receiver, design
  D11). Rule (user, 2026-12-13): a receiver is always stopped with the reason
  `:shutdown`, which the link passes on to its cells. A receiver that stopped
  with the reason `:normal` would leave its cells running.
  """

  use GenServer

  alias CSP.{CellState, Event, LabelledOrder}

  # Calculation layer

  @doc """
  Runs one wave on a cell: keeps the orders that carry the cell's name,
  applies them, and returns the new state with the announcement.
  """
  @spec react(term(), CellState.t(), non_neg_integer(), [LabelledOrder.t()]) ::
          {CellState.t(), Event.t()}
  def react(name, %CellState{} = state, wave, labelled_orders) do
    mine =
      for %LabelledOrder{order: order, recipients: to} <- labelled_orders, name in to, do: order

    new_state = CellState.apply_orders(state, mine)
    {new_state, %Event{cell: name, wave: wave, changed: new_state != state, state: new_state}}
  end

  # Process layer

  @doc "Starts a cell process, linked to the caller."
  @spec start_link(term(), CellState.t()) :: GenServer.on_start()
  def start_link(name, %CellState{} = state), do: GenServer.start_link(__MODULE__, {name, state})

  @doc "Sends a wave to a cell, without waiting for its answer."
  @spec send_wave(pid(), pid(), non_neg_integer(), [LabelledOrder.t()]) :: :ok
  def send_wave(cell, sender, number, labelled_orders) do
    send(cell, {:wave, sender, number, labelled_orders})
    :ok
  end

  @impl true
  def init({name, state}), do: {:ok, {name, state}}

  @impl true
  def handle_info({:wave, sender, number, labelled_orders}, {name, state}) do
    {new_state, event} = react(name, state, number, labelled_orders)
    send(sender, {:event, event})
    {:noreply, {name, new_state}}
  end
end
