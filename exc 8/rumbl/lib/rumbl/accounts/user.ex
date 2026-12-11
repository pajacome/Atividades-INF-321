defmodule Rumbl.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :name, :string
    field :username, :string
    field :password, :string, virtual: true
    field :password_hash, :string

    timestamps()
  end

  @doc """
  Changeset de cadastro/edição de usuário.

  - `cast/3` filtra apenas os campos permitidos (evita atribuição em massa);
  - `validate_required/2` exige name e username;
  - `validate_length/3` limita o username entre 1 e 20 caracteres;
  - `validate_format/3` (Parte 1 da atividade) aceita apenas letras, números e underline;
  - `unique_constraint/2` converte a violação do índice único do banco em erro de changeset.
  """
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :username])
    |> validate_required([:name, :username])
    |> validate_length(:username, min: 1, max: 20)
    |> validate_format(:username, ~r/^[a-zA-Z0-9_]+$/,
      message: "deve conter apenas letras, números e underlines"
    )
    |> unique_constraint(:username)
  end

  @doc "Changeset de cadastro: valida a senha e grava apenas o hash."
  def registration_changeset(user, params) do
    user
    |> changeset(params)
    |> cast(params, [:password])
    |> validate_required([:password])
    |> validate_length(:password, min: 6, max: 100)
    |> put_pass_hash()
  end

  defp put_pass_hash(changeset) do
    case changeset do
      %Ecto.Changeset{valid?: true, changes: %{password: pass}} ->
        put_change(changeset, :password_hash, Pbkdf2.hash_pwd_salt(pass))

      _ ->
        changeset
    end
  end
end
