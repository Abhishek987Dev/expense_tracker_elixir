defmodule Services.UserServices do
  alias ExpenseTracker.Repo
  alias Dtos.UsersDto

  def create_user(username, email, password, fName, lName) do
    if username == "" || email == "" || password == "" || fName == "" || lName == "" do
      {:error, "user creation value is missing"}
    else
      exiting_user = Repo.get_by(UsersDto, email: email)

      if exiting_user != nil do
        {:error, "user already exits"}
      else
        hashed_password = Pbkdf2.hash_pwd_salt(password)
        now = DateTime.utc_now()

        id = UUID.uuid4()

        user = %Models.Users{
          id: id,
          username: username,
          email: email,
          password: hashed_password,
          fName: fName,
          lName: lName,
          createdAt: now,
          updatedAt: now
        }

        Repo.insert(
          UsersDto.changeset(
            %UsersDto{id: id},
            %{
              username: username,
              email: email,
              password: hashed_password,
              fName: fName,
              lName: lName
            }
          )
        )

        {:ok, user}
      end
    end
  end

  def login_user(email, password) do
    if email == "" || password == "" do
      {:error, "user login failed as value are missing"}
    else
      exiting_user = Repo.get_by(UsersDto, email: email)

      if exiting_user == nil do
        {:error, "user does not exits"}
      else
        verify_password = Pbkdf2.verify_pass(password, exiting_user.password)

        if verify_password do
          {:ok, exiting_user}
        else
          {:error, "password is incorrect for mail #{email}"}
        end
      end
    end
  end
end
