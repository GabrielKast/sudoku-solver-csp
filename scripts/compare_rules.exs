# Compares the two choice rules (design D14) on the test grid set, with no
# budget, and prints their counters side by side.
#
#   mix run scripts/compare_rules.exs
#
# Reads apps/sudoku/test/grids/*.txt itself (the test loader is not compiled
# outside tests): lines starting with "#" are comments, an entry is a puzzle
# optionally followed by its solution.

alias CSP.Heuristic.{FewestThenMostSolvedSeen, FewestThenMostUnsolvedSeen}

rules = [{"yours", FewestThenMostSolvedSeen}, {"classic", FewestThenMostUnsolvedSeen}]

entries =
  for path <- Enum.sort(Path.wildcard("apps/sudoku/test/grids/*.txt")),
      {line, n} <- Enum.with_index(String.split(File.read!(path), "\n"), 1),
      line = String.trim(line),
      line != "" and not String.starts_with?(line, "#"),
      do: {"#{Path.basename(path, ".txt")}:#{n}", hd(String.split(line))}

counts = fn
  {:model_error, _} -> nil
  answer -> elem(answer, tuple_size(answer) - 1)
end

cell = fn
  nil -> String.pad_leading("-", 20)
  c -> String.pad_leading("#{c.attempts} / #{c.dropped} / #{c.total_waves}", 20)
end

IO.puts(
  String.pad_trailing("grid", 26) <>
    String.pad_trailing("answer", 13) <>
    Enum.map_join(rules, &String.pad_leading(elem(&1, 0), 20))
)

IO.puts(
  String.pad_trailing("", 39) <> String.duplicate(String.pad_leading("att / drop / waves", 20), 2)
)

totals =
  for {name, puzzle} <- entries, reduce: %{} do
    acc ->
      results = for {label, rule} <- rules, do: {label, Sudoku.solve(puzzle, heuristic: rule)}
      kinds = results |> Enum.map(fn {_, a} -> elem(a, 0) end) |> Enum.uniq()

      IO.puts(
        String.pad_trailing(name, 26) <>
          String.pad_trailing(Enum.join(kinds, "|"), 13) <>
          Enum.map_join(results, fn {_, a} -> cell.(counts.(a)) end)
      )

      Enum.reduce(results, acc, fn {label, a}, acc ->
        case counts.(a) do
          nil ->
            acc

          c ->
            Map.update(acc, label, {c.attempts, c.dropped, c.total_waves}, fn {x, y, z} ->
              {x + c.attempts, y + c.dropped, z + c.total_waves}
            end)
        end
      end)
  end

IO.puts("")

IO.puts(
  String.pad_trailing("total", 39) <>
    Enum.map_join(rules, fn {label, _} ->
      {a, d, w} = Map.fetch!(totals, label)
      String.pad_leading("#{a} / #{d} / #{w}", 20)
    end)
)
