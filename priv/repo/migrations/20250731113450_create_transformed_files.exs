defmodule PocTransformer.Repo.Migrations.CreateTransformedFiles do
  use Ecto.Migration

  def change do
    create table(:transformed_files) do
      add :source_url, :text, null: false
      add :json_data, :jsonb, null: false
      add :filename, :string
      add :file_size, :integer

      timestamps()
    end

    create index(:transformed_files, [:source_url])
  end
end
