defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase

  alias Rumbl.Accounts

  defp user_fixture do
    {:ok, user} = Accounts.create_user(%{name: "Ana", username: "ana"})
    user
  end

  test "index lista usuários", %{conn: conn} do
    user_fixture()
    conn = get(conn, ~p"/users")
    assert html_response(conn, 200) =~ "Listing Users"
    assert html_response(conn, 200) =~ "ana"
  end

  test "create com username inválido mostra erro de formato", %{conn: conn} do
    conn = post(conn, ~p"/users", user: %{name: "Jose", username: "jose valim"})
    assert html_response(conn, 200) =~ "deve conter apenas letras, números e underlines"
  end

  test "create válido redireciona para /users", %{conn: conn} do
    conn = post(conn, ~p"/users", user: %{name: "Jose", username: "jose_valim"})
    assert redirected_to(conn) == ~p"/users"
  end

  test "edit e update modificam o usuário", %{conn: conn} do
    user = user_fixture()
    assert html_response(get(conn, ~p"/users/#{user}/edit"), 200) =~ "Edit User"

    conn = put(conn, ~p"/users/#{user}", user: %{name: "Ana Maria"})
    assert redirected_to(conn) == ~p"/users/#{user}"
    assert Accounts.get_user!(user.id).name == "Ana Maria"
  end

  test "update inválido re-renderiza edit com erro", %{conn: conn} do
    user = user_fixture()
    conn = put(conn, ~p"/users/#{user}", user: %{username: "a b"})
    assert html_response(conn, 200) =~ "Edit User"
  end

  test "delete remove o usuário", %{conn: conn} do
    user = user_fixture()
    conn = delete(conn, ~p"/users/#{user}")
    assert redirected_to(conn) == ~p"/users"
    assert Accounts.get_user(user.id) == nil
  end
end
