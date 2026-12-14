defmodule CSP.Propagation.Move do
  @moduledoc "Move mode: the first waiting cause is taken alone, one move per wave (design D20)."
  @behaviour CSP.Propagation

  @impl true
  def take(causes), do: CSP.Causes.take_first(causes)
end
