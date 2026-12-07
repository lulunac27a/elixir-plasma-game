defmodule PlasmaElixir do
  @max_heat 100
  @target_score 2500

  def start do
    IO.puts("\n=== 🧪 PLASMA ELIXIR REACTOR ===")

    IO.puts(
      "Goal: Reach #{@target_score} Score before your reactor melts down!"
    )

    IO.puts(
      "Higher heat increases your score multiplier, but hitting #{@max_heat}% heat causes a meltdown.\n"
    )

    initial_state = %{
      raw_plasma: 0,
      refined_elixir: 0,
      heat: 10,
      score: 0,
      turn: 1
    }

    loop(initial_state)
  end

  defp loop(%{heat: heat} = state) when heat >= @max_heat do
    IO.puts("\n💥 CRITICAL MELTDOWN! Heat reached #{heat}%.")
    IO.puts("Final Score: #{state.score} | Turns Survived: #{state.turn}")
  end

  defp loop(%{score: score} = state) when score >= @target_score do
    IO.puts(
      "\n🏆 REACTOR STABILIZED! You reached #{score} points in #{state.turn} turns!"
    )

    IO.puts("Final Refined Elixir: #{state.refined_elixir}")
  end

  defp loop(state) do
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

    choice = IO.gets("\nChoose an action (1-4): ") |> String.trim()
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

  defp calculate_multiplier(heat) do
    cond do
      heat >= 80 -> 3.0
      heat >= 50 -> 2.0
      heat >= 25 -> 1.5
      true -> 1.0
    end
  end
end

PlasmaElixir.start()
