defmodule Rumbl.AccountsTest do
  use Rumbl.DataCase

  alias Rumbl.Accounts
  alias Rumbl.Accounts.User

  @valid %{name: "José", username: "jose_valim"}

  test "create_user/1 com dados válidos insere no banco" do
    assert {:ok, %User{} = user} = Accounts.create_user(@valid)
    assert Accounts.get_user!(user.id).username == "jose_valim"
  end

  test "validate_format rejeita caracteres especiais no username" do
    changeset = Accounts.change_user(%User{}, %{name: "Test", username: "user@invalid!"})
    refute changeset.valid?
    assert %{username: ["deve conter apenas letras, números e underlines"]} = errors_on(changeset)

    assert {:error, changeset} = Accounts.create_user(%{name: "Jose", username: "jose valim"})
    assert "deve conter apenas letras, números e underlines" in errors_on(changeset).username
  end

  test "username único" do
    {:ok, _} = Accounts.create_user(@valid)
    assert {:error, changeset} = Accounts.create_user(@valid)
    assert "has already been taken" in errors_on(changeset).username
  end

  test "update_user/2 altera o registro no banco" do
    {:ok, user} = Accounts.create_user(@valid)
    assert {:ok, updated} = Accounts.update_user(user, %{name: "Novo Nome"})
    assert Accounts.get_user!(user.id).name == "Novo Nome"
    assert updated.username == "jose_valim"
    assert {:error, _} = Accounts.update_user(user, %{username: "inválido!"})
  end

  test "delete_user/1 remove o registro do banco" do
    {:ok, user} = Accounts.create_user(@valid)
    assert {:ok, _} = Accounts.delete_user(user)
    assert Accounts.get_user(user.id) == nil
  end
end
