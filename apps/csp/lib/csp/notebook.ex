defmodule CSP.Notebook do
  @moduledoc """
  The tree's notebook (design D13): for each branch, its parent, its depth,
  the value it tries, its waves, and, once it has reached calm, the cell it
  chose and the values still to try; plus the branches alive, the next
  branch number and the counters.

  Branches are numbered: 0 is the starting branch.
  """

  defstruct branches: %{},
            alive: MapSet.new(),
            next_id: 1,
            counters: %CSP.Counters{},
            cells: [],
            index: nil,
            heuristic: nil,
            budget: :infinity

  @type branch :: %{
          parent: non_neg_integer() | nil,
          depth: non_neg_integer(),
          tried: {term(), term()} | :start,
          waves: non_neg_integer(),
          choice: nil | %{cell: term(), remaining: [term()]}
        }

  @type t :: %__MODULE__{}
end
