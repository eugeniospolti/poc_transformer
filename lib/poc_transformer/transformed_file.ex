defmodule PocTransformer.TransformedFile do
  use Ecto.Schema
  import Ecto.Changeset

  schema "transformed_files" do
    field :source_url, :string
    field :json_data, :map
    field :filename, :string
    field :file_size, :integer

    timestamps()
  end

  @doc false
  def changeset(transformed_file, attrs) do
    transformed_file
    |> cast(attrs, [:source_url, :json_data, :filename, :file_size])
    |> validate_required([:source_url, :json_data])
    |> validate_format(:source_url, ~r/^https?:\/\//, message: "must be a valid URL")
  end
end
