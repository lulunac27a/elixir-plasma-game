# define the PlasmaElixir module, which simulates a plasma elixir game with harvesting, brewing, and upgrading mechanics.
defmodule PlasmaElixir do
  # define the maximum heat level before a meltdown occurs.
  @max_heat 100
  # define the target score that the player needs to reach to stabilize the reactor and win the game.
  @target_score 2500

  # initialize the game state with default values for raw plasma, refined elixir, heat, score, and turn count. Print the game introduction and start the main loop.
  def start do
    IO.puts("\n=== 🧪 PLASMA ELIXIR REACTOR ===")

    IO.puts(
      "Goal: Reach #{@target_score} Score before your reactor melts down!"
    )

    IO.puts(
      "Higher heat increases your score multiplier, but hitting #{@max_heat}% heat causes a meltdown.\n"
    )

    # initialize the game state with default values for raw plasma, refined elixir, heat, score, and turn count.
    initial_state = %{
      raw_plasma: 0,
      refined_elixir: 0,
      heat: 10,
      score: 0,
      turn: 1
    }

    loop(initial_state)
  end

  # handle the game over condition when heat reaches or exceeds the maximum heat level, indicating a meltdown. Print the final score and turns survived.
  defp loop(%{heat: heat} = state) when heat >= @max_heat do
    IO.puts("\n💥 CRITICAL MELTDOWN! Heat reached #{heat}%.")
    IO.puts("Final Score: #{state.score} | Turns Survived: #{state.turn}")
  end

  # handle the win condition when the score reaches or exceeds the target score, indicating that the reactor has been stabilized. Print the final score and turns taken to achieve it.
  defp loop(%{score: score} = state) when score >= @target_score do
    IO.puts(
      "\n🏆 REACTOR STABILIZED! You reached #{score} points in #{state.turn} turns!"
    )

    IO.puts("Final Refined Elixir: #{state.refined_elixir}")
  end

  # main game loop that prints the current status, prompts the user for an action, and handles the action accordingly. The loop continues until the player either wins or loses.
  defp loop(state) do
    # calculate the score multiplier based on the current heat level, which affects the points earned when refining plasma into elixir.
    multiplier = calculate_multiplier(state.heat)

    IO.puts("-----------------------------------------")
    IO.puts("Turn #{state.turn} | Score: #{state.score}/#{@target_score}")
    IO.puts("🔥 Heat: #{state.heat}% (#{multiplier}x Multiplier)")

    IO.puts(
      "⚡ Raw Plasma: #{state.raw_plasma} | 🧪 Refined Elixir: #{state.refined_elixir}"
    )

    IO.puts("-----------------------------------------")
    IO.puts("[1] Siphon Plasma   (+Plasma, +Heat)")
    IO.puts("[2] Refine Elixir   (Convert Plasma to Score x Multiplier, +Heat)")
    IO.puts("[3] Vent Coolant    (-Heat, +Small Score)")
    IO.puts("[4] Quit")

    # prompt the user for input and trim any whitespace from the input string.
    choice = IO.gets("\nChoose an action (1-4): ") |> String.trim()

    # handle the user's input by calling the appropriate function for siphoning plasma, refining elixir, venting coolant, or quitting. After each action, the loop continues until the player either wins or loses.
    handle_action(choice, state)
  end

  defp handle_action("1", state) do
    gained_plasma = Enum.random(15..30)
    added_heat = Enum.random(12..22)

    IO.puts(
      "\n⚡ Siphoned #{gained_plasma} units of Raw Plasma! Heat rose by #{added_heat}%."
    )

    %{
      state
      | raw_plasma: state.raw_plasma + gained_plasma,
        heat: state.heat + added_heat,
        turn: state.turn + 1
    }
    |> loop()
  end

  defp handle_action("2", %{raw_plasma: 0} = state) do
    IO.puts("\n⚠️ No Raw Plasma to refine! Siphon some first.")
    loop(state)
  end

  defp handle_action("2", state) do
    multiplier = calculate_multiplier(state.heat)
    base_points = state.raw_plasma * 10
    earned_score = round(base_points * multiplier)
    added_heat = Enum.random(8..15)

    IO.puts(
      "\n🧪 Refined #{state.raw_plasma} Plasma into Elixir for #{earned_score} points (#{multiplier}x)!"
    )

    %{
      state
      | raw_plasma: 0,
        refined_elixir: state.refined_elixir + 1,
        score: state.score + earned_score,
        heat: state.heat + added_heat,
        turn: state.turn + 1
    }
    |> loop()
  end

  defp handle_action("3", state) do
    cooled = Enum.random(25..40)
    new_heat = max(0, state.heat - cooled)

    IO.puts("\n❄️ Vented coolant! Heat dropped to #{new_heat}%.")

    %{state | heat: new_heat, score: state.score + 25, turn: state.turn + 1}
    |> loop()
  end

  defp handle_action("4", state) do
    IO.puts("\nShutting down reactor. Final Score: #{state.score}")
  end

  defp handle_action(_, state) do
    IO.puts("\n❌ Invalid input. Please enter 1, 2, 3, or 4.")
    loop(state)
  end

  # calculate the score multiplier based on the current heat level. Higher heat levels yield higher multipliers, but reaching the maximum heat level results in a meltdown. The multiplier is determined by a series of conditional checks against the heat percentage.
  defp calculate_multiplier(heat) do
    cond do
      heat >= 80 -> 3.0
      heat >= 50 -> 2.0
      heat >= 25 -> 1.5
      true -> 1.0
    end
  end
end

# start the PlasmaElixir game by calling the start function, which initializes the game state and enters the main game loop.
PlasmaElixir.start()
