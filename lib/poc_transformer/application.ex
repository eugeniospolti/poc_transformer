defmodule PocTransformer.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      PocTransformerWeb.Telemetry,
      PocTransformer.Repo,
      {DNSCluster, query: Application.get_env(:poc_transformer, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: PocTransformer.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: PocTransformer.Finch},
      # Start a worker by calling: PocTransformer.Worker.start_link(arg)
      # {PocTransformer.Worker, arg},
      # Start to serve requests, typically the last entry
      PocTransformerWeb.Endpoint,
      # Start Oban for background jobs
      {Oban, Application.fetch_env!(:poc_transformer, Oban)}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PocTransformer.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PocTransformerWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
