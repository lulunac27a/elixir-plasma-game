defmodule BlockPlasma do
  @width 8
  @height 8
  @colors [:cyan, :magenta, :yellow, :green]

  defstruct board: %{}, score: 0, plasma: 0, multiplier: 1, turns: 15

  def start do
    IO.puts("\n=== BLOCK PLASMA ===")

    IO.puts(
      "Clear clusters of 2+ matching plasma blocks to charge your Plasma Reactor!"
    )

    IO.puts("Larger clusters increase your score multiplier.\n")

    state = %__MODULE__{board: generate_board()}
    loop(state)
  end

  defp loop(%__MODULE__{turns: 0, score: score, plasma: plasma}) do
    IO.puts("\n=== REACTOR DEPLETED (GAME OVER) ===")
    IO.puts("Final Score: #{score} | Total Plasma Harvested: #{plasma}")
  end

  defp loop(state) do
    render(state)

    input =
      IO.gets("Enter row and col to blast (e.g. '2 3') or 'q' to quit: ")
      |> String.trim()

    case input do
      "q" ->
        IO.puts("Game exited. Final Score: #{state.score}")

      coords ->
        case parse_coords(coords) do
          {:ok, pos} ->
            handle_move(state, pos)

          :error ->
            IO.puts(
              "Invalid input. Use two numbers separated by a space (0-#{@height - 1})."
            )

            loop(state)
        end
    end
  end

  defp handle_move(state, pos) do
    case Map.get(state.board, pos) do
      nil ->
        IO.puts("That cell is empty! Pick a plasma block.")
        loop(state)

      color ->
        cluster = find_cluster(state.board, pos, color, MapSet.new())

        if MapSet.size(cluster) < 2 do
          IO.puts(
            "Cluster too small! You need at least 2 connected blocks of the same color."
          )

          loop(state)
        else
          count = MapSet.size(cluster)

          new_multiplier =
            if count >= 5,
              do: state.multiplier + 1,
              else: max(1, state.multiplier)

          gained_plasma = count * 10
          gained_score = count * 25 * new_multiplier

          new_board =
            state.board
            |> clear_cluster(cluster)
            |> apply_gravity()
            |> refill_board()

          IO.puts(
            "\n>>> Blasted #{count} #{color} blocks! +#{gained_score} pts (#{new_multiplier}x) | +#{gained_plasma} Plasma <<<"
          )

          loop(%{
            state
            | board: new_board,
              score: state.score + gained_score,
              plasma: state.plasma + gained_plasma,
              multiplier: new_multiplier,
              turns: state.turns - 1
          })
        end
    end
  end

  defp generate_board do
    for r <- 0..(@height - 1), c <- 0..(@width - 1), into: %{} do
      {{r, c}, Enum.random(@colors)}
    end
  end

  defp find_cluster(board, {r, c} = pos, target_color, visited) do
    if MapSet.member?(visited, pos) or Map.get(board, pos) != target_color do
      visited
    else
      visited = MapSet.put(visited, pos)
      neighbors = [{r - 1, c}, {r + 1, c}, {r, c - 1}, {r, c + 1}]

      Enum.reduce(neighbors, visited, fn neighbor, acc ->
        find_cluster(board, neighbor, target_color, acc)
      end)
    end
  end

  defp clear_cluster(board, cluster) do
    Enum.reduce(cluster, board, fn pos, acc -> Map.put(acc, pos, nil) end)
  end

  defp apply_gravity(board) do
    for c <- 0..(@width - 1), reduce: board do
      acc_board ->
        column_blocks =
          for r <- 0..(@height - 1),
              val = Map.get(acc_board, {r, c}),
              val != nil,
              do: val

        empty_count = @height - length(column_blocks)
        new_col = List.duplicate(nil, empty_count) ++ column_blocks

        new_col
        |> Enum.with_index()
        |> Enum.reduce(acc_board, fn {val, r}, b -> Map.put(b, {r, c}, val) end)
    end
  end

  defp refill_board(board) do
    Map.new(board, fn
      {pos, nil} -> {pos, Enum.random(@colors)}
      {pos, val} -> {pos, val}
    end)
  end

  defp parse_coords(input) do
    case String.split(input) do
      [r_str, c_str] ->
        with {r, ""} <- Integer.parse(r_str),
             {c, ""} <- Integer.parse(c_str),
             true <- r in 0..(@height - 1) and c in 0..(@width - 1) do
          {:ok, {r, c}}
        else
          _ -> :error
        end

      _ ->
        :error
    end
  end

  defp render(state) do
    IO.puts(
      "\nScore: #{state.score} | Plasma: #{state.plasma} | Multiplier: #{state.multiplier}x | Turns Left: #{state.turns}"
    )

    header = "    " <> Enum.map_join(0..(@width - 1), " ", &Integer.to_string/1)
    IO.puts(header)
    IO.puts("   " <> String.duplicate("-", @width * 2 + 1))

    for r <- 0..(@height - 1) do
      row_str =
        0..(@width - 1)
        |> Enum.map(fn c -> color_symbol(Map.get(state.board, {r, c})) end)
        |> Enum.join(" ")

      IO.puts("#{r} | #{row_str}")
    end

    IO.puts("")
  end

  defp color_symbol(:cyan), do: "C"
  defp color_symbol(:magenta), do: "M"
  defp color_symbol(:yellow), do: "Y"
  defp color_symbol(:green), do: "G"
  defp color_symbol(nil), do: "."
end

BlockPlasma.start()
