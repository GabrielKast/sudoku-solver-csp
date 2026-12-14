defmodule CSP.Search do
  @moduledoc """
  The tree of attempts (design D8, D11-D14), in two layers. This module is
  the calculation layer: it takes the notebook and what a branch just
  reported, and returns the new notebook and the actions to carry out.

  Reports from a branch: `{:calm, grid, waves}`, `{:invalid, waves}` or
  `{:solved, grid, waves}`.

  Actions:
  - `{:start, child, parent, first_orders}`: start branch `child` from a
    copy of branch `parent`'s cells (`parent` is `nil` for the starting
    branch), its first wave carrying `first_orders`;
  - `{:stop, branch}`: stop a branch (its receiver, and its cells with it);
  - `{:answer, answer}`: the final answer, `{:solution, grid, counters}`,
    `{:no_solution, counters}`, `{:limit_reached, counters}` or
    `{:interrupted, counters}`.

  How the tree goes (design D13, D14): a value is tried only when a branch
  reaches calm without a solution; the cell is chosen by the choice rule;
  its values are tried one at a time, in increasing order, each in its own
  branch, and each new branch counts as one attempt; when every value of a
  cell has failed, the branch that chose that cell fails in turn; when the
  starting branch fails, the answer is "no solution". After a final answer,
  every branch still alive is stopped, the winning one included.

  The process layer (task 5.6) carries out these actions. It starts each
  branch's receiver linked to itself (design D11), so that if the tree
  fails, every receiver and cell stops with it. It traps exits, so that
  stopping a branch with `:shutdown` does not stop the tree; any other exit
  of a receiver makes the tree fail. To copy a branch, it asks the branch's
  receiver for its cells' states (`CSP.Receiver.request_states/2`) and
  starts the new branch from them. Each branch gets a label, `%{branch: id,
  parent: id | nil, tried: {cell, value} | :start}` (design D10), given to
  its receiver. After the final answer, sent as
  `{:search_answer, tree, answer}` to whoever started the tree, the tree
  ends.
  """

  use GenServer

  alias CSP.{Heuristic, Notebook, Order, Receiver, Store}

  @doc """
  A new notebook, and the action that starts the starting branch.

  Options: `:heuristic` (default `CSP.Heuristic.default/0`); `:budget`, the
  number of attempts allowed (default `:infinity`). When the tree would make
  one attempt more than the budget, the answer is `{:limit_reached,
  counters}`, with no grid (design D12).
  """
  def start(cells, index, opts \\ []) do
    notebook = %Notebook{
      cells: cells,
      index: index,
      heuristic: Keyword.get(opts, :heuristic, Heuristic.default()),
      budget: Keyword.get(opts, :budget, :infinity),
      branches: %{0 => %{parent: nil, depth: 0, tried: :start, waves: 0, choice: nil}},
      alive: MapSet.new([0])
    }

    {notebook, [{:start, 0, nil, []}]}
  end

  @doc "What the tree does when branch `id` reports."
  def report(%Notebook{} = nb, id, {:solved, grid, waves}) do
    nb = record_waves(nb, id, waves)
    counters = %{nb.counters | winning_waves: path_waves(nb, id)}
    finish(%{nb | counters: counters}, {:solution, grid, counters})
  end

  def report(%Notebook{} = nb, id, {:calm, %Store{} = grid, waves}) do
    nb = record_waves(nb, id, waves)
    cell = Heuristic.choose(nb.heuristic, grid, nb.index, nb.cells)
    [first | rest] = grid |> Store.cell(cell) |> Map.fetch!(:candidates) |> Enum.sort()
    nb = put_in(nb.branches[id].choice, %{cell: cell, remaining: rest})
    try_value(nb, id, cell, first)
  end

  def report(%Notebook{} = nb, id, {:invalid, waves}) do
    nb |> record_waves(id, waves) |> fail(id, [])
  end

  @doc "A request to stop from outside: answer \"interrupted\" and stop every branch."
  def on_interrupt(%Notebook{} = nb), do: finish(nb, {:interrupted, nb.counters})

  # Branch `id` failed: drop it, then try the next value of its parent's
  # cell, or let the parent fail in turn.
  defp fail(nb, id, actions) do
    branch = nb.branches[id]
    entry = %{tried: branch.tried, depth: branch.depth, waves: branch.waves}

    nb = %{
      nb
      | alive: MapSet.delete(nb.alive, id),
        counters: %{
          nb.counters
          | dropped: nb.counters.dropped + 1,
            dropped_branches: nb.counters.dropped_branches ++ [entry]
        }
    }

    actions = actions ++ [{:stop, id}]

    case branch.parent do
      nil ->
        {nb, actions ++ [{:answer, {:no_solution, nb.counters}}]}

      parent ->
        case nb.branches[parent].choice do
          %{cell: cell, remaining: [next | rest]} ->
            nb = put_in(nb.branches[parent].choice.remaining, rest)
            {nb, more} = try_value(nb, parent, cell, next)
            {nb, actions ++ more}

          %{remaining: []} ->
            fail(nb, parent, actions)
        end
    end
  end

  defp try_value(%Notebook{budget: budget, counters: %{attempts: budget}} = nb, _, _, _),
    do: finish(nb, {:limit_reached, nb.counters})

  defp try_value(nb, parent, cell, value) do
    child = nb.next_id
    depth = nb.branches[parent].depth + 1

    nb = %{
      nb
      | next_id: child + 1,
        alive: MapSet.put(nb.alive, child),
        branches:
          Map.put(nb.branches, child, %{
            parent: parent,
            depth: depth,
            tried: {cell, value},
            waves: 0,
            choice: nil
          }),
        counters: %{
          nb.counters
          | attempts: nb.counters.attempts + 1,
            deepest: max(nb.counters.deepest, depth)
        }
    }

    {nb, [{:start, child, parent, [Order.keep_only(cell, [value])]}]}
  end

  defp finish(nb, answer) do
    stops = for id <- Enum.sort(nb.alive), do: {:stop, id}
    {%{nb | alive: MapSet.new()}, stops ++ [{:answer, answer}]}
  end

  defp record_waves(nb, id, waves) do
    nb = put_in(nb.branches[id].waves, waves)
    %{nb | counters: %{nb.counters | total_waves: nb.counters.total_waves + waves}}
  end

  defp path_waves(_nb, nil), do: 0
  defp path_waves(nb, id), do: nb.branches[id].waves + path_waves(nb, nb.branches[id].parent)

  # Process layer

  @doc """
  Starts the tree of attempts, linked to the caller.

  - `starting_states`: the starting branch's `{cell, state}` list, in the
    cells' order;
  - `rules`, `index`: shared by every branch;
  - options: `:heuristic`, `:budget`, `:report_to` (default: the caller),
    `:observer`, `:history` and `:propagation` (passed to every receiver;
    the same mode for every branch, design D20).

  The starting branch counts every cell as a cause; an attempt branch starts
  with an empty queue, filled by the changes of its first wave (design D21).
  """
  def start_link(starting_states, rules, index, opts \\ []) do
    opts = Keyword.put_new(opts, :report_to, self())
    GenServer.start_link(__MODULE__, {starting_states, rules, index, opts})
  end

  @impl true
  def init({starting_states, rules, index, opts}) do
    Process.flag(:trap_exit, true)
    cells = Enum.map(starting_states, &elem(&1, 0))
    {nb, actions} = start(cells, index, Keyword.take(opts, [:heuristic, :budget]))

    state = %{
      nb: nb,
      starting_states: starting_states,
      rules: rules,
      index: index,
      report_to: Keyword.fetch!(opts, :report_to),
      observer: Keyword.get(opts, :observer),
      history: Keyword.get(opts, :history),
      propagation: Keyword.get(opts, :propagation, :wave),
      receivers: %{},
      ids: %{},
      copies: %{}
    }

    {:ok, state, {:continue, {:carry_out, actions}}}
  end

  @doc "Asks a running tree to stop; it answers `{:interrupted, counters}`."
  def interrupt(tree) when is_pid(tree) do
    send(tree, :interrupt)
    :ok
  end

  @impl true
  def handle_continue({:carry_out, actions}, state), do: carry_out(actions, state)

  @impl true
  def handle_info({:outcome, receiver, verdict, grid, waves}, state) do
    case Map.fetch(state.ids, receiver) do
      {:ok, id} ->
        report =
          case verdict do
            :calm -> {:calm, grid, waves}
            :solved -> {:solved, grid, waves}
            :invalid -> {:invalid, waves}
          end

        {nb, actions} = report(state.nb, id, report)
        carry_out(actions, %{state | nb: nb})

      :error ->
        {:noreply, state}
    end
  end

  def handle_info(:interrupt, state) do
    {nb, actions} = on_interrupt(state.nb)
    carry_out(actions, %{state | nb: nb})
  end

  def handle_info({:states, ref, states}, state) do
    {{child, orders}, copies} = Map.pop(state.copies, ref)
    {:noreply, start_branch(child, states, orders, %{state | copies: copies})}
  end

  def handle_info({:EXIT, _pid, :shutdown}, state), do: {:noreply, state}
  def handle_info({:EXIT, _pid, :normal}, state), do: {:noreply, state}
  def handle_info({:EXIT, _pid, reason}, state), do: {:stop, reason, state}

  defp carry_out([], state), do: {:noreply, state}

  defp carry_out([{:start, 0, nil, orders} | rest], state),
    do: carry_out(rest, start_branch(0, state.starting_states, orders, state))

  defp carry_out([{:start, child, parent, orders} | rest], state) do
    ref = Receiver.request_states(Map.fetch!(state.receivers, parent))
    carry_out(rest, %{state | copies: Map.put(state.copies, ref, {child, orders})})
  end

  defp carry_out([{:stop, id} | rest], state) do
    {receiver, receivers} = Map.pop(state.receivers, id)
    if receiver, do: Receiver.stop(receiver)
    carry_out(rest, %{state | receivers: receivers, ids: Map.delete(state.ids, receiver)})
  end

  defp carry_out([{:answer, answer} | _], state) do
    send(state.report_to, {:search_answer, self(), answer})
    {:stop, :normal, state}
  end

  defp start_branch(id, states, orders, state) do
    branch = state.nb.branches[id]

    {:ok, receiver} =
      Receiver.start_link(states,
        label: %{branch: id, parent: branch.parent, tried: branch.tried},
        rules: state.rules,
        index: state.index,
        first_orders: orders,
        first_wave: if(id == 0, do: :every_cell, else: :changes),
        propagation: state.propagation,
        observer: state.observer,
        history: state.history
      )

    %{
      state
      | receivers: Map.put(state.receivers, id, receiver),
        ids: Map.put(state.ids, receiver, id)
    }
  end
end
