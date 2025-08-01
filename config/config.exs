# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

# Configure your database
config :poc_transformer,
  ecto_repos: [PocTransformer.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure Oban for high performance
config :poc_transformer, Oban,
  repo: PocTransformer.Repo,
  plugins: [
    {Oban.Plugins.Pruner, max_age: 60 * 60 * 24 * 7}
  ],
  queues: [
    xml_transformation: 50  # Increased from 10 to 50 for higher concurrency
  ]

# Configure esbuild
config :esbuild,
  version: "0.17.11",
  poc_transformer: [
    args: ~w(js/app.js --bundle --target=es2016 --outdir=../priv/static/assets),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

# Configure tailwind
config :tailwind,
  version: "3.4.3",
  poc_transformer: [
    args: ~w(
      --config=tailwind.config.js
      --input=css/app.css
      --output=../priv/static/assets/app.css
    ),
    cd: Path.expand("../assets", __DIR__)
  ]

# Enable dev routes for dashboard and mailbox
config :poc_transformer, dev_routes: true

# Configures the endpoint
config :poc_transformer, PocTransformerWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: PocTransformerWeb.ErrorHTML, json: PocTransformerWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: PocTransformer.PubSub,
  live_view: [signing_salt: "MmJ7I0zVQAPreC6glLH47SeY2D9SHftL"]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
