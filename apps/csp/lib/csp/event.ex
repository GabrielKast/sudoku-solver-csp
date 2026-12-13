defmodule CSP.Event do
  @moduledoc """
  The announcement a cell sends once per wave (design D3): its name, the
  wave it answers, whether it changed during that wave, and its complete
  current state. (Named "event", the literature's word; unlike a classic
  event, it is also sent when nothing changed.)
  """

  @enforce_keys [:cell, :wave, :changed, :state]
  defstruct [:cell, :wave, :changed, :state]

  @type t :: %__MODULE__{
          cell: term(),
          wave: non_neg_integer(),
          changed: boolean(),
          state: CSP.CellState.t()
        }
end
