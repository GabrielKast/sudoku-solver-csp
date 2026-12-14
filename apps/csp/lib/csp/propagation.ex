defmodule CSP.Propagation do
  @moduledoc """
  A propagation mode (design D20; user, 2026-12-14, Q4): which waiting
  causes are taken from the queue of causes (`CSP.Causes`) to make the next
  wave. Each mode is a module that implements this behaviour, like the
  choice rule, so that a mode can be replaced alone; the solver is given
  the mode to use with the option `propagation: :wave | :move`.

  Modes:

  - `CSP.Propagation.Wave` (`:wave`, the default): every waiting cause at
    once; each wave carries everything that follows from the previous one;
  - `CSP.Propagation.Move` (`:move`): the first waiting cause alone; each
    wave is one move, one cause and its consequences.

  A mode knows nothing about Sudoku, nor about the grid: it only chooses
  among the waiting causes.
  """

  alias CSP.Causes

  @doc "Takes the causes for the next wave, and returns them with the rest of the queue."
  @callback take(Causes.t()) :: {[term()], Causes.t()}

  @doc "The module of a mode: `:wave`, `:move`, or a module given as is."
  @spec module(atom()) :: module()
  def module(:wave), do: CSP.Propagation.Wave
  def module(:move), do: CSP.Propagation.Move
  def module(mode) when is_atom(mode), do: mode
end
