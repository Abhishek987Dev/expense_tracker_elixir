defmodule Dtos.ExpenseDto do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :string, autogenerate: false}
  @foreign_key_type :string
  schema "expenses" do
    field(:description, :string)
    field(:amount, :decimal)
    field(:date, :date)
    belongs_to(:user, Dtos.UsersDto)
    belongs_to(:category, Dtos.CategoryDto)
    timestamps()
  end

  def changeset(expenses, attrs) do
    expenses
    |> cast(attrs, [:description, :amount, :date, :user_id, :category_id])
    |> validate_required([:description, :amount, :date, :user_id, :category_id])
  end
end
