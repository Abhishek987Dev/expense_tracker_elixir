defmodule ExpenseTracker.Repo.Migrations.CreateBudgets do
  use Ecto.Migration

  def change do
    create table(:budgets, primary_key: false) do
      add :id, :string, primary_key: true, null: false
      add :year, :integer, null: false
      add :month, :integer, null: false
      add :amount, :decimal, null: false
      add :user_id, references(:users, type: :string), null: false
      add :category_id, references(:category, type: :string), null: false
      timestamps()
    end

    create index(:budgets, [:user_id])
    create index(:budgets, [:category_id])
    create unique_index(:budgets, [:user_id, :category_id, :year, :month])
  end
end
