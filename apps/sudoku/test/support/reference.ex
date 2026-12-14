defmodule Sudoku.Reference do
  @moduledoc """
  A recorded picture of the solver's behaviour, kept as readable text in
  `test/reference/`, so that a change of the engine's inner working can be
  checked against it (change `add-move-propagation-mode`, task 1.1, design
  H1a; format and scope chosen by the user on 2026-12-14).

  - `corpus.txt`: one line per test grid: where it comes from, the final
    answer, the counters (attempts, dropped, total waves, waves of the
    winning branch) and the solution.
  - `<name>.txt`, for the four example grids of `CLAUDE.md`: every grid
    recorded by the history, wave by wave, for every branch of the tree.

  A grid is written as 9 lines of 9 cells. A cell is its value after `=`
  when fixed, `-` when it has no candidate left, otherwise its candidates
  (a single digit is a cell left with one candidate, not fixed); a `*`
  marks a cell that changed in that wave.

  History: first recorded at task 1.1 and matched exactly after group 1
  (H1a, commit 28db5ce); recorded again after group 2, whose answers and
  solutions matched the first recording (H1b) while the waves changed.
  """

  alias CSP.{CellState, History, Store}

  @dir Path.expand("../reference", __DIR__)

  @examples [
    easy: "050703060007000800000816000000030000005000100730040086906000204840572093000409000",
    medium: "020900000048000031000063020009407003003080200400105600030570000250000180000006050",
    hard: "080200400570000100002300000820090005000715000700020041000006700003000018007009050",
    diabolical:
      "083020090000800100029300008000098700070000060006740000300006980002005000010030540"
  ]

  def dir, do: @dir
  def examples, do: @examples

  @doc "The text of `corpus.txt`, from solving every test grid now."
  def corpus(opts \\ []) do
    Sudoku.TestGrids.all()
    |> Task.async_stream(&{&1, Sudoku.solve(&1.puzzle, opts)}, timeout: :infinity)
    |> Enum.map_join(fn {:ok, {entry, answer}} ->
      "#{entry.file}:#{entry.line} #{answer_text(answer)}\n"
    end)
  end

  defp answer_text({:solution, grid, c}), do: "solution #{counters(c)} #{line(grid)}"
  defp answer_text({:no_solution, c}), do: "no_solution #{counters(c)}"
  defp answer_text({:limit_reached, c}), do: "limit_reached #{counters(c)}"
  defp answer_text({:interrupted, c}), do: "interrupted #{counters(c)}"
  defp answer_text({:model_error, _}), do: "model_error"

  defp counters(c),
    do:
      "attempts=#{c.attempts} dropped=#{c.dropped} " <>
        "total_waves=#{c.total_waves} winning_waves=#{c.winning_waves || "-"}"

  defp line(grid),
    do: Enum.map_join(Sudoku.cells(), &Integer.to_string(Store.cell(grid, &1).value))

  @doc "The text of `<name>.txt`: every recorded grid of every branch."
  def waves(puzzle, opts \\ []) do
    {:ok, history} = History.start_link()
    answer = Sudoku.solve(puzzle, Keyword.put(opts, :history, history))

    text =
      for label <- History.branches(history), into: "" do
        "# branch #{label.branch} parent #{label.parent || "-"} tried #{tried(label.tried)}\n" <>
          for {wave, grid} <- History.grids(history, label.branch), into: "" do
            "## wave #{wave}\n" <> grid(grid)
          end
      end

    GenServer.stop(history)
    "# answer #{elem(answer, 0)}\n" <> text
  end

  defp tried(:start), do: "start"
  defp tried({cell, value}), do: "#{Sudoku.Text.label(cell)}=#{value}"

  defp grid(store) do
    for row <- 1..9, into: "" do
      Enum.map_join(1..9, " ", fn column ->
        cell = {:cell, row, column}
        mark = if Store.changed?(store, cell), do: "*", else: ""
        String.pad_trailing(cell_text(Store.cell(store, cell)) <> mark, 11)
      end)
      |> String.trim_trailing()
      |> Kernel.<>("\n")
    end
  end

  defp cell_text(%CellState{} = state) do
    cond do
      CellState.fixed?(state) -> "=#{state.value}"
      CellState.empty?(state) -> "-"
      true -> state.candidates |> Enum.sort() |> Enum.join()
    end
  end
end
