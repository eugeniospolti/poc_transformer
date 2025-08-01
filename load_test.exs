#!/usr/bin/env elixir

# Load test script for XML to JSON Transformer API
# Usage: elixir load_test.exs

# Ensure HTTPoison is available
Application.ensure_all_started(:httpoison)

defmodule LoadTest do
  @base_url "http://localhost:4000"
  @target_url "https://www.filesampleshub.com/download/code/xml/sample1.xml"
  @total_requests 10_000
  @concurrent_requests 100

  def run do
    IO.puts("🚀 Starting load test with #{@total_requests} requests")
    IO.puts("📊 Target URL: #{@target_url}")
    IO.puts("⚡ Concurrent requests: #{@concurrent_requests}")
    IO.puts("⏰ Start time: #{DateTime.utc_now()}")
    IO.puts("")

    # Test API status first
    case test_api_status() do
      {:ok, _} ->
        IO.puts("✅ API is responding")
        run_load_test()

      {:error, reason} ->
        IO.puts("❌ API is not responding: #{reason}")
        System.halt(1)
    end
  end

  def test_api_status do
    case HTTPoison.get("#{@base_url}/api/status") do
      {:ok, %HTTPoison.Response{status_code: 200}} ->
        {:ok, "API is up"}

      {:ok, %HTTPoison.Response{status_code: status}} ->
        {:error, "HTTP #{status}"}

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, reason}
    end
  end

  def run_load_test do
    start_time = System.monotonic_time(:millisecond)

    # Create tasks for concurrent requests
    tasks =
      for i <- 1..@total_requests do
        Task.async(fn ->
          send_request(i)
        end)
      end

    # Wait for all tasks to complete
    results = Task.await_many(tasks, :infinity)

    end_time = System.monotonic_time(:millisecond)
    duration = end_time - start_time

    # Analyze results
    analyze_results(results, duration)
  end

  def send_request(request_id) do
    payload = Jason.encode!(%{url: @target_url})

    case HTTPoison.post(
           "#{@base_url}/api/transform",
           payload,
           [{"Content-Type", "application/json"}],
           timeout: 30_000,
           recv_timeout: 30_000
         ) do
      {:ok, %HTTPoison.Response{status_code: 200, body: body}} ->
        case Jason.decode(body) do
          {:ok, %{"success" => true, "data" => data}} ->
            {:ok, %{request_id: request_id, status: 200, id: data["id"]}}

          {:ok, %{"success" => false, "error" => error}} ->
            {:error, %{request_id: request_id, status: 200, error: error}}

          _ ->
            {:error, %{request_id: request_id, status: 200, error: "Invalid response format"}}
        end

      {:ok, %HTTPoison.Response{status_code: status, body: body}} ->
        {:error, %{request_id: request_id, status: status, error: body}}

      {:error, %HTTPoison.Error{reason: reason}} ->
        {:error, %{request_id: request_id, status: 0, error: reason}}
    end
  end

  def analyze_results(results, duration) do
    successful =
      Enum.count(results, fn
        {:ok, _} -> true
        {:error, _} -> false
      end)

    failed = length(results) - successful

    # Calculate statistics
    successful_requests =
      Enum.filter(results, fn
        {:ok, _} -> true
        {:error, _} -> false
      end)

    failed_requests =
      Enum.filter(results, fn
        {:ok, _} -> false
        {:error, _} -> true
      end)

    # Get unique IDs (successful transformations)
    unique_ids =
      successful_requests
      |> Enum.map(fn {:ok, %{id: id}} -> id end)
      |> Enum.uniq()

    IO.puts("")
    IO.puts("📊 Load Test Results")
    IO.puts("==================")
    IO.puts("Total requests: #{length(results)}")
    IO.puts("Successful: #{successful}")
    IO.puts("Failed: #{failed}")
    IO.puts("Success rate: #{Float.round(successful / length(results) * 100, 2)}%")
    IO.puts("Duration: #{duration}ms")
    IO.puts("Requests per second: #{Float.round(length(results) / (duration / 1000), 2)}")
    IO.puts("Unique transformations: #{length(unique_ids)}")
    IO.puts("⏰ End time: #{DateTime.utc_now()}")

    if failed > 0 do
      IO.puts("")
      IO.puts("❌ Sample failures:")

      Enum.take(failed_requests, 5)
      |> Enum.each(fn {:error, error} ->
        IO.puts("  Request #{error.request_id}: #{error.error}")
      end)
    end

    if successful > 0 do
      IO.puts("")
      IO.puts("✅ Sample successes:")

      Enum.take(successful_requests, 5)
      |> Enum.each(fn {:ok, result} ->
        IO.puts("  Request #{result.request_id}: ID #{result.id}")
      end)
    end
  end
end

# Run the load test
LoadTest.run()
