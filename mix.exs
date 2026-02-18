defmodule ExpenseTracker.MixProject do
  use Mix.Project

  def project do
    [
      app: :expense_tracker,
      version: "0.1.0",
      elixir: "~> 1.19",
      start_permanent: Mix.env() == :prod,
      escript: escript_config(),
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger],
      mod: {ExpenseTracker, []}
    ]
  end

  defp escript_config do
    [main_module: Cli]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:pbkdf2_elixir, "~> 2.1"},
      {:uuid, "~> 1.1"},
      {:csv, "~> 3.2"},
      {:jason, "~> 1.4"},
      {:ecto_sql, "~> 3.11"},
      {:postgrex, ">= 0.0.0"},
      {:nimble_csv, "~> 1.2"}
    ]
  end
end
