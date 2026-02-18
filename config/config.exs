import Config

config :expense_tracker, ExpenseTracker.Repo,
  database: "expense_app_dev",
  username: "postgres",
  password: "root",
  hostname: "localhost"

config :expense_tracker,
  ecto_repos: [ExpenseTracker.Repo]
