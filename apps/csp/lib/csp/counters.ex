defmodule CSP.Counters do
  @moduledoc """
  The counters (the user's word, "compteurs"; design D12): what can be
  counted simply during a solve. Filled by the tree of attempts and returned
  with every final answer except "model error". New fields can be added
  without changing the rest of the solver.

  - `attempts`: branches created by the tree (the starting branch excluded);
  - `dropped`: branches dropped as invalid;
  - `total_waves`: waves over all branches;
  - `winning_waves`: waves on the path from the start to the solution;
  - `deepest`: the deepest level reached in the tree (start = 0);
  - `dropped_branches`: for each dropped branch, `%{tried: {cell, value} |
    :start, depth: n, waves: n}`, in the order they were dropped.
  """

  defstruct attempts: 0,
            dropped: 0,
            total_waves: 0,
            winning_waves: nil,
            deepest: 0,
            dropped_branches: []

  @type t :: %__MODULE__{}
end
