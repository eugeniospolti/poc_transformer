defmodule PocTransformerWeb.Layouts do
  @moduledoc """
  This module holds different layouts used by your application.

  See the `layouts` directory for all templates available.
  The "root" layout is a skeleton rendered as part of the
  application router. The "app" layout is set as the default
  layout on both `use PocTransformerWeb, :controller` and
  `use PocTransformerWeb, :live_view`.
  """
  use PocTransformerWeb, :html

  embed_templates "layouts/*"
end
