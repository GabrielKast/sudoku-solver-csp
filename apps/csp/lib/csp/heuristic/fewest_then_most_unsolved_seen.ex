defmodule CSP.Heuristic.FewestThenMostUnsolvedSeen do
  @moduledoc """
  The classic choice rule (design D14): the cell with the fewest candidates;
  on a tie, the one that sees the most unsolved cells; on a further tie, the
  first one in the cells' order.
  """

  @behaviour CSP.Heuristic

  @impl true
  def choose(store, index, cells) do
    case CSP.Heuristic.open_cells(store, index, cells) do
      [] -> nil
      open -> Enum.min_by(open, &{&1.count, -&1.unsolved_seen, &1.position}).cell
    end
  end
end
