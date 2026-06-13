defmodule EcohabitsWeb.PageController do
  use EcohabitsWeb, :controller

  def home(conn, _params) do
    render(conn, :home, current_scope: conn.assigns.current_scope)
  end
end
