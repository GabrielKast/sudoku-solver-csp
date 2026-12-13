defmodule CSP.Interpretation do
  @moduledoc """
  What the interpreter returns for one grid (design D6, D7):

  - `verdict`: `:orders` (there are orders for the next wave), `:calm`,
    `:invalid` or `:solved`;
  - `orders`: the next orders (empty unless the verdict is `:orders`);
  - `rechecked`: the groups the interpreter re-checked, so that tests can
    see it (task 2.7).
  """

  @enforce_keys [:verdict, :orders, :rechecked]
  defstruct [:verdict, :orders, :rechecked]

  @type verdict :: :orders | :calm | :invalid | :solved
  @type t :: %__MODULE__{verdict: verdict(), orders: [CSP.Order.t()], rechecked: [term()]}
end
