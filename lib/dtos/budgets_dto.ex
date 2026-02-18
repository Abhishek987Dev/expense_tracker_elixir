defmodule Dtos.BudgetsDto do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :string, autogenerate: false}
  @foreign_key_type :string
  schema "budgets" do
    field(:year, :integer)
    field(:month, :integer)
    field(:amount, :decimal)
    belongs_to(:user, Dtos.UsersDto)
    belongs_to(:category, Dtos.CategoryDto)
    timestamps()
  end

  def changeset(expenses, attrs) do
    expenses
    |> cast(attrs, [:year, :month, :amount, :user_id, :category_id])
    |> validate_required([:year, :month, :amount, :user_id, :category_id])
  end
end
