# define the PlasmaElixir module, which simulates a plasma elixir game with harvesting, brewing, and upgrading mechanics.
defmodule PlasmaElixir do
  # define the tiers of elixirs available in the game, each with a level, name, coin reward, and XP reward.
  @tiers [
    {1, "Static Spark", 15, 10},
    {2, "Arc Surge", 40, 25},
    {3, "Ion Core", 95, 55},
    {4, "Solar Flare", 210, 120},
    {5, "Singularity Brew", 460, 260}
  ]

  # initialize the game state with default values for plasma, elixirs, coins, XP, level, and gear levels. Print the game introduction and start the main loop.
  def start do
    state = %{
      plasma: 0,
      elixirs: 0,
      coins: 0,
      xp: 0,
      level: 1,
      extractor_lvl: 1,
      cauldron_lvl: 1
    }

    IO.puts("\n=== PLASMA ELIXIR ===")

    IO.puts(
      "Harvest plasma, brew elixirs, earn coins & XP, and upgrade your gear."
    )

    loop(state)
  end

  # main game loop that prints the current status, prompts the user for an action, and handles the action accordingly. The loop continues until the user quits.
  defp loop(state) do
    print_status(state)

    IO.puts(
      "\nActions: [1] Harvest Plasma  [2] Brew Elixir  [3] Upgrade Gear  [q] Quit"
    )

    # prompt the user for input and normalize it to a lowercase string for easier handling.
    input = IO.gets("> ") |> to_string() |> String.trim() |> String.downcase()

    # handle the user's input by calling the appropriate function for harvesting, brewing, upgrading, or quitting. After each action, check for level-ups and continue the loop.
    case input do
      "1" ->
        state
        |> harvest_plasma()
        |> check_level_up()
        |> loop()

      "2" ->
        state
        |> brew_elixir()
        |> check_level_up()
        |> loop()

      "3" ->
        state
        |> upgrade_menu()
        |> loop()

      "q" ->
        IO.puts(
          "\nSession complete! Final Level #{state.level} | Elixirs Brewed: #{state.elixirs} | Coins: #{state.coins}"
        )

      _ ->
        IO.puts("Invalid choice. Pick 1, 2, 3, or q.")
        loop(state)
    end
  end

  # print the current game status, including level, XP, plasma, elixirs, coins, and gear levels.
  defp print_status(s) do
    # calculate the XP needed for the next level based on the current level.
    xp_needed = xp_for_next_level(s.level)

    IO.puts(
      "\n[Lv.#{s.level} | XP: #{s.xp}/#{xp_needed}] " <>
        "Plasma: #{s.plasma} | Elixirs: #{s.elixirs} | Coins: #{s.coins} " <>
        "(Extractor Lv.#{s.extractor_lvl}, Cauldron Lv.#{s.cauldron_lvl})"
    )
  end

  # calculate the amount of plasma harvested and XP gained based on the extractor level, then update the game state accordingly. Print the results of the harvest action.
  defp harvest_plasma(s) do
    base = 10 + (s.extractor_lvl - 1) * 6
    bonus = Enum.random(0..5)
    gained = base + bonus
    xp_gain = 12 + s.extractor_lvl * 3

    IO.puts("Harvested +#{gained} Plasma and +#{xp_gain} XP!")
    %{s | plasma: s.plasma + gained, xp: s.xp + xp_gain}
  end

  # calculate the cost of brewing an elixir based on the cauldron level, check if the player has enough plasma, and if so, brew the elixir and update the game state accordingly. Print the results of the brewing action.
  defp brew_elixir(s) do
    # calculate the cost of brewing an elixir based on the cauldron level, ensuring a minimum cost of 15 plasma.
    cost = max(15, 25 - (s.cauldron_lvl - 1) * 2)

    # if the player has enough plasma to brew an elixir, calculate the tier of the elixir based on the cauldron level, determine the coin and XP rewards, and update the game state accordingly. Print the results of the brewing action.
    # if the player does not have enough plasma to brew an elixir, print a warning message and return the unchanged game state.
    if s.plasma >= cost do
      {_, tier_name, coin_reward, xp_reward} = current_tier(s.cauldron_lvl)
      coins_earned = coin_reward + (s.cauldron_lvl - 1) * 10
      xp_earned = xp_reward + (s.cauldron_lvl - 1) * 15

      IO.puts(
        "Brewed a #{tier_name} Elixir! (-#{cost} Plasma, " <>
          "+#{coins_earned} Coins, +#{xp_earned} XP)"
      )

      %{
        s
        | plasma: s.plasma - cost,
          elixirs: s.elixirs + 1,
          coins: s.coins + coins_earned,
          xp: s.xp + xp_earned
      }
    else
      IO.puts(
        "Need #{cost} Plasma to brew (you have #{s.plasma}). Harvest more first!"
      )

      s
    end
  end

  # display the upgrade menu, allowing the player to upgrade their plasma extractor or elixir cauldron if they have enough coins. Handle the player's choice and update the game state accordingly. Print the results of the upgrade action.
  defp upgrade_menu(s) do
    # calculate the cost of upgrading the plasma extractor based on its current level.
    ext_cost = s.extractor_lvl * 30

    # calculate the cost of upgrading the elixir cauldron based on its current level.
    caul_cost = s.cauldron_lvl * 40

    IO.puts("\n--- Gear Upgrades ---")

    IO.puts(
      "[1] Upgrade Plasma Extractor (Lv.#{s.extractor_lvl} -> #{s.extractor_lvl + 1}) — #{ext_cost} Coins"
    )

    IO.puts(
      "[2] Upgrade Elixir Cauldron  (Lv.#{s.cauldron_lvl} -> #{s.cauldron_lvl + 1}) — #{caul_cost} Coins"
    )

    IO.puts("[b] Back")

    # prompt the user for their choice of upgrade or to go back, and handle the input accordingly.
    choice = IO.gets("> ") |> to_string() |> String.trim() |> String.downcase()

    # handle the player's choice for upgrading the plasma extractor, elixir cauldron, or going back to the main menu. Update the game state accordingly and print the results of the upgrade action.
    case choice do
      "1" ->
        if s.coins >= ext_cost do
          IO.puts("Extractor upgraded to Level #{s.extractor_lvl + 1}!")
          %{s | coins: s.coins - ext_cost, extractor_lvl: s.extractor_lvl + 1}
        else
          IO.puts("Not enough coins (need #{ext_cost}).")
          s
        end

      "2" ->
        if s.coins >= caul_cost do
          IO.puts("Cauldron upgraded to Level #{s.cauldron_lvl + 1}!")
          %{s | coins: s.coins - caul_cost, cauldron_lvl: s.cauldron_lvl + 1}
        else
          IO.puts("Not enough coins (need #{caul_cost}).")
          s
        end

      "b" ->
        s

      _ ->
        IO.puts("Cancelled.")
        s
    end
  end

  # determine the current tier of elixir based on the cauldron level. It calculates the index of the tier in the @tiers list, ensuring it does not exceed the maximum index, and returns the corresponding tier tuple.
  defp current_tier(cauldron_lvl) do
    idx = min(cauldron_lvl - 1, length(@tiers) - 1)
    Enum.at(@tiers, idx)
  end

  # calculate the XP needed for the next level based on the current level, with a simple formula of 100 XP per level.
  defp xp_for_next_level(level), do: level * 100

  # check if the player has enough XP to level up. If they do, increment their level, subtract the required XP, and print a level-up message. Recursively check for additional level-ups in case the player has enough XP for multiple levels. If not enough XP, return the unchanged game state.
  defp check_level_up(s) do
    needed = xp_for_next_level(s.level)

    if s.xp >= needed do
      next_lvl = s.level + 1
      IO.puts("*** LEVEL UP! You reached Level #{next_lvl}! ***")

      %{s | level: next_lvl, xp: s.xp - needed}
      |> check_level_up()
    else
      s
    end
  end
end

# start the game by calling the start function of the PlasmaElixir module, which initializes the game state and enters the main loop.
PlasmaElixir.start()
