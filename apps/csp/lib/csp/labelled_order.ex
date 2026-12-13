defmodule CSP.LabelledOrder do
  @moduledoc """
  An order labelled with the cells it applies to (design D4). The original
  order is kept intact (e.g. "remove {7} in row 3, column 4 and block 2,
  except 3.4"), next to its `recipients`. A wave is a list of labelled orders.
  """

  @enforce_keys [:order, :recipients]
  defstruct [:order, :recipients]

  @type t :: %__MODULE__{order: CSP.Order.t(), recipients: [term()]}
end
