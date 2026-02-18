defmodule Dtos.UsersDto do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :string, autogenerate: false}
  schema "users" do
    field(:username, :string)
    field(:email, :string)
    field(:password, :string)
    field(:fName, :string)
    field(:lName, :string)
    timestamps()
  end

  def changeset(users, attrs) do
    users
    |> cast(attrs, [:username, :email, :password, :fName, :lName])
    |> validate_required([:username, :email, :password, :fName, :lName])
  end
end
