defmodule Mix.Tasks.Sudoku.Solve do
  @shortdoc "Solves a grid and writes a viewer trace (main line and failed attempts)"

  @moduledoc """
  Solves a Sudoku grid written as one line and writes one trace for the
  Sudoku Replay Viewer (format 1.3, see `Sudoku.Trace`):

      mix sudoku.solve "<81 characters>" [name] [--propagation wave|move]

  `<name>.json` holds the main line (the path to the solution) and every
  failed attempt as a variation (`branch` step) where it was tried.

  `name` defaults to `trace`; it may include a folder. A digit is a starting
  value, `.` or `0` an empty cell. Prints the answer, the time the solve
  took (seconds.milliseconds, building the trace not counted), the
  counters, and the size of the trace.

  `--propagation` chooses the propagation mode (design D22): `wave` (the
  default) or `move` (one cause and its consequences per wave, so one row
  per move in the viewer). The same grid in both modes:

      mix sudoku.solve "<hard>" hard-wave
      mix sudoku.solve "<hard>" hard-move --propagation move
  """

  use Mix.Task

  @impl true
  def run(args) do
    usage = ~s(usage: mix sudoku.solve "<81 characters>" [name] [--propagation wave|move])
    {opts, positional} = OptionParser.parse!(args, strict: [propagation: :string])

    {line, name} =
      case positional do
        [line] -> {line, "trace"}
        [line, name] -> {line, name}
        _ -> Mix.raise(usage)
      end

    propagation =
      case Keyword.get(opts, :propagation, "wave") do
        "wave" -> :wave
        "move" -> :move
        other -> Mix.raise("unknown propagation mode #{inspect(other)}; " <> usage)
      end

    Mix.Task.run("app.start")

    case Sudoku.Trace.timed_solve(line, propagation: propagation) do
      {{:model_error, problems}, nil, _} ->
        Mix.raise("model error: #{inspect(problems)}")

      {answer, trace, microseconds} ->
        Mix.shell().info("answer: #{elem(answer, 0)} (propagation: #{propagation})")
        Mix.shell().info("time: #{seconds(microseconds)} s (the solve only)")
        counters = elem(answer, tuple_size(answer) - 1)

        Mix.shell().info(
          "attempts: #{counters.attempts}, dropped: #{counters.dropped}, waves: #{counters.total_waves}"
        )

        write("#{name}.json", trace)
    end
  end

  # Seconds with milliseconds, e.g. 1234567 microseconds -> "1.234".
  defp seconds(microseconds) do
    ms = div(microseconds, 1000)
    "#{div(ms, 1000)}.#{ms |> rem(1000) |> Integer.to_string() |> String.pad_leading(3, "0")}"
  end

  defp write(path, trace) do
    File.mkdir_p!(Path.dirname(path))
    File.write!(path, Sudoku.Trace.to_json(trace))
    {main, branches, all} = sizes(trace.steps)

    Mix.shell().info(
      "#{path}: result #{trace.result}, main line #{main} steps, #{branches} failed attempts, #{all} steps in all"
    )
  end

  # Steps of the main line, branch steps at any depth, and every step.
  defp sizes(steps) do
    for step <- steps, reduce: {length(steps), 0, 0} do
      {main, branches, all} ->
        if step[:type] == "branch" do
          {_, b, a} = sizes(step[:steps])
          {main, branches + 1 + b, all + 1 + a}
        else
          {main, branches, all + 1}
        end
    end
  end
end
