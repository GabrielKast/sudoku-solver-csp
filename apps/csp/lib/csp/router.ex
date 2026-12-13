defmodule CSP.Router do
  @moduledoc """
  The addresser (the user's word; module named "router"): labels each order
  with its recipients (design D4). It turns the groups named by an order
  into the cells of those groups, minus the exceptions, using the index
  only. An order aimed at one cell is passed through with that cell alone.

  It applies no rule and never reads the grid: its only inputs are the
  orders and the index.
  """

  alias CSP.{Index, LabelledOrder, Order}

  @doc "Labels every order of a wave with its recipients."
  @spec label([Order.t()], Index.t()) :: [LabelledOrder.t()]
  def label(orders, %Index{} = index), do: Enum.map(orders, &label_one(&1, index))

  defp label_one(%Order{target: {:cell, cell}} = order, _index),
    do: %LabelledOrder{order: order, recipients: [cell]}

  defp label_one(%Order{target: {:groups, groups, except}} = order, index) do
    recipients =
      groups
      |> Enum.flat_map(&Index.cells_in(index, &1))
      |> Enum.uniq()
      |> Enum.reject(&(&1 in except))

    %LabelledOrder{order: order, recipients: recipients}
  end
end
