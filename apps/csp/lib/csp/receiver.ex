defmodule CSP.Receiver do
  @moduledoc """
  The receiver of a branch (design D5), in two layers like a cell:

  - a calculation, `count/2`: (the announcements received so far for the
    current wave, the number of cells) -> `:wait`, or `{:complete, grid}`
    with the grid rebuilt from the announcements alone and the cells that
    changed;
  - a process (a GenServer) that starts the cells of its branch, linked to
    it, from a list of cell states, then runs the waves.

  The loop of waves (design D5, D6, D7, D17): the first wave reads the
  cells' starting states (it carries no order, or the `:first_orders` of an
  attempt), every cell being counted as changed. After each wave, the cells
  that changed are added to the queue of causes (`CSP.Causes`); every
  waiting cause is taken (wave mode) and given to the interpreter with the
  grid; its orders go through the router as the next wave. The waves end
  when the interpreter says invalid or solved, or calm with no cause left
  waiting. The receiver then sends
  `{:outcome, receiver, verdict, grid, waves}` to whoever started the branch
  (`waves` counts every wave sent, the first one included), and waits.

  Announcements are kept in a map `cell => event`, so a cell counts once;
  an announcement for another wave than the current one is ignored.

  A receiver is always stopped with the reason `:shutdown`, so that its
  cells stop with it (design D11).
  """

  use GenServer

  alias CSP.{Causes, Cell, CellState, Event, Index, Interpreter, Model, Router, Store}

  # Calculation layer

  @doc "Closes a wave only when every cell has answered."
  @spec count(%{term() => Event.t()}, non_neg_integer()) :: :wait | {:complete, Store.t()}
  def count(events, cell_count) when map_size(events) < cell_count, do: :wait

  def count(events, _cell_count) do
    cells = Map.new(events, fn {cell, %Event{state: state}} -> {cell, state} end)
    changed = for {cell, %Event{changed: true}} <- events, do: cell
    {:complete, Store.new(cells, changed)}
  end

  # Process layer

  @doc """
  Starts a branch: a receiver linked to the caller, which starts one cell
  per `{name, state}` of `cells`, each linked to the receiver, and runs the
  waves.

  Options:
  - `:rules` (default `[]`) and `:index` (default: built from the cells and
    the rules);
  - `:report_to`: who receives the outcome (default: the caller);
  - `:first_orders`: orders carried by the first wave (default `[]`). A
    branch that tries a value starts from a copy of its parent's states,
    and its first wave carries "cell: keep only {value}" (design D9; user,
    2026-12-13, task 4.5);
  - `:label`: the branch's label, given by the tree (design D10), e.g.
    `%{branch: 2, parent: 0, tried: {cell, 7}}` (default `nil`);
  - `:history`: a `CSP.History` to which each rebuilt grid is published with
    the branch label and wave number, without waiting (default: none; the
    receiver then does nothing). The copy wave is not published;
  - `:observer`: a process that receives `{:branch_started, receiver, label,
    cell_pids}` once its cells are started, then `{:grid, receiver, wave,
    grid}` for each rebuilt grid, without the receiver waiting for it
    (default: none).
  """
  @spec start_link([{term(), CellState.t()}], keyword()) :: GenServer.on_start()
  def start_link(cells, opts \\ []) do
    opts = Keyword.put_new(opts, :report_to, self())
    GenServer.start_link(__MODULE__, {cells, opts})
  end

  @doc "Stops a branch: the receiver and, through their links, its cells."
  @spec stop(pid()) :: :ok
  def stop(receiver), do: GenServer.stop(receiver, :shutdown)

  @doc """
  Asks for the states of the branch's cells, to copy them (design D9). Once
  the waves have ended, the receiver sends its cells a wave with no order and
  answers `{:states, ref, states}` to `reply_to`, with `states` as a list of
  `{name, state}` in the cells' order. This reading wave is not reported as
  an outcome nor sent to the observer. Returns `ref`.
  """
  @spec request_states(pid(), pid()) :: reference()
  def request_states(receiver, reply_to \\ self()) do
    ref = make_ref()
    send(receiver, {:request_states, reply_to, ref})
    ref
  end

  @doc "The cell processes of the branch, as `{name, pid}` (for tests)."
  @spec cell_pids(pid()) :: [{term(), pid()}]
  def cell_pids(receiver), do: GenServer.call(receiver, :cell_pids)

  @impl true
  def init({cells, opts}) do
    rules = Keyword.get(opts, :rules, [])

    index =
      Keyword.get_lazy(opts, :index, fn ->
        Index.build(Model.new(Enum.map(cells, fn {n, s} -> {n, s.candidates} end), %{}, rules))
      end)

    pids =
      for {name, %CellState{} = state} <- cells do
        {:ok, pid} = Cell.start_link(name, state)
        {name, pid}
      end

    if observer = Keyword.get(opts, :observer),
      do:
        send(
          observer,
          {:branch_started, self(), Keyword.get(opts, :label), Enum.map(pids, &elem(&1, 1))}
        )

    state = %{
      cells: pids,
      label: Keyword.get(opts, :label),
      history: Keyword.get(opts, :history),
      rules: rules,
      index: index,
      report_to: Keyword.fetch!(opts, :report_to),
      observer: Keyword.get(opts, :observer),
      first_orders: Keyword.get(opts, :first_orders, []),
      causes: Causes.new(),
      wave: 0,
      events: %{},
      running: true,
      copying: nil
    }

    {:ok, state, {:continue, :first_wave}}
  end

  @impl true
  def handle_continue(:first_wave, state),
    do: {:noreply, send_wave(state, Router.label(state.first_orders, state.index))}

  @impl true
  def handle_call(:cell_pids, _from, state), do: {:reply, state.cells, state}

  @impl true
  def handle_info({:event, %Event{wave: wave} = event}, %{wave: wave, running: true} = state) do
    events = Map.put(state.events, event.cell, event)

    case count(events, length(state.cells)) do
      :wait -> {:noreply, %{state | events: events}}
      {:complete, grid} -> {:noreply, close_wave(grid, %{state | events: %{}})}
    end
  end

  def handle_info({:event, %Event{wave: wave} = event}, %{wave: wave, copying: {to, ref}} = state) do
    events = Map.put(state.events, event.cell, event)

    case count(events, length(state.cells)) do
      :wait ->
        {:noreply, %{state | events: events}}

      {:complete, grid} ->
        send(
          to,
          {:states, ref, for({name, _} <- state.cells, do: {name, Store.cell(grid, name)})}
        )

        {:noreply, %{state | events: %{}, copying: nil}}
    end
  end

  # An announcement for another wave, or after the waves have ended.
  def handle_info({:event, %Event{}}, state), do: {:noreply, state}

  def handle_info({:request_states, to, ref}, %{running: false, copying: nil} = state) do
    {:noreply, send_wave(%{state | copying: {to, ref}}, [])}
  end

  defp close_wave(grid, state) do
    # The first wave only reads the starting states: every cell counts as changed.
    grid = if state.wave == 1, do: %{grid | changed: MapSet.new(Map.keys(grid.cells))}, else: grid
    if state.observer, do: send(state.observer, {:grid, self(), state.wave, grid})
    if state.history, do: CSP.History.record(state.history, state.label, state.wave, grid)

    next_causes(grid, Causes.add(state.causes, Enum.sort(grid.changed), grid), state)
  end

  # Takes the waiting causes (wave mode: all of them) and runs the
  # interpreter on them. Causes that give no order send no wave: the next
  # ones are taken, until the queue is empty (design D17, D18).
  defp next_causes(grid, causes, state) do
    {taken, rest} = Causes.take_all(causes)
    interpretation = Interpreter.run(grid, taken, state.rules, state.index)

    case interpretation.verdict do
      :orders ->
        send_wave(%{state | causes: rest}, Router.label(interpretation.orders, state.index))

      :calm ->
        if Causes.empty?(rest),
          do: report(state, :calm, grid),
          else: next_causes(grid, rest, state)

      verdict ->
        report(state, verdict, grid)
    end
  end

  defp report(state, verdict, grid) do
    send(state.report_to, {:outcome, self(), verdict, grid, state.wave})
    %{state | running: false}
  end

  defp send_wave(state, labelled_orders) do
    number = state.wave + 1
    for {_, pid} <- state.cells, do: Cell.send_wave(pid, self(), number, labelled_orders)
    %{state | wave: number}
  end
end
