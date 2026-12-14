defmodule CSP.LabelsTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias CSP.{Model, Rule, Solver}

  # A {1, 2}, B {1, 3}, C {1, 3}, each pair "no value twice". The tree tries
  # A = 1 first, which forces B = 3 and C = 3: a dead end. Then A = 2.
  defp one_dead_end do
    Model.new([{"A", [1, 2]}, {"B", [1, 3]}, {"C", [1, 3]}], %{}, [
      Rule.new("A B", :all_different, ["A", "B"]),
      Rule.new("A C", :all_different, ["A", "C"]),
      Rule.new("B C", :all_different, ["B", "C"])
    ])
  end

  defp labels do
    receive do
      {:branch_started, _receiver, label, _cells} -> [label | labels()]
    after
      0 -> []
    end
  end

  test "a solve with one dead end: \"A is 1\" and \"A is 2\" are both children of the start", %{
    propagation: propagation
  } do
    assert {:solution, _grid, counters} =
             Solver.solve(one_dead_end(), observer: self(), propagation: propagation)

    assert counters.dropped == 1

    [start, a1, a2 | _] = labels()
    assert start == %{branch: 0, parent: nil, tried: :start}
    assert a1 == %{branch: 1, parent: 0, tried: {"A", 1}}
    assert a2 == %{branch: 2, parent: 0, tried: {"A", 2}}
  end
end
