defmodule Sudoku.TraceTest do
  # Every test runs once per propagation mode (task 3.5).
  use ExUnit.Case, async: true, parameterize: [%{propagation: :wave}, %{propagation: :move}]

  alias Sudoku.{Checker, TestGrids, Trace}

  # An independent replayer, written from the viewer's format 1.3 (its
  # schema and README), sharing no code with Sudoku.Trace. A cell holds
  # {:given, v}, {:value, v} or {:candidates, list}. It fails on what the
  # viewer rejects: a step on a given cell, a candidate step or a try on a
  # cell holding a digit; and on an assign of a cell already holding a digit,
  # which the solver never means to write. A branch is replayed from the grid before it with
  # its try placed, and changes nothing on its line.
  defp replay(%{puzzle: puzzle, steps: steps}) do
    start =
      for {row, r} <- Enum.with_index(puzzle), {v, c} <- Enum.with_index(row), into: %{} do
        {{r, c}, if(v == 0, do: {:candidates, Enum.to_list(1..9)}, else: {:given, v})}
      end

    play(start, steps)
  end

  defp play(grid, steps) do
    Enum.reduce(steps, grid, fn step, grid ->
      step = Map.new(step)

      case step.type do
        "branch" ->
          try = Map.new(step.try)
          cell = {try.row, try.col}
          assert match?({:candidates, _}, grid[cell]), "try on a digit: #{inspect(try)}"
          assert step.outcome in ["invalid", "exhausted", "stopped"]
          play(Map.put(grid, cell, {:value, try.value}), step.steps)
          grid

        type ->
          cell = {step.row, step.col}
          refute match?({:given, _}, grid[cell]), "step on a given cell: #{inspect(step)}"

          assert match?({:candidates, _}, grid[cell]), "#{type} on a digit: #{inspect(step)}"

          case type do
            "assign" -> Map.put(grid, cell, {:value, step.value})
            _ -> Map.put(grid, cell, {:candidates, step.candidates})
          end
      end
    end)
  end

  defp line(grid) do
    for r <- 0..8, c <- 0..8, into: "" do
      case grid[{r, c}] do
        {:given, v} -> Integer.to_string(v)
        {:value, v} -> Integer.to_string(v)
        {:candidates, _} -> "0"
      end
    end
  end

  # Every step at any depth.
  defp all_steps(steps),
    do:
      Enum.flat_map(
        steps,
        &if(&1[:type] == "branch", do: [&1 | all_steps(&1[:steps])], else: [&1])
      )

  setup_all do
    [grid1, grid2] = TestGrids.load("norvig.txt")
    [two_fives, malformed] = TestGrids.load("derived.txt")
    [hard | _] = TestGrids.load("exchange_hard.txt")
    %{grid1: grid1, grid2: grid2, two_fives: two_fives, malformed: malformed, hard: hard}
  end

  test "the hard example: main line with two failed attempts hung where tried", %{
    hard: hard,
    propagation: propagation
  } do
    {{:solution, _, counters}, trace} = Trace.solve(hard.puzzle, propagation: propagation)
    assert trace.result == "solved"
    assert line(replay(trace)) == hard.solution

    shape =
      for step <- trace.steps, step[:type] == "branch" or step[:attempt] do
        if step[:type] == "branch",
          do: {:branch, step[:try], step[:outcome]},
          else: {:attempt, step[:row], step[:col], step[:value]}
      end

    assert shape == [
             {:branch, [row: 0, col: 2, value: 6], "invalid"},
             {:attempt, 0, 2, 9},
             {:branch, [row: 3, col: 5, value: 3], "invalid"},
             {:attempt, 3, 5, 4}
           ]

    assert counters.attempts == 4
  end

  test "a deep solve: every attempt appears once, no undo steps", %{
    grid2: grid2,
    propagation: propagation
  } do
    {{:solution, _, counters}, trace} = Trace.solve(grid2.puzzle, propagation: propagation)
    assert Checker.check(grid2.puzzle, line(replay(trace))) == :ok

    steps = all_steps(trace.steps)
    branches = Enum.count(steps, &(&1[:type] == "branch"))
    attempts = Enum.count(steps, &(&1[:attempt] == true))
    assert branches + attempts == counters.attempts
    refute Enum.any?(steps, &(&1[:type] in ["unassign", "restoreCandidate"]))
    # Nested variations exist on this grid.
    assert Enum.any?(steps, &(&1[:outcome] == "exhausted"))
  end

  test "waves are numbered along each line, from 1, without going down", %{
    hard: hard,
    propagation: propagation
  } do
    {_, trace} = Trace.solve(hard.puzzle, propagation: propagation)

    check = fn check, steps ->
      waves = for s <- steps, s[:type] != "branch", do: s[:wave]
      assert hd(waves) == 1
      assert waves == Enum.sort(waves)
      for s <- steps, s[:type] == "branch", s[:steps] != [], do: check.(check, s[:steps])
    end

    check.(check, trace.steps)
  end

  test "a grid solved by waves alone: no branch, no attempt", %{
    grid1: grid1,
    propagation: propagation
  } do
    {{:solution, _, %{attempts: 0}}, trace} = Trace.solve(grid1.puzzle, propagation: propagation)
    refute Enum.any?(trace.steps, &(&1[:type] == "branch" or &1[:attempt]))
    assert line(replay(trace)) == grid1.solution
  end

  test "no solution: result noSolution", %{two_fives: two_fives, propagation: propagation} do
    {{:no_solution, _}, trace} = Trace.solve(two_fives.puzzle, propagation: propagation)
    assert trace.result == "noSolution"
    replay(trace)
  end

  test "limit reached: result stopped, the attempt cut short marked stopped", %{
    grid2: grid2,
    propagation: propagation
  } do
    {{:limit_reached, %{attempts: 20}}, trace} =
      Trace.solve(grid2.puzzle, budget: 20, propagation: propagation)

    assert trace.result == "stopped"
    steps = all_steps(trace.steps)
    assert Enum.count(steps, &(&1[:type] == "branch")) == 20
    assert Enum.any?(steps, &(&1[:outcome] == "stopped"))
    replay(trace)
  end

  test "model error: no trace", %{malformed: malformed, propagation: propagation} do
    assert {{:model_error, _}, nil} = Trace.solve(malformed.puzzle, propagation: propagation)
  end

  test "the JSON reads back as the viewer's 1.3 document", %{hard: hard, propagation: propagation} do
    {_, trace} = Trace.solve(hard.puzzle, propagation: propagation)
    doc = JSON.decode!(Trace.to_json(trace))

    assert doc["version"] == "1.3"
    assert doc["result"] == "solved"
    assert doc["puzzle"] == trace.puzzle
    assert length(doc["steps"]) == length(trace.steps)

    branch = Enum.find(doc["steps"], &(&1["type"] == "branch"))
    assert branch["try"] == %{"row" => 0, "col" => 2, "value" => 6}

    assert length(branch["steps"]) ==
             length(Enum.find(trace.steps, &(&1[:type] == "branch"))[:steps])
  end

  test "one candidate left, then fix: two rows, eliminateCandidate down to the value, then assign",
       %{grid1: grid1, propagation: propagation} do
    {{:solution, _, %{attempts: 0}}, trace} = Trace.solve(grid1.puzzle, propagation: propagation)
    steps = all_steps(trace.steps)
    assigns = for s <- steps, s[:type] == "assign", do: s
    assert assigns != []

    for a <- assigns do
      down_to_value =
        Enum.find(steps, fn s ->
          s[:type] == "eliminateCandidate" and s[:row] == a[:row] and s[:col] == a[:col] and
            s[:candidates] == [a[:value]]
        end)

      assert down_to_value, "no eliminateCandidate to [#{a[:value]}] before #{inspect(a)}"
      assert down_to_value[:wave] < a[:wave]
    end
  end
end
