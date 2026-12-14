defmodule Sudoku.Trace do
  @moduledoc """
  Turns a solve's history into a trace for the Sudoku Replay Viewer
  (`/home/g/wks/sudoku-viewer`, format 1.3): a starting grid (`puzzle`), a
  `result`, and the MAIN LINE of steps, where each failed attempt hangs as a
  `branch` step, as variations in chess. Rows and columns count from 0.

  - The main line is the path from the start to the solution: the waves of
    the starting branch, then each attempt that worked (an `assign` with
    `attempt: true`) and its waves. Without a solution, the main line is the
    starting branch only.
  - A `branch` step is a failed attempt: `try` (the cell and value tried),
    `outcome`, and its own `steps`, starting from the grid where it was tried
    with the try placed (the try is not repeated). Its own failed attempts
    are nested branches. A branch changes nothing on its line.
  - Outcomes: `invalid` (the interpreter judged its last grid invalid),
    `exhausted` (it reached calm and every value tried inside it failed),
    `stopped` (the solve ended inside it: limit reached or interrupted).
  - `wave`: waves are numbered along their line, counting only the waves
    that changed something; they restart at 1 inside each branch.

  A wave becomes the steps of the cells it changed, row by row. This module
  only reads the history; the solver is unchanged.
  """

  alias CSP.{CellState, History, Index, Interpreter, Model, Store}

  @full MapSet.new(1..9)
  @schema "https://gabrielkast.github.io/sudoku-replay-viewer/schema/trace.schema.json"

  @doc """
  Solves a grid written as one line with a history plugged in, and returns
  `{answer, trace}`, or `{answer, nil}` for a model error.
  """
  def solve(line, opts \\ []) do
    {answer, trace, _microseconds} = timed_solve(line, opts)
    {answer, trace}
  end

  @doc """
  Like `solve/2`, plus the time the solve itself took, in microseconds
  (from the call to the final answer; building the trace is not counted).
  """
  def timed_solve(line, opts \\ []) do
    {:ok, history} = History.start_link()

    {microseconds, answer} =
      :timer.tc(fn -> Sudoku.solve(line, Keyword.put(opts, :history, history)) end)

    trace =
      case answer do
        {:model_error, _} ->
          nil

        _ ->
          branches =
            for label <- History.branches(history),
                do: {label, for({_, grid} <- History.grids(history, label.branch), do: grid)}

          build(line, branches, answer)
      end

    GenServer.stop(history)
    {answer, trace, microseconds}
  end

  @doc """
  Builds the trace from the starting line, the recorded branches
  (`[{label, [grid]}]`, in branch order, each branch's grids in wave order)
  and the solver's answer.
  """
  def build(line, branches, answer) do
    {:ok, model} = Sudoku.Text.read(line)
    givens = Model.starting_values(model)

    tree = %{
      branches: Map.new(branches, fn {label, grids} -> {label.branch, {label, grids}} end),
      children:
        branches
        |> Enum.map(&elem(&1, 0))
        |> Enum.reject(&(&1.parent == nil))
        |> Enum.group_by(& &1.parent, & &1.branch)
        |> Map.new(fn {parent, ids} -> {parent, Enum.sort(ids)} end),
      givens: givens,
      rules: Model.rules(model),
      index: Index.build(model),
      last: branches |> Enum.map(&elem(&1, 0).branch) |> Enum.max(),
      stopped?: elem(answer, 0) in [:limit_reached, :interrupted]
    }

    main =
      case answer do
        {:solution, grid, _} ->
          {winner, _} =
            Enum.find(branches, fn {_, grids} -> grids != [] and same?(List.last(grids), grid) end)

          path(tree, winner.branch)

        _ ->
          [0]
      end

    %{puzzle: puzzle(givens), result: result(answer), steps: main_line(tree, main)}
  end

  defp result({:solution, _, _}), do: "solved"
  defp result({:no_solution, _}), do: "noSolution"
  defp result(_), do: "stopped"

  # The branch numbers from the start (0) down to `id`.
  defp path(tree, id) do
    {label, _} = tree.branches[id]
    if label.parent == nil, do: [id], else: path(tree, label.parent) ++ [id]
  end

  # The main line: each branch of the path in turn; after a branch's waves,
  # its failed children (every child but the next one on the path).
  defp main_line(tree, path) do
    nexts = tl(path) ++ [nil]

    {_, _, steps} =
      path
      |> Enum.zip(nexts)
      |> Enum.reduce({start_view(tree.givens), 0, []}, fn {id, next}, {view, wave, acc} ->
        {label, grids} = tree.branches[id]
        {view, wave, waves} = waves(view, grids, wave, tree.givens, label.tried)

        failed =
          for child <- Map.get(tree.children, id, []),
              child != next,
              do: branch_step(tree, child, view)

        {view, wave, [failed, waves | acc]}
      end)

    steps |> Enum.reverse() |> Enum.concat()
  end

  # The steps of successive grids, from a view, numbering the waves that
  # changed something from `wave + 1`. On the main line, the step placing the
  # value an attempt tried is marked `attempt: true`.
  defp waves(view, grids, wave, givens, tried) do
    {view, wave, acc} =
      Enum.reduce(grids, {view, wave, []}, fn grid, {before, wave, acc} ->
        next = view(grid)

        case diff(before, next, givens) do
          [] -> {next, wave, acc}
          steps -> {next, wave + 1, [Enum.map(steps, &mark(&1, wave + 1, tried)) | acc]}
        end
      end)

    {view, wave, acc |> Enum.reverse() |> Enum.concat()}
  end

  defp mark(step, wave, tried) do
    step = step ++ [wave: wave]

    case tried do
      {{:cell, r, c}, v} ->
        if step[:type] == "assign" and step[:row] == r - 1 and step[:col] == c - 1 and
             step[:value] == v,
           do: step ++ [attempt: true],
           else: step

      :start ->
        step
    end
  end

  # A failed attempt, tried from `view` (its parent's calm grid). Its first
  # grid is the parent's grid with the try placed; its steps start after it.
  # The engine leaves the tried cell with one candidate and fixes it on the
  # next move (design D21); the viewer has already placed it with the `try`,
  # so the picture starts with it placed and that fix gives no step.
  defp branch_step(tree, id, view) do
    {label, grids} = tree.branches[id]
    {{:cell, r, c} = cell, v} = label.tried

    {inner, view} =
      case grids do
        [first | rest] ->
          start = Map.put(view(first), cell, {:value, v})
          {view, _, steps} = waves(start, rest, 0, tree.givens, :start)
          {steps, view}

        [] ->
          {[], Map.put(view, cell, {:value, v})}
      end

    children = Map.get(tree.children, id, [])
    nested = for child <- children, do: branch_step(tree, child, view)

    [
      type: "branch",
      try: [row: r - 1, col: c - 1, value: v],
      outcome: outcome(tree, id, grids, children),
      steps: inner ++ nested
    ]
  end

  defp outcome(tree, _id, grids, []) do
    invalid? =
      grids != [] and
        Interpreter.run(List.last(grids), tree.rules, tree.index).verdict == :invalid

    if invalid?, do: "invalid", else: "stopped"
  end

  defp outcome(tree, id, _grids, _children) do
    if tree.stopped? and id in path(tree, tree.last), do: "stopped", else: "exhausted"
  end

  # What the viewer shows for a cell: {:value, v} or {:candidates, set}.
  defp view(%Store{cells: cells}) do
    Map.new(cells, fn
      {cell, %CellState{value: nil, candidates: set}} -> {cell, {:candidates, set}}
      {cell, %CellState{value: v}} -> {cell, {:value, v}}
    end)
  end

  defp start_view(givens) do
    Map.new(Sudoku.cells(), fn cell ->
      case givens do
        %{^cell => v} -> {cell, {:value, v}}
        _ -> {cell, {:candidates, @full}}
      end
    end)
  end

  # The steps that take the viewer from one picture to the next, row by row.
  # A given cell never changes and is never touched.
  defp diff(before, next, givens) do
    for cell <- Sudoku.cells(), not Map.has_key?(givens, cell), reduce: [] do
      acc -> Enum.reverse(change(cell, before[cell], next[cell]), acc)
    end
    |> Enum.reverse()
  end

  defp change(_, same, same), do: []
  defp change(cell, {:candidates, _}, {:value, v}), do: [step("assign", cell, value: v)]

  defp change(cell, {:candidates, old}, {:candidates, new}) do
    type = if MapSet.subset?(new, old), do: "eliminateCandidate", else: "restoreCandidate"
    [step(type, cell, candidates: Enum.sort(new))]
  end

  # Within one line, a cell only loses candidates and a solved cell keeps its
  # value (checked by the history's tests), so no other change can occur.

  defp step(type, {:cell, r, c}, more), do: [type: type, row: r - 1, col: c - 1] ++ more

  defp same?(%Store{cells: a}, %Store{cells: b}), do: a == b

  defp puzzle(givens) do
    for r <- 1..9, do: for(c <- 1..9, do: Map.get(givens, {:cell, r, c}, 0))
  end

  @doc """
  Writes a trace as viewer JSON: one cell step per line, keys in a fixed
  order, branches opened on their own lines and indented.
  """
  def to_json(%{puzzle: puzzle, result: result, steps: steps}) do
    rows = Enum.map_join(puzzle, ",\n", &("    " <> JSON.encode!(&1)))

    """
    {
      "$schema": #{JSON.encode!(@schema)},
      "version": "1.3",
      "result": #{JSON.encode!(result)},
      "puzzle": [
    #{rows}
      ],
      "steps": #{steps(steps, "  ")}
    }
    """
  end

  defp steps([], _), do: "[]"

  defp steps(list, indent) do
    inner = indent <> "  "
    "[\n" <> Enum.map_join(list, ",\n", &(inner <> value(&1, inner))) <> "\n" <> indent <> "]"
  end

  defp value([{:type, "branch"} | _] = branch, indent) do
    "{\"type\": \"branch\", \"try\": #{object(branch[:try])}, " <>
      "\"outcome\": #{JSON.encode!(branch[:outcome])},\n" <>
      indent <> " \"steps\": " <> steps(branch[:steps], indent <> " ") <> "}"
  end

  defp value(step, _), do: object(step)

  defp object(pairs),
    do:
      "{" <>
        Enum.map_join(pairs, ", ", fn {k, v} ->
          JSON.encode!(to_string(k)) <> ": " <> JSON.encode!(v)
        end) <>
        "}"
end
