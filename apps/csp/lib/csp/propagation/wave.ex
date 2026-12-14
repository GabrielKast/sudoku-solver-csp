defmodule CSP.Propagation.Wave do
  @moduledoc "Wave mode: every waiting cause is taken at once (design D20)."
  @behaviour CSP.Propagation

  @impl true
  def take(causes), do: CSP.Causes.take_all(causes)
end
