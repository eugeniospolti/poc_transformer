defmodule PocTransformerWeb.TransformerController do
  use PocTransformerWeb, :controller
  alias PocTransformer.XmlTransformer
  alias PocTransformer.Jobs.XmlTransformationJob
  require Logger

  def index(conn, _params) do
    transformed_files = XmlTransformer.list_transformed_files()
    render(conn, :index, transformed_files: transformed_files)
  end

  def create(conn, %{"url" => url, "async" => "true"}) do
    Logger.info("Starting async XML transformation for URL: #{url}")

    case Code.ensure_loaded(Oban) do
      {:module, Oban} ->
        case %{url: url}
             |> XmlTransformationJob.new()
             |> Oban.insert() do
          {:ok, _job} ->
            conn
            |> put_flash(
              :info,
              "XML transformation started in background. You'll be notified when it's complete."
            )
            |> redirect(to: ~p"/transformer")

          {:error, reason} ->
            conn
            |> put_flash(:error, "Failed to start background transformation: #{inspect(reason)}")
            |> redirect(to: ~p"/transformer")
        end

      _ ->
        conn
        |> put_flash(:error, "Background processing is not available")
        |> redirect(to: ~p"/transformer")
    end
  end

  def create(conn, %{"url" => url}) do
    Logger.info("Starting synchronous XML transformation for URL: #{url}")

    start_time = System.monotonic_time()

    case XmlTransformer.transform_xml_from_url(url) do
      {:ok, transformed_file} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :success], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :success, :count], %{count: 1})
        :telemetry.execute([:poc_transformer, :files_processed, :count], %{count: 1})

        Logger.info("Successfully transformed XML: #{transformed_file.filename}")

        conn
        |> put_flash(
          :info,
          "XML file '#{transformed_file.filename}' successfully transformed and saved!"
        )
        |> redirect(to: ~p"/transformer")

      {:error, reason} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure, :count], %{count: 1})

        Logger.error("Failed to transform XML: #{reason}")

        conn
        |> put_flash(:error, "Failed to transform XML: #{reason}")
        |> redirect(to: ~p"/transformer")
    end
  end

  def show(conn, %{"id" => id}) do
    case XmlTransformer.get_transformed_file(id) do
      nil ->
        conn
        |> put_flash(:error, "Transformed file not found")
        |> redirect(to: ~p"/transformer")

      transformed_file ->
        render(conn, :show, transformed_file: transformed_file)
    end
  end

  def jobs(conn, _params) do
    # Get recent Oban jobs for monitoring
    jobs =
      case Code.ensure_loaded(Oban) do
        {:module, Oban} ->
          Oban.drain_queue(queue: :xml_transformation, with_safety: false)

        _ ->
          []
      end

    render(conn, :jobs, jobs: jobs)
  end

  # API endpoints for load testing
  def api_transform(conn, %{"url" => url, "async" => "true"}) do
    # Minimal logging for performance
    # Logger.info("API: Starting async XML transformation for URL: #{url}")

    case Code.ensure_loaded(Oban) do
      {:module, Oban} ->
        case %{url: url}
             |> XmlTransformationJob.new()
             |> Oban.insert() do
          {:ok, _job} ->
            conn
            |> put_status(:ok)
            |> json(%{
              success: true,
              message: "XML transformation started in background",
              data: %{
                job_status: "queued",
                message: "Job has been queued for background processing"
              }
            })

          {:error, reason} ->
            conn
            |> put_status(:unprocessable_entity)
            |> json(%{
              success: false,
              error: "Failed to queue background job: #{inspect(reason)}"
            })
        end

      _ ->
        conn
        |> put_status(:service_unavailable)
        |> json(%{
          success: false,
          error: "Background processing is not available"
        })
    end
  end

  def api_transform(conn, %{"url" => url}) do
    # Minimal logging for performance
    # Logger.info("API: Starting synchronous XML transformation for URL: #{url}")

    start_time = System.monotonic_time()

    case XmlTransformer.transform_xml_from_url(url) do
      {:ok, transformed_file} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :success], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :success, :count], %{count: 1})
        :telemetry.execute([:poc_transformer, :files_processed, :count], %{count: 1})

        conn
        |> put_status(:ok)
        |> json(%{
          success: true,
          message: "XML transformed successfully",
          data: %{
            id: transformed_file.id,
            filename: transformed_file.filename,
            file_size: transformed_file.file_size,
            source_url: transformed_file.source_url,
            transformed_at: transformed_file.inserted_at
          }
        })

      {:error, reason} ->
        duration = System.monotonic_time() - start_time
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure], %{duration: duration})
        :telemetry.execute([:poc_transformer, :xml_transformation, :failure, :count], %{count: 1})

        conn
        |> put_status(:unprocessable_entity)
        |> json(%{
          success: false,
          error: reason
        })
    end
  end

  def api_transform(conn, _params) do
    conn
    |> put_status(:bad_request)
    |> json(%{
      success: false,
      error: "URL parameter is required"
    })
  end

  def api_status(conn, _params) do
    conn
    |> json(%{
      status: "ok",
      timestamp: DateTime.utc_now(),
      service: "XML to JSON Transformer API"
    })
  end
end
