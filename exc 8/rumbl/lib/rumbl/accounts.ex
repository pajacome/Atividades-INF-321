defmodule Rumbl.Accounts do
  @moduledoc """
  Contexto Accounts: API pública para gerenciamento de usuários.
  Os controllers nunca falam com o Repo diretamente, apenas com este módulo.
  """

  import Ecto.Query, warn: false

  alias Rumbl.Repo
  alias Rumbl.Accounts.User

  # READ

  def list_users do
    User
    |> order_by(asc: :id)
    |> Repo.all()
  end

  def get_user(id), do: Repo.get(User, id)

  def get_user!(id), do: Repo.get!(User, id)

  def get_user_by(params), do: Repo.get_by(User, params)

  # CREATE

  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end

  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  # UPDATE (Parte 3): aplica o changeset sobre o registro existente
  # e executa um UPDATE no banco via Repo.update/1.

  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  # DELETE (Parte 3): remove o registro do banco via Repo.delete/1.

  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  # CADASTRO E LOGIN

  def change_registration(%User{} = user, params \\ %{}) do
    User.registration_changeset(user, params)
  end

  def register_user(attrs \\ %{}) do
    %User{}
    |> User.registration_changeset(attrs)
    |> Repo.insert()
  end

  def authenticate_by_username_and_pass(username, given_pass) do
    user = get_user_by(username: username)

    cond do
      user && Pbkdf2.verify_pass(given_pass, user.password_hash) ->
        {:ok, user}

      user ->
        {:error, :unauthorized}

      true ->
        Pbkdf2.no_user_verify()
        {:error, :not_found}
    end
  end
end
