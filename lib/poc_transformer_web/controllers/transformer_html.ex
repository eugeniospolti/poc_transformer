defmodule PocTransformerWeb.TransformerHTML do
  use PocTransformerWeb, :html

  embed_templates "transformer_html/*"

  def get_json_depth(data, depth \\ 0) do
    case data do
      %{} when map_size(data) > 0 ->
        max_depth =
          data
          |> Map.values()
          |> Enum.map(fn value -> get_json_depth(value, depth + 1) end)
          |> Enum.max(fn -> depth end)

        max_depth

      list when is_list(list) and length(list) > 0 ->
        max_depth =
          list
          |> Enum.map(fn item -> get_json_depth(item, depth + 1) end)
          |> Enum.max(fn -> depth end)

        max_depth

      _ ->
        depth
    end
  end

  def format_number(number) when is_integer(number) do
    number
    |> Integer.to_string()
    |> String.graphemes()
    |> Enum.chunk_every(3, 3, :discard)
    |> Enum.reverse()
    |> Enum.join(",")
    |> String.reverse()
  end

  def format_number(number), do: to_string(number)
end
