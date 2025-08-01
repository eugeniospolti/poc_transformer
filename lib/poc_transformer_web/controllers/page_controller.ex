defmodule PocTransformerWeb.PageController do
  use PocTransformerWeb, :controller

  def home(conn, _params) do
    # The home page is often custom made,
    # so skip the default app layout.
    render(conn, :home, layout: false)
  end

  def sidebar(conn, _params) do
    render(conn, :sidebar)
  end
end
