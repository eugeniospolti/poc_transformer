defmodule PocTransformer.Jobs.XmlTransformationJob do
  use Oban.Worker, queue: :xml_transformation
  alias PocTransformer.XmlTransformer
  require Logger

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"url" => url}}) do
    Logger.info("Starting background XML transformation for URL: #{url}")

    start_time = System.monotonic_time()

    case XmlTransformer.transform_xml_from_url(url) do
      {:ok, transformed_file} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :success], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :success, :count], %{count: 1})

        Logger.info(
          "Background XML transformation completed successfully: #{transformed_file.filename}"
        )

        {:ok, transformed_file}

      {:error, reason} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure, :count], %{count: 1})

        Logger.error("Background XML transformation failed: #{reason}")
        {:error, reason}
    end
  end

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"url" => url, "user_id" => user_id}}) do
    Logger.info("Starting background XML transformation for URL: #{url} (user: #{user_id})")

    start_time = System.monotonic_time()

    case XmlTransformer.transform_xml_from_url(url) do
      {:ok, transformed_file} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :success], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :success, :count], %{count: 1})

        Logger.info(
          "Background XML transformation completed successfully: #{transformed_file.filename}"
        )

        # Here you could notify the user via email, websocket, etc.
        {:ok, transformed_file}

      {:error, reason} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure, :count], %{count: 1})

        Logger.error("Background XML transformation failed: #{reason}")
        # Here you could notify the user about the failure
        {:error, reason}
    end
  end
end
