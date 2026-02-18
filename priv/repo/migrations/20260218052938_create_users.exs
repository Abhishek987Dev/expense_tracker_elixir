defmodule ExpenseTracker.Repo.Migrations.CreateUsers do
  use Ecto.Migration

  def change do
    create table(:users, primary_key: false) do
      add :id, :string, primary_key: true, null: false
      add :username, :string, null: false
      add :email, :string, null: false
      add :password, :string, null: false
      add :fName, :string
      add :lName, :string
      timestamps()
    end


    create unique_index(:users, [:email])
    create unique_index(:users, [:username])
  end
end
