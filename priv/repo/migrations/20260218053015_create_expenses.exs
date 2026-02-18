defmodule ExpenseTracker.Repo.Migrations.CreateExpenses do
  use Ecto.Migration

  def change do
    create table(:expenses, primary_key: false) do
      add :id, :string, primary_key: true, null: false
      add :description, :string
      add :amount, :decimal, null: false
      add :date, :date, null: false
      add :user_id, references(:users, type: :string), null: false
      add :category_id, references(:category, type: :string), null: false
      timestamps()
    end

    create index(:expenses, [:user_id])
    create index(:expenses, [:category_id])
  end
end
