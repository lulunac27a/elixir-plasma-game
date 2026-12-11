# define the PlasmaGame module, which serves as the entry point for the plasma elixir game. It initializes the game by calling the start function of the PlasmaElixir module.
defmodule PlasmaGame do
  # define the available elixir recipes in the game, each with a name, cost in plasma, heat generated, and credits earned when brewed. The keys are string representations of the recipe numbers for user selection.
  @recipes %{
    "1" => %{name: "Spark Tonic", cost: 15, heat: 10, credits: 35},
    "2" => %{name: "Ion Surge", cost: 40, heat: 25, credits: 100},
    "3" => %{name: "Nova Draught", cost: 90, heat: 45, credits: 250}
  }

  # start the PlasmaGame by printing the game introduction and initializing the game state with default values for plasma, credits, heat, max heat, harvester level, and cooler level. It then enters the main game loop.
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

    # enter the main game loop with the initialized state, allowing the player to perform actions such as harvesting plasma, brewing elixirs, cooling the reactor, and upgrading equipment until they either quit or experience a meltdown.
    loop(initial_state)
  end

  # handle the game over condition when the reactor's heat reaches or exceeds the maximum heat level, indicating a meltdown. Print a critical meltdown message and the final credits earned by the player.
  defp loop(%{heat: heat, max_heat: max_heat}) when heat >= max_heat do
    IO.puts(
      "\n💥 CRITICAL MELTDOWN! Reactor heat hit #{heat}/#{max_heat}. Game Over!"
    )
  end

  # main game loop that prints the current status, prompts the user for an action, and handles the action accordingly. The loop continues until the player either quits or experiences a meltdown.
  defp loop(state) do
    print_status(state)

    # prompt the user for input and normalize it to a trimmed, uppercase string for easier handling of the action selection.
    choice =
      IO.gets(
        "\nChoose action: [H]arvest | [B]rew | [C]ool | [U]pgrade | [Q]uit > "
      )
      |> String.trim()
      |> String.upcase()

    # handle the user's input by calling the appropriate function for harvesting plasma, brewing elixirs, cooling the reactor, upgrading equipment, or quitting. After each action, the loop continues until the player either quits or experiences a meltdown.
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

  # print the current game status, including plasma, credits, heat, max heat, harvester level, and cooler level. This provides the player with a clear overview of their resources and reactor condition before making their next action.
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

  # simulate the harvesting of plasma by generating a random amount of plasma based on the harvester level, adding a random amount of heat to the reactor, and updating the game state accordingly. Print the results of the harvest action to inform the player of their gains and heat increase.
  defp harvest(state) do
    base = Enum.random(8..15)
    gained = base + (state.harvester_lvl - 1) * 6
    heat_added = Enum.random(5..12)

    IO.puts("⚡ Harvested #{gained} plasma (+#{heat_added} heat).")
    %{state | plasma: state.plasma + gained, heat: state.heat + heat_added}
  end

  # simulate the brewing of elixirs by displaying the available recipes, prompting the player to select a recipe, checking if they have enough plasma to brew it, and updating the game state accordingly. Print the results of the brewing action to inform the player of their gains in credits and heat increase, or notify them if they don't have enough plasma or if they cancel the brewing process.
  defp brew(state) do
    IO.puts("\nAvailable Elixirs:")

    Enum.each(@recipes, fn {key, r} ->
      IO.puts(
        "  [#{key}] #{r.name} (Cost: #{r.cost} plasma | +#{r.heat} heat | Sells for: #{r.credits} credits)"
      )
    end)

    # prompt the user to select a recipe by entering the corresponding number, or allow them to cancel the brewing process by pressing Enter without inputting a number.
    pick =
      IO.gets("Select recipe number (or Enter to cancel) > ") |> String.trim()

    # check if the selected recipe exists in the @recipes map. If it does, check if the player has enough plasma to brew it. If they do, update the game state with the new plasma amount, credits earned, and heat added. If they don't have enough plasma, print a warning message. If the player cancels or selects an invalid option, print a cancellation message.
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

  # simulate the cooling of the reactor by reducing its heat based on the cooler level. Print the results of the cooling action to inform the player of the heat reduction.
  defp cool(state) do
    reduction = 20 + (state.cooler_lvl - 1) * 10
    new_heat = max(0, state.heat - reduction)
    IO.puts("❄️ Vented reactor! Heat dropped to #{new_heat}.")
    %{state | heat: new_heat}
  end

  # simulate the upgrading of the harvester and cooler equipment by calculating the costs based on their current levels, prompting the player to select an upgrade, checking if they have enough credits, and updating the game state accordingly. Print the results of the upgrade action to inform the player of their new equipment levels or notify them if they don't have enough credits or if they cancel the upgrade process.
  defp upgrade(state) do
    # calculate the cost of upgrading the harvester based on its current level, with each level costing 50 credits multiplied by the current level.
    harvester_cost = state.harvester_lvl * 50

    # calculate the cost of upgrading the cooler based on its current level, with each level costing 50 credits multiplied by the current level.
    cooler_cost = state.cooler_lvl * 50

    IO.puts("\nUpgrades:")

    IO.puts(
      "  [1] Upgrade Harvester (Cost: #{harvester_cost} credits) - More plasma per harvest"
    )

    IO.puts(
      "  [2] Upgrade Cooler (Cost: #{cooler_cost} credits) - Stronger cooling & +20 max heat"
    )

    pick = IO.gets("Select upgrade (or Enter to cancel) > ") |> String.trim()

    # check the player's selection and whether they have enough credits to perform the upgrade. If they do, update the game state with the new equipment level and deduct the cost from their credits. If they don't have enough credits, print a warning message. If they cancel or select an invalid option, print a cancellation message.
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

# start the PlasmaGame by calling the start function, which initializes the game state and enters the main game loop.
PlasmaGame.start()
