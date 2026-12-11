# define the BlockPlasma module, which simulates a block-based plasma game where players clear clusters of matching blocks to charge a plasma reactor. The game includes mechanics for scoring, plasma collection, and turn management.
defmodule BlockPlasma do
  # width of the board
  @width 8
  # height of the board
  @height 8
  # colors of the plasma blocks
  @colors [:cyan, :magenta, :yellow, :green]

  # properties of the game state
  defstruct board: %{}, score: 0, plasma: 0, multiplier: 1, turns: 15

  # start the BlockPlasma game by printing the game introduction, initializing the game state with a generated board, and entering the main game loop.
  def start do
    IO.puts("\n=== BLOCK PLASMA ===")

    IO.puts(
      "Clear clusters of 2+ matching plasma blocks to charge your Plasma Reactor!"
    )

    IO.puts("Larger clusters increase your score multiplier.\n")

    # initialize the game state with a generated board
    state = %__MODULE__{board: generate_board()}
    # loop through the game until the player quits or runs out of turns
    loop(state)
  end

  # loop function that handles the game over condition when turns reach 0
  defp loop(%__MODULE__{turns: 0, score: score, plasma: plasma}) do
    # print game over message
    IO.puts("\n=== REACTOR DEPLETED (GAME OVER) ===")
    # print final score and total plasma harvested
    IO.puts("Final Score: #{score} | Total Plasma Harvested: #{plasma}")
  end

  # loop function that handles the main game logic
  defp loop(state) do
    render(state)

    # prompt the user for input
    input =
      IO.gets("Enter row and col to blast (e.g. '2 3') or 'q' to quit: ")
      |> String.trim()

    case input do
      "q" ->
        # when the user inputs 'q', print the final score and exit the game
        IO.puts("Game exited. Final Score: #{state.score}")

      # when the user inputs coordinates, parse the input and handle the move if valid, otherwise print an error message
      coords ->
        # parse the input coordinates and handle the move if valid, otherwise print an error message
        case parse_coords(coords) do
          {:ok, pos} ->
            handle_move(state, pos)

          # if the input is invalid, print an error message and loop back to the main game logic
          :error ->
            IO.puts(
              "Invalid input. Use two numbers separated by a space (0-#{@height - 1})."
            )

            loop(state)
        end
    end
  end

  # handle the move by checking if the selected cell is empty or part of a valid cluster, and update the game state accordingly
  defp handle_move(state, pos) do
    # get the color of the selected cell and check if it's empty or part of a valid cluster
    case Map.get(state.board, pos) do
      # if the cell is empty, print an error message and loop back to the main game logic
      nil ->
        IO.puts("That cell is empty! Pick a plasma block.")
        loop(state)

      # if the cell is not empty, find the cluster of connected blocks of the same color and check if it's valid (size >= 2), then update the game state accordingly
      color ->
        cluster = find_cluster(state.board, pos, color, MapSet.new())

        # if the cluster size is less than 2, print an error message and loop back to the main game logic
        if MapSet.size(cluster) < 2 do
          IO.puts(
            "Cluster too small! You need at least 2 connected blocks of the same color."
          )

          loop(state)
        else
          # get the size of the cluster and calculate the new multiplier, gained plasma, and gained score based on the cluster size
          count = MapSet.size(cluster)

          new_multiplier =
            if count >= 5,
              do: state.multiplier + 1,
              else: max(1, state.multiplier)

          gained_plasma = count * 10
          gained_score = count * 25 * new_multiplier

          # update the board by clearing the cluster, applying gravity, and refilling the board with new blocks
          new_board =
            state.board
            |> clear_cluster(cluster)
            |> apply_gravity()
            |> refill_board()

          IO.puts(
            # print the results of the move, including the number of blocks blasted, points gained, multiplier, and plasma gained
            "\n>>> Blasted #{count} #{color} blocks! +#{gained_score} pts (#{new_multiplier}x) | +#{gained_plasma} Plasma <<<"
          )

          # update the game state with the new board, score, plasma, multiplier, and remaining turns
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

  # generate a new game board with random colors for each cell
  defp generate_board do
    for r <- 0..(@height - 1), c <- 0..(@width - 1), into: %{} do
      {{r, c}, Enum.random(@colors)}
    end
  end

  # find the cluster of connected blocks of the same color using a depth-first search approach, keeping track of visited positions to avoid infinite loops
  defp find_cluster(board, {r, c} = pos, target_color, visited) do
    # if the position has already been visited or the color does not match the target color, return the current set of
    # if the position is valid and matches the target color, add it to the visited set and recursively check its neighbors (up, down, left, right) for connected blocks of the same color
    if MapSet.member?(visited, pos) or Map.get(board, pos) != target_color do
      visited
    else
      visited = MapSet.put(visited, pos)
      neighbors = [{r - 1, c}, {r + 1, c}, {r, c - 1}, {r, c + 1}]

      # for each neighbor, recursively call find_cluster to check if it is part of the cluster and update the visited set accordingly
      Enum.reduce(neighbors, visited, fn neighbor, acc ->
        find_cluster(board, neighbor, target_color, acc)
      end)
    end
  end

  # clear the cluster of connected blocks by setting their positions to nil in the board map, effectively removing them from the game board
  defp clear_cluster(board, cluster) do
    Enum.reduce(cluster, board, fn pos, acc -> Map.put(acc, pos, nil) end)
  end

  # apply gravity to the board by moving blocks down to fill empty spaces, effectively simulating the effect of gravity on the blocks after a cluster has been cleared
  defp apply_gravity(board) do
    # for each column, collect the non-nil blocks and calculate how many empty spaces are needed to fill the column, then create a new column with the appropriate number of nil values at the top and the non-nil blocks at the bottom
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

  # refill the board with new random colors for any remaining nil positions
  defp refill_board(board) do
    Map.new(board, fn
      {pos, nil} -> {pos, Enum.random(@colors)}
      {pos, val} -> {pos, val}
    end)
  end

  # parse the input coordinates by splitting the input string into two parts (row and column), converting them to integers, and checking if they are within the valid range of the board dimensions. If valid, return the coordinates as a tuple; otherwise, return an error.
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

  # render the current game state by printing the score, plasma, multiplier, turns left, and the game board with row and column indices. Each cell is represented by a symbol corresponding to its color, and empty cells are represented by a dot.
  defp render(state) do
    IO.puts(
      "\nScore: #{state.score} | Plasma: #{state.plasma} | Multiplier: #{state.multiplier}x | Turns Left: #{state.turns}"
    )

    header = "    " <> Enum.map_join(0..(@width - 1), " ", &Integer.to_string/1)
    IO.puts(header)
    IO.puts("   " <> String.duplicate("-", @width * 2 + 1))

    # render each row of the board by mapping over the columns and printing the corresponding symbol for each cell, along with the row index. The color_symbol function is used to determine the symbol for each color, and empty cells are represented by a dot.
    for r <- 0..(@height - 1) do
      row_str =
        0..(@width - 1)
        |> Enum.map(fn c -> color_symbol(Map.get(state.board, {r, c})) end)
        |> Enum.join(" ")

      IO.puts("#{r} | #{row_str}")
    end

    IO.puts("")
  end

  # define the symbols for each color of plasma block, with cyan represented by "C", magenta by "M", yellow by "Y", green by "G", and empty cells represented by a dot.
  defp color_symbol(:cyan), do: "C"
  defp color_symbol(:magenta), do: "M"
  defp color_symbol(:yellow), do: "Y"
  defp color_symbol(:green), do: "G"
  defp color_symbol(nil), do: "."
end

# start the game by calling the start function of the BlockPlasma module
BlockPlasma.start()
