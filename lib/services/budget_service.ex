defmodule Services.BudgetService do
  alias Dtos.BudgetsDto
  alias ExpenseTracker.Repo
  alias Dtos.UsersDto
  alias Dtos.CategoryDto

  def create_budget(year, month, amount, user_id, category_id) do
    if year == "" || month == "" || amount == "" || user_id == "" || category_id == "" do
      {:error, "values are missing for making a budget, send a vaild value"}
    else
      exiting_user = Repo.get(UsersDto, user_id)

      if exiting_user == nil do
        {:error, "user doesnot exits, please login with valid user id send it for making budget"}
      else
        exiting_category = Repo.get(CategoryDto, category_id)

        if exiting_category == nil do
          {:error, "category doesnot exits"}
        else
          if amount <= 0 do
            {:error, "amount must be greater than 0"}
          else
            budget_id = UUID.uuid4()
            now = DateTime.utc_now()

            budget_model = %Models.Budgets{
              id: budget_id,
              year: year,
              month: month,
              amount: amount,
              user_id: user_id,
              category_id: category_id,
              createdAt: now,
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
              Dtos.BudgetsDto.changeset(
                %Dtos.BudgetsDto{id: budget_id},
                %{
                  year: year,
                  month: month,
                  amount: amount,
                  user_id: user_id,
                  category_id: category_id
                }
              )
            )

            {:ok, budget_model}
          end
        end
      end
    end
  end

  def get_budget() do
    {:ok,
     Repo.all(BudgetsDto)
     |> Repo.preload([:user, :category])
     |> Enum.map(fn budget ->
       %Models.Budgets{
         id: budget.id,
         year: budget.year,
         month: budget.month,
         amount: budget.amount,
         user_id: budget.user_id,
         category_id: budget.category_id,
         createdAt: budget.inserted_at,
         updatedAt: budget.updated_at,
         user: %Models.Users{
           id: budget.user.id,
           username: budget.user.username,
           email: budget.user.email,
           password: budget.user.password,
           fName: budget.user.fName,
           lName: budget.user.lName,
           createdAt: budget.user.inserted_at,
           updatedAt: budget.user.updated_at
         },
         category: %Models.Category{
           id: budget.category.id,
           name: budget.category.name,
           createdAt: budget.category.inserted_at,
           updatedAt: budget.category.updated_at
         }
       }
     end)}
  end

  def get_budget_via_id(id) do
    if id == "" do
      {:error, "budget with #{id} doesnot exits"}
    else
      exiting_budget = Repo.get(BudgetsDto, id) |> Repo.preload([:user, :category])

      if exiting_budget do
        {:ok,
         %Models.Budgets{
           id: exiting_budget.id,
           year: exiting_budget.year,
           month: exiting_budget.month,
           amount: exiting_budget.amount,
           user_id: exiting_budget.user_id,
           category_id: exiting_budget.category_id,
           createdAt: exiting_budget.inserted_at,
           updatedAt: exiting_budget.updated_at,
           user: %Models.Users{
             id: exiting_budget.user.id,
             username: exiting_budget.user.username,
             email: exiting_budget.user.email,
             password: exiting_budget.user.password,
             fName: exiting_budget.user.fName,
             lName: exiting_budget.user.lName,
             createdAt: exiting_budget.user.inserted_at,
             updatedAt: exiting_budget.user.updated_at
           },
           category: %Models.Category{
             id: exiting_budget.category.id,
             name: exiting_budget.category.name,
             createdAt: exiting_budget.category.inserted_at,
             updatedAt: exiting_budget.category.updated_at
           }
         }}
      else
        {:error, "budget with #{id} doesnot exits"}
      end
    end
  end

  def update_budget_via_id(id, year, month, amount) do
    if id == "" || year == "" || month == "" || amount == "" do
      {:error, "values are missing for updating budget"}
    else
      exiting_budget = Repo.get(BudgetsDto, id) |> Repo.preload([:user, :category])

      if exiting_budget do
        exiting_budget
        |> BudgetsDto.changeset(%{year: year, month: month, amount: amount})
        |> Repo.update()

        {:ok,
         %Models.Budgets{
           id: exiting_budget.id,
           year: year,
           month: month,
           amount: amount,
           user_id: exiting_budget.user_id,
           category_id: exiting_budget.category_id,
           createdAt: exiting_budget.inserted_at,
           updatedAt: DateTime.utc_now(),
           user: %Models.Users{
             id: exiting_budget.user.id,
             username: exiting_budget.user.username,
             email: exiting_budget.user.email,
             password: exiting_budget.user.password,
             fName: exiting_budget.user.fName,
             lName: exiting_budget.user.lName,
             createdAt: exiting_budget.user.inserted_at,
             updatedAt: exiting_budget.user.updated_at
           },
           category: %Models.Category{
             id: exiting_budget.category.id,
             name: exiting_budget.category.name,
             createdAt: exiting_budget.category.inserted_at,
             updatedAt: exiting_budget.category.updated_at
           }
         }}
      else
        {:error, "budget with #{id} doesnot exits"}
      end
    end
  end

  def delete_budget_via_id(id) do
    if id == "" do
      {:error, "budget id is missing"}
    else
      exiting_budget = Repo.get(BudgetsDto, id)

      if exiting_budget do
        Repo.delete(exiting_budget)
        {:ok, "budget with id #{id} is deleted sucessfully"}
      else
        {:error, "budget with #{id} not found"}
      end
    end
  end
end
