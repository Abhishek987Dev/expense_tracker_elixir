defmodule Models.Expense do
  defstruct [
    :id,
    :description,
    :amount,
    :date,
    :user_id,
    :category_id,
    :insertedAt,
    :updatedAt,
    user: %Models.Users{},
    category: %Models.Category{}
  ]

  def to_map(%__MODULE__{} = expense) do
    %{
      id: expense.id,
      description: expense.description,
      amount: expense.amount,
      date: expense.date,
      user_id: expense.user_id,
      category_id: expense.category_id,
      insertedAt: DateTime.to_iso8601(expense.insertedAt),
      updatedAt: DateTime.to_iso8601(expense.updatedAt),
      user: Models.Users.to_map(expense.user),
      category: Models.Category.to_map(expense.category)
    }
  end

  def from_map(%{
        "id" => id,
        "description" => description,
        "amount" => amount,
        "date" => date,
        "user_id" => user_id,
        "category_id" => category_id,
        "insertedAt" => insertedAt,
        "updatedAt" => updatedAt,
        "user" => user,
        "category" => category
      }) do
    {:ok, parsed_inserted_at, _} = DateTime.from_iso8601(insertedAt)
    {:ok, parsed_updated_at, _} = DateTime.from_iso8601(updatedAt)

    %__MODULE__{
      id: id,
      description: description,
      amount: amount,
      date: date,
      user_id: user_id,
      category_id: category_id,
      insertedAt: parsed_inserted_at,
      updatedAt: parsed_updated_at,
      user: Models.Users.from_map(user),
      category: Models.Category.from_map(category)
    }
  end
end
