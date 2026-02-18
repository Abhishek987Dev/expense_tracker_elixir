defmodule ExpenseTracker.Repo.Migrations.CreateCategories do
  use Ecto.Migration

  def change do
    create table(:category, primary_key: false) do
      add :id, :string, primary_key: true, null: false
      add :name, :string, null: false
      timestamps()
    end

    create unique_index(:category, [:name])

  end
end
