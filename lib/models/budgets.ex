defmodule Models.Budgets do
  defstruct [
    :id,
    :year,
    :month,
    :amount,
    :user_id,
    :category_id,
    :createdAt,
    :updatedAt,
    user: %Models.Users{},
    category: %Models.Category{}
  ]

  def to_map(%__MODULE__{} = budgets) do
    %{
      id: budgets.id,
      year: budgets.year,
      month: budgets.month,
      amount: budgets.amount,
      user_id: budgets.user_id,
      category_id: budgets.category_id,
      createdAt: DateTime.to_iso8601(budgets.createdAt),
      updatedAt: DateTime.to_iso8601(budgets.updatedAt),
      user: Models.Users.to_map(budgets.user),
      category: Models.Category.to_map(budgets.category)
    }
  end

  def from_map(%{
        "id" => id,
        "year" => year,
        "month" => month,
        "amount" => amount,
        "user_id" => user_id,
        "category_id" => category_id,
        "createdAt" => createdAt,
        "updatedAt" => updatedAt,
        "user" => user,
        "category" => category
      }) do
    {:ok, parsed_created_at, _} = DateTime.from_iso8601(createdAt)
    {:ok, parsed_updated_at, _} = DateTime.from_iso8601(updatedAt)

    %__MODULE__{
      id: id,
      year: year,
      month: month,
      amount: amount,
      user_id: user_id,
      category_id: category_id,
      createdAt: parsed_created_at,
      updatedAt: parsed_updated_at,
      user: Models.Users.from_map(user),
      category: Models.Category.from_map(category)
    }
  end
end
