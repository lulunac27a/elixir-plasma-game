defmodule PlasmaElixir do
  @moduledoc """
  Simulates a Plasma Elixir spin/pull mechanic in Elixir.
  """

  @elixirs [
    %{name: "Spark Vial", rarity: :common, weight: 50},
    %{name: "Arcane Draught", rarity: :rare, weight: 30},
    %{name: "Nebulium Surge", rarity: :epic, weight: 15},
    %{name: "Singularity Brew", rarity: :legendary, weight: 5}
  ]

  @spin_costs %{
    single: 30,
    bundle: 45
  }

  def cost(mode \\ :single), do: Map.fetch!(@spin_costs, mode)

  def spin(plasma_pool \\ @elixirs, rng \\ &:rand.uniform/1) do
    total_weight = Enum.sum_by(plasma_pool, & &1.weight)
    roll = rng.(total_weight)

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

  def multi_spin(count, plasma_pool \\ @elixirs)
      when is_integer(count) and count > 0 do
    for _ <- 1..count, do: spin(plasma_pool)
  end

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
