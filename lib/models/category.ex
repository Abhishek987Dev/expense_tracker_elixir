defmodule Models.Category do
  defstruct [
    :id,
    :name,
    :createdAt,
    :updatedAt
  ]

  def to_map(%__MODULE__{} = category) do
    %{
      id: category.id,
      name: category.name,
      createdAt: DateTime.to_iso8601(category.createdAt),
      updatedAt: DateTime.to_iso8601(category.updatedAt)
    }
  end

  def from_map(%{
        "id" => id,
        "name" => name,
        "createdAt" => createdAt,
        "updatedAt" => updatedAt
      }) do
    {:ok, parsed_updated_at, _} = DateTime.from_iso8601(updatedAt)
    {:ok, parsed_created_at, _} = DateTime.from_iso8601(createdAt)

    %__MODULE__{
      id: id,
      name: name,
      createdAt: parsed_created_at,
      updatedAt: parsed_updated_at
    }
  end
end
