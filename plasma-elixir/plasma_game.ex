defmodule PlasmaGame do
  @recipes %{
    "1" => %{name: "Spark Tonic", cost: 15, heat: 10, credits: 35},
    "2" => %{name: "Ion Surge", cost: 40, heat: 25, credits: 100},
    "3" => %{name: "Nova Draught", cost: 90, heat: 45, credits: 250}
  }

  def start do
    IO.puts("\n=== PLASMA ELIXIR ALCHEMIST ===")

    IO.puts(
      "Harvest plasma, brew elixirs, and upgrade your reactor before it melts down!\n"
    )

    initial_state = %{
      plasma: 20,
      credits: 0,
      heat: 0,
      max_heat: 100,
      harvester_lvl: 1,
      cooler_lvl: 1
    }

    loop(initial_state)
  end

  defp loop(%{heat: heat, max_heat: max_heat}) when heat >= max_heat do
    IO.puts(
      "\n💥 CRITICAL MELTDOWN! Reactor heat hit #{heat}/#{max_heat}. Game Over!"
    )
  end

  defp loop(state) do
    print_status(state)

    choice =
      IO.gets(
        "\nChoose action: [H]arvest | [B]rew | [C]ool | [U]pgrade | [Q]uit > "
      )
      |> String.trim()
      |> String.upcase()

    case choice do
      "H" ->
        harvest(state) |> loop()

      "B" ->
        brew(state) |> loop()

      "C" ->
        cool(state) |> loop()

      "U" ->
        upgrade(state) |> loop()

      "Q" ->
        IO.puts("Shutting down reactor. Final Credits: #{state.credits}")

      _ ->
        IO.puts("Invalid command.")
        loop(state)
    end
  end

  defp print_status(s) do
    IO.puts("\n-----------------------------------------")

    IO.puts(
      "⚡ Plasma: #{s.plasma} | 💰 Credits: #{s.credits} | 🔥 Heat: #{s.heat}/#{s.max_heat}"
    )

    IO.puts(
      "🔧 Harvester Lvl: #{s.harvester_lvl} | ❄️ Cooler Lvl: #{s.cooler_lvl}"
    )

    IO.puts("-----------------------------------------")
  end

  defp harvest(state) do
    base = Enum.random(8..15)
    gained = base + (state.harvester_lvl - 1) * 6
    heat_added = Enum.random(5..12)

    IO.puts("⚡ Harvested #{gained} plasma (+#{heat_added} heat).")
    %{state | plasma: state.plasma + gained, heat: state.heat + heat_added}
  end

  defp brew(state) do
    IO.puts("\nAvailable Elixirs:")

    Enum.each(@recipes, fn {key, r} ->
      IO.puts(
        "  [#{key}] #{r.name} (Cost: #{r.cost} plasma | +#{r.heat} heat | Sells for: #{r.credits} credits)"
      )
    end)

    pick =
      IO.gets("Select recipe number (or Enter to cancel) > ") |> String.trim()

    case Map.get(@recipes, pick) do
      nil ->
        IO.puts("Brewing canceled.")
        state

      recipe when state.plasma < recipe.cost ->
        IO.puts("❌ Not enough plasma! Need #{recipe.cost}.")
        state

      recipe ->
        IO.puts(
          "🧪 Brewed #{recipe.name}! Earned #{recipe.credits} credits (+#{recipe.heat} heat)."
        )

        %{
          state
          | plasma: state.plasma - recipe.cost,
            credits: state.credits + recipe.credits,
            heat: state.heat + recipe.heat
        }
    end
  end

  defp cool(state) do
    reduction = 20 + (state.cooler_lvl - 1) * 10
    new_heat = max(0, state.heat - reduction)
    IO.puts("❄️ Vented reactor! Heat dropped to #{new_heat}.")
    %{state | heat: new_heat}
  end

  defp upgrade(state) do
    harvester_cost = state.harvester_lvl * 50
    cooler_cost = state.cooler_lvl * 50

    IO.puts("\nUpgrades:")

    IO.puts(
      "  [1] Upgrade Harvester (Cost: #{harvester_cost} credits) - More plasma per harvest"
    )

    IO.puts(
      "  [2] Upgrade Cooler (Cost: #{cooler_cost} credits) - Stronger cooling & +20 max heat"
    )

    pick = IO.gets("Select upgrade (or Enter to cancel) > ") |> String.trim()

    cond do
      pick == "1" and state.credits >= harvester_cost ->
        IO.puts("⬆️ Harvester upgraded to Level #{state.harvester_lvl + 1}!")

        %{
          state
          | credits: state.credits - harvester_cost,
            harvester_lvl: state.harvester_lvl + 1
        }

      pick == "2" and state.credits >= cooler_cost ->
        IO.puts(
          "⬆️ Cooler upgraded to Level #{state.cooler_lvl + 1}! Max heat increased."
        )

        %{
          state
          | credits: state.credits - cooler_cost,
            cooler_lvl: state.cooler_lvl + 1,
            max_heat: state.max_heat + 20
        }

      pick in ["1", "2"] ->
        IO.puts("❌ Not enough credits!")
        state

      true ->
        IO.puts("Upgrade canceled.")
        state
    end
  end
end

PlasmaGame.start()
