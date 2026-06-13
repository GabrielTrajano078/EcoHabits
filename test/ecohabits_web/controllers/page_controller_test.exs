defmodule EcohabitsWeb.PageControllerTest do
  use EcohabitsWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "EcoHabits"
  end
end
