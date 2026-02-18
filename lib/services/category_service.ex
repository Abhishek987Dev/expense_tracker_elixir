defmodule Services.CategoryService do
  alias ExpenseTracker.Repo
  alias Dtos.CategoryDto

  def create_category(name) do
    if name == "" do
      {:error, "categoty should have name"}
    else
      exiting_category = Repo.get_by(CategoryDto, name: name)

      if exiting_category != nil do
        {:error, "Category with this name exits, try to update it"}
      else
        now = DateTime.utc_now()
        category_id = UUID.uuid4()

        category_model = %Models.Category{
          id: category_id,
          name: name,
          createdAt: now,
          updatedAt: now
        }

        Repo.insert(CategoryDto.changeset(%CategoryDto{id: category_id}, %{name: name}))
        {:ok, category_model}
      end
    end
  end

  def update_category(id, new_name) do
    if id == "" || new_name == "" do
      {:error, "data cannot be empty"}
    else
      now = DateTime.utc_now()
      exiting_category = Repo.get(CategoryDto, id)

      if exiting_category == nil do
        {:error, "Category with this name doesnot exits, try to make it"}
      else
        updated_category = %Models.Category{
          id: exiting_category.id,
          name: new_name,
          createdAt: exiting_category.inserted_at,
          updatedAt: now
        }

        exiting_category |> CategoryDto.changeset(%{name: new_name}) |> Repo.update()
        {:ok, updated_category}
      end
    end
  end

  def delete_category(id) do
    if id == "" do
      {:error, "category id is missing"}
    else
      exiting_category = Repo.get(CategoryDto, id)

      if exiting_category do
        Repo.delete(exiting_category)
        {:ok, "category is deleted succesfully"}
      else
        {:error, "Category is not found with this id"}
      end
    end
  end

  def get_all_category() do
    {:ok,
     Repo.all(CategoryDto)
     |> Enum.map(fn category ->
       %Models.Category{
         id: category.id,
         name: category.name,
         createdAt: category.inserted_at,
         updatedAt: category.updated_at
       }
     end)}
  end

  def get_category_via_id(id) do
    if id == "" do
      {:error, "category id is missing"}
    else
      exiting_category = Repo.get!(CategoryDto, id)

      if exiting_category do
        {:ok,
         %Models.Category{
           id: exiting_category.id,
           name: exiting_category.name,
           createdAt: exiting_category.inserted_at,
           updatedAt: exiting_category.updated_at
         }}
      else
        {:error, "Category is not found with this id"}
      end
    end
  end
end
