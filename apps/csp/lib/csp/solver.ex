defmodule CSP.Solver do
  @moduledoc """
  The solver's front door (design D12, D15): runs the entrance check once;
  if it finds problems, answers `{:model_error, problems}` and starts
  nothing; otherwise starts the tree of attempts on the model's starting
  states.

  Final answers: `{:solution, grid, counters}`, `{:no_solution, counters}`,
  `{:limit_reached, counters}`, `{:interrupted, counters}` or
  `{:model_error, problems}`.

  Options are passed to the tree: `:heuristic`, `:budget`, `:observer`,
  `:history`, and `:propagation` (`:wave`, the default, or `:move`; see
  `CSP.Propagation`).
  """

  alias CSP.{Index, Model, ModelCheck, Search}

  @doc "Solves a model and waits for the final answer."
  def solve(%Model{} = model, opts \\ []) do
    case start(model, opts) do
      {:ok, tree} ->
        receive do
          {:search_answer, ^tree, answer} -> answer
        end

      {:model_error, _} = error ->
        error
    end
  end

  @doc """
  Starts a solve without waiting: `{:ok, tree}`, after which the caller
  receives `{:search_answer, tree, answer}` (and may call
  `CSP.Search.interrupt(tree)`), or `{:model_error, problems}`.
  """
  def start(%Model{} = model, opts \\ []) do
    case ModelCheck.check(model) do
      :ok ->
        Search.start_link(
          Model.starting_states(model),
          Model.rules(model),
          Index.build(model),
          opts
        )

      {:error, problems} ->
        {:model_error, problems}
    end
  end
end
