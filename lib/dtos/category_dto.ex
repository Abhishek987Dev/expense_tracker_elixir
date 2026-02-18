defmodule Dtos.CategoryDto do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :string, autogenerate: false}
  schema "category" do
    field(:name, :string)
    timestamps()
  end

  def changeset(expenses, attrs) do
    expenses
    |> cast(attrs, [:name])
    |> validate_required([:name])
  end
end
