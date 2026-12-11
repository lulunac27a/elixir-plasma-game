defmodule PlasmaElixir do
  @moduledoc """
  Simulates a Plasma Elixir spin/pull mechanic in Elixir.
  """

  # define the available elixirs in the game, each with a name, rarity, and weight for determining the probability of being pulled during a spin.
  @elixirs [
    %{name: "Spark Vial", rarity: :common, weight: 50},
    %{name: "Arcane Draught", rarity: :rare, weight: 30},
    %{name: "Nebulium Surge", rarity: :epic, weight: 15},
    %{name: "Singularity Brew", rarity: :legendary, weight: 5}
  ]

  # define the costs for spinning the elixir pull mechanic, with different costs for single spins and bundle spins.
  @spin_costs %{
    single: 30,
    bundle: 45
  }

  # returns the cost of spinning based on the specified mode, either :single or :bundle. If an invalid mode is provided, it raises a KeyError.
  def cost(mode \\ :single), do: Map.fetch!(@spin_costs, mode)

  # performs a single spin/pull from the specified plasma pool (defaulting to @elixirs) using a random number generator (defaulting to :rand.uniform/1). It calculates the total weight of the items in the pool, generates a random roll, and selects an item based on the weighted probabilities.
  def spin(plasma_pool \\ @elixirs, rng \\ &:rand.uniform/1) do
    total_weight = Enum.sum_by(plasma_pool, & &1.weight)
    roll = rng.(total_weight)

    # selects an item from the plasma pool based on the random roll and the cumulative weights of the items. It uses Enum.reduce_while to iterate through the items, accumulating their weights until it finds the item corresponding to the roll.
    {selected, _} =
      Enum.reduce_while(plasma_pool, {nil, 0}, fn item, {_acc, cumulative} ->
        next_cumulative = cumulative + item.weight

        if roll <= next_cumulative do
          {:halt, {item, next_cumulative}}
        else
          {:cont, {nil, next_cumulative}}
        end
      end)

    selected
  end

  # performs multiple spins/pulls from the specified plasma pool (defaulting to @elixirs) by calling the spin function count times. It returns a list of the selected items from each spin.
  def multi_spin(count, plasma_pool \\ @elixirs)
      when is_integer(count) and count > 0 do
    for _ <- 1..count, do: spin(plasma_pool)
  end

  # performs a bundle spin/pull from the specified plasma pool (defaulting to @elixirs). It guarantees at least one rare or higher item in the final spin by first performing two regular spins and then ensuring that the last spin selects an item from a filtered list of rare or better items. It returns a list of the selected items from the bundle spin.
  def bundle_spin(plasma_pool \\ @elixirs) do
    # Guarantees at least one :rare or higher pull on the final spin
    first_two = multi_spin(2, plasma_pool)

    rare_or_better =
      Enum.filter(plasma_pool, &(&1.rarity in [:rare, :epic, :legendary]))

    guaranteed_pull = spin(rare_or_better)

    first_two ++ [guaranteed_pull]
  end
end

# Example usage in IEx or script:
# PlasmaElixir.spin()
# PlasmaElixir.bundle_spin()
