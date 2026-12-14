defmodule CSP.PropagationTest do
  @moduledoc """
  The propagation modes on problems that are not Sudoku (change
  add-move-propagation-mode, tasks 3.1 to 3.3; spec propagation-modes).
  """

  use ExUnit.Case, async: true

  alias CSP.{Causes, CellState, Propagation, Receiver, Rule, Store}

  setup do
    Process.flag(:trap_exit, true)
    :ok
  end

  defp grid(cells), do: Store.new(Map.new(cells, fn {n, s} -> {n, s} end), [])

  describe "the modes" do
    test "the option names a module: wave, move" do
      assert Propagation.module(:wave) == Propagation.Wave
      assert Propagation.module(:move) == Propagation.Move
    end

    test "wave mode takes every waiting cause, move mode the first one" do
      g = grid([{"A", CellState.new([1, 2])}, {"B", CellState.fixed(3)}])
      causes = Causes.add(Causes.new(), ["A", "B"], g)

      assert {["B", "A"], rest} = Propagation.Wave.take(causes)
      assert Causes.empty?(rest)
      assert {["B"], rest} = Propagation.Move.take(causes)
      assert Causes.to_list(rest) == ["A"]
    end

    test "the causes of a move go to the back of their kind" do
      # 1.4 and 1.7 are fixed givens waiting; the move of 1.2 made 1.1 and
      # 2.3 lose a candidate, each keeping several.
      g =
        grid([
          {"1.4", CellState.fixed(2)},
          {"1.7", CellState.fixed(4)},
          {"1.1", CellState.new([1, 3, 6, 9])},
          {"2.3", CellState.new([4, 6, 9])}
        ])

      causes = Causes.add(Causes.new(), ["1.4", "1.7"], g) |> Causes.add(["1.1", "2.3"], g)

      assert Causes.to_list(causes) == ["1.4", "1.7", "1.1", "2.3"]
      assert {["1.4"], _} = Propagation.Move.take(causes)
    end
  end

  @abc_rule Rule.exactly_once("A B C", ["A", "B", "C"], [1, 2, 3])
  @abc [
    {"A", CellState.new([1, 2])},
    {"B", CellState.new([1, 2])},
    {"C", CellState.new([1, 2, 3])}
  ]

  defp takes(receiver) do
    receive do
      {:causes_taken, ^receiver, _wave, taken} -> [taken | takes(receiver)]
    after
      0 -> []
    end
  end

  for mode <- [:wave, :move] do
    test "a problem with no given, #{mode} mode: the queue starts with A, B, C; C is fixed with 3 by the waves" do
      {:ok, receiver} =
        Receiver.start_link(@abc,
          rules: [@abc_rule],
          propagation: unquote(mode),
          observer: self()
        )

      assert_receive {:outcome, ^receiver, :calm, grid, _waves}
      assert Store.cell(grid, "C") == CellState.fixed(3)
      assert Store.cell(grid, "A") == CellState.new([1, 2])

      [first | _] = takes(receiver)

      case unquote(mode) do
        :wave -> assert first == ["A", "B", "C"]
        :move -> assert first == ["A"]
      end
    end
  end

  test "a cause with nothing to do sends no wave: the next cause is taken" do
    # A is fixed with 6 and no other cell has the 6; B and C give nothing
    # under "no value twice".
    cells = [
      {"A", CellState.fixed(6)},
      {"B", CellState.new([1, 2])},
      {"C", CellState.new([1, 2])}
    ]

    {:ok, receiver} =
      Receiver.start_link(cells,
        rules: [Rule.new("A B C", :all_different, ["A", "B", "C"])],
        propagation: :move,
        observer: self()
      )

    # Only the first wave, which reads the starting states, is ever sent.
    assert_receive {:outcome, ^receiver, :calm, _grid, 1}
    assert takes(receiver) == [["A"], ["B"], ["C"]]
  end
end
