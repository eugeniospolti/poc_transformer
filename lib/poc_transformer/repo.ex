defmodule PocTransformer.Repo do
  use Ecto.Repo,
    otp_app: :poc_transformer,
    adapter: Ecto.Adapters.Postgres
end
