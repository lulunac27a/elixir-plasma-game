defmodule PlasmaElixir do
  @tiers [
    {1, "Static Spark", 15, 10},
    {2, "Arc Surge", 40, 25},
    {3, "Ion Core", 95, 55},
    {4, "Solar Flare", 210, 120},
    {5, "Singularity Brew", 460, 260}
  ]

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

  defp loop(state) do
    print_status(state)

    IO.puts(
      "\nActions: [1] Harvest Plasma  [2] Brew Elixir  [3] Upgrade Gear  [q] Quit"
    )

    input = IO.gets("> ") |> to_string() |> String.trim() |> String.downcase()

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

  defp print_status(s) do
    xp_needed = xp_for_next_level(s.level)

    IO.puts(
      "\n[Lv.#{s.level} | XP: #{s.xp}/#{xp_needed}] " <>
        "Plasma: #{s.plasma} | Elixirs: #{s.elixirs} | Coins: #{s.coins} " <>
        "(Extractor Lv.#{s.extractor_lvl}, Cauldron Lv.#{s.cauldron_lvl})"
    )
  end

  defp harvest_plasma(s) do
    base = 10 + (s.extractor_lvl - 1) * 6
    bonus = Enum.random(0..5)
    gained = base + bonus
    xp_gain = 12 + s.extractor_lvl * 3

    IO.puts("Harvested +#{gained} Plasma and +#{xp_gain} XP!")
    %{s | plasma: s.plasma + gained, xp: s.xp + xp_gain}
  end

  defp brew_elixir(s) do
    cost = max(15, 25 - (s.cauldron_lvl - 1) * 2)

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

  defp upgrade_menu(s) do
    ext_cost = s.extractor_lvl * 30
    caul_cost = s.cauldron_lvl * 40

    IO.puts("\n--- Gear Upgrades ---")

    IO.puts(
      "[1] Upgrade Plasma Extractor (Lv.#{s.extractor_lvl} -> #{s.extractor_lvl + 1}) — #{ext_cost} Coins"
    )

    IO.puts(
      "[2] Upgrade Elixir Cauldron  (Lv.#{s.cauldron_lvl} -> #{s.cauldron_lvl + 1}) — #{caul_cost} Coins"
    )

    IO.puts("[b] Back")

    choice = IO.gets("> ") |> to_string() |> String.trim() |> String.downcase()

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

  defp current_tier(cauldron_lvl) do
    idx = min(cauldron_lvl - 1, length(@tiers) - 1)
    Enum.at(@tiers, idx)
  end

  defp xp_for_next_level(level), do: level * 100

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

PlasmaElixir.start()
