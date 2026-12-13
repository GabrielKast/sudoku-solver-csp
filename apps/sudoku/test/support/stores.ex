defmodule Sudoku.TestStores do
  @moduledoc """
  Builds Sudoku grids (stores) for tests: every cell open with 1 to 9, except
  the given states, and the given cells marked as changed.
  """

  alias CSP.{CellState, Store}

  def store(states, changed \\ []) do
    base = Map.new(Sudoku.cells(), &{&1, CellState.new(1..9)})
    Store.new(Map.merge(base, Map.new(states)), changed)
  end

  def rules, do: Sudoku.rules()
  def index, do: CSP.Index.build(Sudoku.model())

  def run(store), do: CSP.Interpreter.run(store, rules(), index())
end
