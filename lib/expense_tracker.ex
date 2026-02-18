defmodule ExpenseTracker do
  use Application

  def start(_type, _args) do
    children = [
      ExpenseTracker.Repo
    ]

    Supervisor.start_link(children, strategy: :one_for_one, name: ExpenseTracker.Supervisor)
  end
end
