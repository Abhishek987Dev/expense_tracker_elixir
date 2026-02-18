defmodule Cli do
  alias Services.{UserServices, CategoryService, BudgetService, ExpenseService}
  alias IO.ANSI, as: Ansi

  def main(_args) do
    {:ok, _} = Application.ensure_all_started(:expense_tracker)
    start()
  end

  def start() do
    print_banner()

    guest_menu()
  end

  defp guest_menu() do
    print_menu("Main Menu", [
      "Register",
      "Login",
      "Exit"
    ])

    case prompt("Choose") do
      "1" ->
        register()
        guest_menu()

      "2" ->
        case login() do
          {:ok, user} ->
            user_menu(user)

          {:error, msg} ->
            IO.puts("Error: #{msg}")
            guest_menu()
        end

      "3" ->
        IO.puts("Goodbye!")
        System.halt(0)

      _ ->
        IO.puts("Invalid choice.")
        guest_menu()
    end
  end

  defp user_menu(user) do
    IO.puts("""
    \n=== Welcome, #{user.username} ===
    1. Manage Categories
    2. Manage Budgets
    3. Manage Expenses
    4. Logout
    """)

    case prompt("Choose") do
      "1" ->
        category_menu()
        user_menu(user)

      "2" ->
        budget_menu(user)
        user_menu(user)

      "3" ->
        expense_menu(user)
        user_menu(user)

      "4" ->
        IO.puts("Logged out.")
        guest_menu()

      _ ->
        IO.puts("Invalid choice.")
        user_menu(user)
    end
  end

  defp register() do
    print_section("Register")
    username = prompt("Username")
    email = prompt("Email")
    password = prompt_password("Password")
    fName = prompt("First name")
    lName = prompt("Last name")

    case UserServices.create_user(username, email, password, fName, lName) do
      {:ok, user} -> IO.puts("Registered successfully! Welcome, #{user.username}.")
      {:error, msg} -> IO.puts("Error: #{msg}")
    end
  end

  defp login() do
    print_section("Login")
    email = prompt("Email")
    password = prompt_password("Password")

    case UserServices.login_user(email, password) do
      {:ok, user} ->
        IO.puts("Login successful!")
        {:ok, user}

      {:error, msg} ->
        {:error, msg}
    end
  end

  defp category_menu() do
    print_menu("Categories", [
      "List all categories",
      "Get category by ID",
      "Create category",
      "Update category",
      "Delete category",
      "Back"
    ])

    case prompt("Choose") do
      "1" ->
        {:ok, cats} = CategoryService.get_all_category()
        IO.puts("\n--- Categories ---")
        Enum.each(cats, fn c -> IO.puts("  [#{c.id}] #{c.name}") end)
        category_menu()

      "2" ->
        id = prompt("Category ID")

        case CategoryService.get_category_via_id(id) do
          {:ok, c} -> IO.puts("  [#{c.id}] #{c.name}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        category_menu()

      "3" ->
        name = prompt("Category name")

        case CategoryService.create_category(name) do
          {:ok, c} -> IO.puts("Created: [#{c.id}] #{c.name}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        category_menu()

      "4" ->
        id = prompt("Category ID to update")
        new_name = prompt("New name")

        case CategoryService.update_category(id, new_name) do
          {:ok, c} -> IO.puts("Updated: [#{c.id}] #{c.name}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        category_menu()

      "5" ->
        id = prompt("Category ID to delete")

        case CategoryService.delete_category(id) do
          {:ok, msg} -> IO.puts(msg)
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        category_menu()

      "6" ->
        :ok

      _ ->
        IO.puts("Invalid choice.")
        category_menu()
    end
  end

  defp budget_menu(user) do
    print_menu("Budgets", [
      "List all budgets",
      "Get budget by ID",
      "Create budget",
      "Update budget",
      "Delete budget",
      "Back"
    ])

    case prompt("Choose") do
      "1" ->
        {:ok, budgets} = BudgetService.get_budget()
        IO.puts("\n--- Budgets ---")

        Enum.each(budgets, fn b ->
          IO.puts("  [#{b.id}] #{b.year}/#{b.month} | #{b.category.name} | Amount: #{b.amount}")
        end)

        budget_menu(user)

      "2" ->
        id = prompt("Budget ID")

        case BudgetService.get_budget_via_id(id) do
          {:ok, b} -> print_budget(b)
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        budget_menu(user)

      "3" ->
        IO.puts("\n--- Create Budget ---")
        year = prompt("Year (e.g. 2025)") |> String.to_integer()
        month = prompt("Month (1-12)") |> String.to_integer()
        amount = prompt("Amount") |> Decimal.new()
        category_id = prompt("Category ID")

        case BudgetService.create_budget(year, month, amount, user.id, category_id) do
          {:ok, b} -> IO.puts("Budget created! ID: #{b.id}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        budget_menu(user)

      "4" ->
        id = prompt("Budget ID to update")
        year = prompt("New year") |> String.to_integer()
        month = prompt("New month") |> String.to_integer()
        amount = prompt("New amount") |> Decimal.new()

        case BudgetService.update_budget_via_id(id, year, month, amount) do
          {:ok, b} -> IO.puts("Updated! ID: #{b.id}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        budget_menu(user)

      "5" ->
        id = prompt("Budget ID to delete")

        case BudgetService.delete_budget_via_id(id) do
          {:ok, msg} -> IO.puts(msg)
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        budget_menu(user)

      "6" ->
        :ok

      _ ->
        IO.puts("Invalid choice.")
        budget_menu(user)
    end
  end

  defp expense_menu(user) do
    print_menu("Expenses", [
      "List all expenses",
      "Get expense by ID",
      "Create expense",
      "Update expense",
      "Delete expense",
      "Summary (total)",
      "Export to CSV",
      "Back"
    ])

    case prompt("Choose") do
      "1" ->
        {:ok, expenses} = ExpenseService.get_all_expense()
        IO.puts("\n--- Expenses ---")

        Enum.each(expenses, fn e ->
          IO.puts("  [#{e.id}] #{e.date} | #{e.category.name} | #{e.description} | #{e.amount}")
        end)

        expense_menu(user)

      "2" ->
        id = prompt("Expense ID")

        case ExpenseService.get_expense_via_id(id) do
          {:ok, e} -> print_expense(e)
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        expense_menu(user)

      "3" ->
        IO.puts("\n--- Create Expense ---")
        description = prompt("Description")
        amount = prompt("Amount") |> Decimal.new()
        date = prompt("Date (YYYY-MM-DD)") |> Date.from_iso8601!()
        category_id = prompt("Category ID")

        case ExpenseService.create_expense(description, amount, date, user.id, category_id) do
          {:ok, e} -> IO.puts("Expense created! ID: #{e.id}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        expense_menu(user)

      "4" ->
        id = prompt("Expense ID to update")
        description = prompt("New description")
        amount = prompt("New amount") |> Decimal.new()
        date = prompt("New date (YYYY-MM-DD)") |> Date.from_iso8601!()

        case ExpenseService.update_expense(id, description, amount, date) do
          {:ok, e} -> IO.puts("Updated! ID: #{e.id}")
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        expense_menu(user)

      "5" ->
        id = prompt("Expense ID to delete")

        case ExpenseService.delete_expense_via_id(id) do
          {:ok, msg} -> IO.puts(msg)
          {:error, msg} -> IO.puts("Error: #{msg}")
        end

        expense_menu(user)

      "6" ->
        {:ok, total} = ExpenseService.summary_expense()
        IO.puts("\n  Total expenses: #{total}")

        expense_menu(user)

      "7" ->
        file_name = prompt("Export file name (leave blank for default 'expenses.csv')")

        {:ok, msg} =
          if file_name == "",
            do: ExpenseService.export_expense_to_csv(),
            else: ExpenseService.export_expense_to_csv(file_name)

        IO.puts(msg)

        expense_menu(user)

      "8" ->
        :ok

      _ ->
        IO.puts("Invalid choice.")
        expense_menu(user)
    end
  end

  defp prompt(label) do
    IO.gets("#{label}: ") |> String.trim()
  end

  defp prompt_password(label) do
    IO.write("#{label}: ")

    case :io.get_password() do
      pwd when is_list(pwd) ->
        IO.puts("")
        List.to_string(pwd) |> String.trim()

      _ ->
        IO.gets("") |> String.trim()
    end
  end

  defp print_budget(b) do
    IO.puts("""
      ID       : #{b.id}
      Period   : #{b.year}/#{b.month}
      Amount   : #{b.amount}
      Category : #{b.category.name}
      User     : #{b.user.username}
    """)
  end

  defp print_expense(e) do
    IO.puts("""
      ID          : #{e.id}
      Date        : #{e.date}
      Description : #{e.description}
      Amount      : #{e.amount}
      Category    : #{e.category.name}
      User        : #{e.user.username}
    """)
  end

  defp print_banner do
    IO.puts([
      Ansi.light_blue(),
      "\n  ╔══════════════════════════════╗",
      "\n  ║    EXPENSE TRACKER CLI       ║",
      "\n  ╚══════════════════════════════╝\n",
      Ansi.reset()
    ])
  end

  defp print_menu(title, items) do
    print_section(title)

    items
    |> Enum.with_index(1)
    |> Enum.each(fn {item, idx} ->
      IO.puts("  #{Ansi.cyan()}#{idx}.#{Ansi.reset()} #{item}")
    end)

    IO.puts(" ")
  end

  defp print_section(title) do
    IO.puts(["\n", Ansi.yellow(), "== #{title} ==", Ansi.reset()])
  end
end
