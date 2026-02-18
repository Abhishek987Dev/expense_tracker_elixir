defmodule Services.ExpenseService do
  alias ExpenseTracker.Repo
  alias Dtos.ExpenseDto
  alias Dtos.UsersDto
  alias Dtos.CategoryDto
  alias NimbleCSV.RFC4180, as: CSV
  import Ecto.Query

  @export_file_name "expenses.csv"
  @headers [
    "id",
    "description",
    "amount",
    "date",
    "username",
    "category",
    "inserted_at"
  ]

  def summary_expense do
    total =
      Repo.all(Dtos.ExpenseDto)
      |> Enum.reduce(Decimal.new("0"), fn expense, acc ->
        Decimal.add(acc, expense.amount)
      end)

    {:ok, total}
  end

  def export_expense_to_csv(file_name \\ @export_file_name) do
    expenses =
      Repo.all(
        from(e in Dtos.ExpenseDto,
          join: u in assoc(e, :user),
          join: c in assoc(e, :category),
          preload: [user: u, category: c]
        )
      )

    rows =
      expenses
      |> Enum.map(fn e ->
        [
          e.id,
          e.description,
          Decimal.to_string(e.amount),
          Date.to_string(e.date),
          e.user.username,
          e.category.name,
          NaiveDateTime.to_string(e.inserted_at)
        ]
      end)

    csv =
      [@headers | rows]
      |> CSV.dump_to_iodata()

    File.write!(file_name, csv)

    {:ok, "expenses.csv exported successfully"}
  end

  def create_expense(description, amount, date, user_id, category_id) do
    if description == "" || amount == "" || user_id == "" || category_id == "" do
      {:error, "values are missing for creating expense"}
    else
      exiting_user = Repo.get(UsersDto, user_id)

      if exiting_user == nil do
        {:error, "user does not exist"}
      else
        exiting_category = Repo.get(CategoryDto, category_id)

        if exiting_category == nil do
          {:error, "category does not exist"}
        else
          if amount <= 0 do
            {:error, "amount must be greater than 0"}
          else
            expense_id = UUID.uuid4()
            now = DateTime.utc_now()

            expense_model = %Models.Expense{
              id: expense_id,
              description: description,
              amount: amount,
              date: date,
              user_id: user_id,
              category_id: category_id,
              insertedAt: now,
              updatedAt: now,
              user: %Models.Users{
                id: exiting_user.id,
                username: exiting_user.username,
                email: exiting_user.email,
                password: exiting_user.password,
                fName: exiting_user.fName,
                lName: exiting_user.lName,
                createdAt: exiting_user.inserted_at,
                updatedAt: exiting_user.updated_at
              },
              category: %Models.Category{
                id: exiting_category.id,
                name: exiting_category.name,
                createdAt: exiting_category.inserted_at,
                updatedAt: exiting_category.updated_at
              }
            }

            Repo.insert(
              ExpenseDto.changeset(
                %ExpenseDto{id: expense_id},
                %{
                  description: description,
                  amount: amount,
                  date: date,
                  user_id: user_id,
                  category_id: category_id
                }
              )
            )

            {:ok, expense_model}
          end
        end
      end
    end
  end

  def get_all_expense() do
    {:ok,
     Repo.all(ExpenseDto)
     |> Repo.preload([:user, :category])
     |> Enum.map(fn expense ->
       %Models.Expense{
         id: expense.id,
         description: expense.description,
         amount: expense.amount,
         date: expense.date,
         user_id: expense.user_id,
         category_id: expense.category_id,
         insertedAt: expense.inserted_at,
         updatedAt: expense.updated_at,
         user: %Models.Users{
           id: expense.user.id,
           username: expense.user.username,
           email: expense.user.email,
           password: expense.user.password,
           fName: expense.user.fName,
           lName: expense.user.lName,
           createdAt: expense.user.inserted_at,
           updatedAt: expense.user.updated_at
         },
         category: %Models.Category{
           id: expense.category.id,
           name: expense.category.name,
           createdAt: expense.category.inserted_at,
           updatedAt: expense.category.updated_at
         }
       }
     end)}
  end

  def get_expense_via_id(id) do
    if id == "" do
      {:error, "expense id is missing"}
    else
      expense = Repo.get(ExpenseDto, id) |> Repo.preload([:user, :category])

      if expense do
        {:ok,
         %Models.Expense{
           id: expense.id,
           description: expense.description,
           amount: expense.amount,
           date: expense.date,
           user_id: expense.user_id,
           category_id: expense.category_id,
           insertedAt: expense.inserted_at,
           updatedAt: expense.updated_at,
           user: %Models.Users{
             id: expense.user.id,
             username: expense.user.username,
             email: expense.user.email,
             password: expense.user.password,
             fName: expense.user.fName,
             lName: expense.user.lName,
             createdAt: expense.user.inserted_at,
             updatedAt: expense.user.updated_at
           },
           category: %Models.Category{
             id: expense.category.id,
             name: expense.category.name,
             createdAt: expense.category.inserted_at,
             updatedAt: expense.category.updated_at
           }
         }}
      else
        {:error, "expense with #{id} not found"}
      end
    end
  end

  def delete_expense_via_id(id) do
    if id == "" do
      {:error, "expense id is missing"}
    else
      expense = Repo.get(ExpenseDto, id)

      if expense do
        Repo.delete(expense)
        {:ok, "expense with id #{id} deleted successfully"}
      else
        {:error, "expense with #{id} not found"}
      end
    end
  end

  def update_expense(id, description, amount, date) do
    if id == "" || description == "" || amount == "" do
      {:error, "values are missing for updating expense"}
    else
      expense = Repo.get(ExpenseDto, id) |> Repo.preload([:user, :category])

      if expense do
        expense
        |> ExpenseDto.changeset(%{description: description, amount: amount, date: date})
        |> Repo.update()

        {:ok,
         %Models.Expense{
           id: expense.id,
           description: description,
           amount: amount,
           date: date,
           user_id: expense.user_id,
           category_id: expense.category_id,
           insertedAt: expense.inserted_at,
           updatedAt: DateTime.utc_now(),
           user: %Models.Users{
             id: expense.user.id,
             username: expense.user.username,
             email: expense.user.email,
             password: expense.user.password,
             fName: expense.user.fName,
             lName: expense.user.lName,
             createdAt: expense.user.inserted_at,
             updatedAt: expense.user.updated_at
           },
           category: %Models.Category{
             id: expense.category.id,
             name: expense.category.name,
             createdAt: expense.category.inserted_at,
             updatedAt: expense.category.updated_at
           }
         }}
      else
        {:error, "expense with #{id} not found"}
      end
    end
  end
end
