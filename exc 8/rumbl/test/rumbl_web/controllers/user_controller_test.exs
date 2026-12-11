defmodule RumblWeb.UserControllerTest do
  use RumblWeb.ConnCase

  alias Rumbl.Accounts

  defp user_fixture(username \\ "ana") do
    {:ok, user} =
      Accounts.register_user(%{name: "Ana", username: username, password: "secret123"})

    user
  end

  defp login(conn, user), do: init_test_session(conn, user_id: user.id)

  test "sem login, index redireciona para a home", %{conn: conn} do
    conn = get(conn, ~p"/users")
    assert redirected_to(conn) == ~p"/"

    assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
             "You must be logged in to access that page"
  end

  test "index lista usuários", %{conn: conn} do
    user = user_fixture()
    conn = conn |> login(user) |> get(~p"/users")
    assert html_response(conn, 200) =~ "Listing Users"
    assert html_response(conn, 200) =~ "ana"
  end

  test "create com username inválido mostra erro de formato", %{conn: conn} do
    conn =
      post(conn, ~p"/users", user: %{name: "Jose", username: "jose valim", password: "secret123"})

    assert html_response(conn, 200) =~ "deve conter apenas letras, números e underlines"
  end

  test "create válido redireciona para /users já logado", %{conn: conn} do
    conn =
      post(conn, ~p"/users", user: %{name: "Jose", username: "jose_valim", password: "secret123"})

    assert redirected_to(conn) == ~p"/users"
    assert get_session(conn, :user_id)
  end

  test "edit e update modificam o próprio usuário", %{conn: conn} do
    user = user_fixture()
    conn = login(conn, user)
    assert html_response(get(conn, ~p"/users/#{user}/edit"), 200) =~ "Edit User"

    conn = put(conn, ~p"/users/#{user}", user: %{name: "Ana Maria"})
    assert redirected_to(conn) == ~p"/users/#{user}"
    assert Accounts.get_user!(user.id).name == "Ana Maria"
  end

  test "update inválido re-renderiza edit com erro", %{conn: conn} do
    user = user_fixture()
    conn = conn |> login(user) |> put(~p"/users/#{user}", user: %{username: "a b"})
    assert html_response(conn, 200) =~ "Edit User"
  end

  test "não deixa editar outro usuário", %{conn: conn} do
    jose = user_fixture("jose")
    maria = user_fixture("maria")
    conn = login(conn, jose)

    conn1 = get(conn, ~p"/users/#{maria}/edit")
    assert redirected_to(conn1) == ~p"/users"
    assert Phoenix.Flash.get(conn1.assigns.flash, :error) == "You cannot edit other users"

    conn2 = put(conn, ~p"/users/#{maria}", user: %{name: "Hacked"})
    assert redirected_to(conn2) == ~p"/users"
    assert Accounts.get_user!(maria.id).name == "Ana"
  end

  test "delete remove o usuário", %{conn: conn} do
    user = user_fixture()
    conn = delete(conn, ~p"/users/#{user}")
    assert redirected_to(conn) == ~p"/users"
    assert Accounts.get_user(user.id) == nil
  end
end
