defmodule Models.Users do
  defstruct [
    :id,
    :username,
    :password,
    :fName,
    :lName,
    :email,
    :createdAt,
    :updatedAt
  ]

  def to_map(%__MODULE__{} = users) do
    %{
      id: users.id,
      username: users.username,
      password: users.password,
      fName: users.fName,
      lName: users.lName,
      email: users.email,
      createdAt: DateTime.to_iso8601(users.createdAt),
      updatedAt: DateTime.to_iso8601(users.updatedAt)
    }
  end

  def from_map(%{
        "id" => id,
        "username" => username,
        "fName" => fName,
        "lName" => lName,
        "email" => email,
        "createdAt" => createdAt,
        "updatedAt" => updatedAt
      }) do
    {:ok, parsed_created_at, _} = DateTime.from_iso8601(createdAt)
    {:ok, parsed_updated_at, _} = DateTime.from_iso8601(updatedAt)

    %__MODULE__{
      id: id,
      username: username,
      fName: fName,
      lName: lName,
      email: email,
      createdAt: parsed_created_at,
      updatedAt: parsed_updated_at
    }
  end
end
