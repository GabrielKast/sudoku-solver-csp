defmodule CSP.History do
  @moduledoc """
  The history (design D10): a separate process that records each grid with
  its branch label and wave number. The solver never waits for it nor reads
  from it, and works the same without it. The records form a tree: each
  label names its parent branch.

  Uses: replaying a solve wave by wave, finding where a grid became invalid,
  checking that candidates only shrink from one grid to the next.
  """

  use GenServer

  @doc "Starts a history, linked to the caller."
  def start_link(opts \\ []), do: GenServer.start_link(__MODULE__, :ok, opts)

  @doc "Records a grid, without waiting (used by the receivers)."
  @spec record(pid(), map(), non_neg_integer(), CSP.Store.t()) :: :ok
  def record(history, label, wave, grid) do
    send(history, {:record, label, wave, grid})
    :ok
  end

  @doc "The labels of every branch recorded, in branch order."
  def branches(history), do: GenServer.call(history, :branches)

  @doc "The grids of one branch (by number), as `{wave, grid}`, in wave order."
  def grids(history, branch), do: GenServer.call(history, {:grids, branch})

  @impl true
  def init(:ok), do: {:ok, %{labels: %{}, grids: %{}}}

  @impl true
  def handle_info({:record, %{branch: branch} = label, wave, grid}, state) do
    {:noreply,
     %{
       state
       | labels: Map.put(state.labels, branch, label),
         grids: Map.update(state.grids, branch, [{wave, grid}], &[{wave, grid} | &1])
     }}
  end

  @impl true
  def handle_call(:branches, _from, state),
    do: {:reply, state.labels |> Enum.sort() |> Enum.map(&elem(&1, 1)), state}

  def handle_call({:grids, branch}, _from, state),
    do: {:reply, state.grids |> Map.get(branch, []) |> Enum.sort_by(&elem(&1, 0)), state}
end
