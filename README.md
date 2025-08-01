# PocTransformer - XML to JSON Transformer

A proof of concept Phoenix application that downloads XML files from URLs, transforms them to JSON, and stores the results in a PostgreSQL database.

## Features

- **XML Download**: Download XML files from any accessible URL
- **XML to JSON Transformation**: Convert XML structure to JSON format
- **Database Storage**: Store transformed JSON data in PostgreSQL using JSONB fields
- **Web Interface**: Beautiful, responsive web interface for managing transformations
- **File Management**: View, search, and manage all transformed files
- **JSON Preview**: Syntax-highlighted JSON viewing with copy functionality
- **LiveDashboard**: Real-time monitoring and metrics dashboard

## Prerequisites

- Elixir 1.14+
- PostgreSQL
- Node.js (for asset compilation)

## Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd poc_transformer
```

2. Install dependencies:
```bash
mix deps.get
```

3. Set up the database:
```bash
mix ecto.setup
```

4. Start the Phoenix server:
```bash
mix phx.server
```

5. Visit [`localhost:4000/transformer`](http://localhost:4000/transformer) in your browser.

## Usage

### Web Interface

1. Navigate to the transformer page at `/transformer`
2. Enter a URL pointing to an XML file
3. Click "Transform XML to JSON"
4. View the transformed JSON and file details

### LiveDashboard Monitoring

The application includes Phoenix LiveDashboard for real-time monitoring:

- **Access**: Visit [`localhost:4000/dev/dashboard`](http://localhost:4000/dev/dashboard) in development
- **Metrics**: View system performance, database queries, and application-specific metrics
- **Custom Metrics**: Monitor XML transformation success/failure rates, file processing times, and Oban job statistics

#### Available Metrics

- **Phoenix Metrics**: Request times, router dispatch, socket connections
- **Database Metrics**: Query performance, connection pool usage
- **Oban Job Metrics**: Job success/failure rates, processing times
- **Custom Transformer Metrics**:
  - XML transformation duration and success rates
  - HTTP request performance for file downloads
  - File processing statistics
  - Total files processed count

#### Production Deployment

For production deployment, you can enable LiveDashboard with basic authentication:

1. Configure admin credentials in `config/prod.exs`:
```elixir
config :poc_transformer, :live_dashboard,
  admins: [
    "admin" => "your-secure-password"
  ]
```

2. Enable dev routes in production (optional):
```elixir
config :poc_transformer, dev_routes: true
```

### Example XML URLs

You can test with these sample XML files:

- **Books Library**: `http://localhost:8000/test.xml` (if running the test server)
- **RSS Feeds**: Any RSS feed URL
- **API Responses**: XML responses from APIs
- **Public XML Files**: Any publicly accessible XML file

### Database Schema

The application uses a `transformed_files` table with the following structure:

```sql
CREATE TABLE transformed_files (
  id SERIAL PRIMARY KEY,
  source_url TEXT NOT NULL,
  json_data JSONB NOT NULL,
  filename VARCHAR,
  file_size INTEGER,
  inserted_at TIMESTAMP,
  updated_at TIMESTAMP
);
```

## API Endpoints

- `GET /transformer` - Display the transformation form and list of files
- `POST /transformer` - Transform XML from URL and save to database
- `GET /transformer/:id` - View details and JSON for a specific transformed file

## Technical Details

### Dependencies

- **Phoenix**: Web framework
- **Ecto**: Database ORM
- **PostgreSQL**: Database with JSONB support
- **SweetXml**: XML parsing and transformation
- **Finch**: HTTP client for downloading files
- **Jason**: JSON encoding/decoding
- **Phoenix LiveDashboard**: Real-time monitoring
- **Oban**: Background job processing

### XML Transformation

The application uses SweetXml to parse XML and converts it to a structured JSON format that preserves:

- Element names and hierarchy
- XML attributes (stored as `@attributes`)
- Text content (stored as `@text`)
- Nested elements and arrays

### Error Handling

The application includes comprehensive error handling for:

- Invalid URLs
- Network connectivity issues
- Malformed XML
- Database errors
- File download failures

## Development

### Running Tests

```bash
mix test
```

### Database Reset

```bash
mix ecto.reset
```

### Asset Compilation

```bash
mix assets.build
```

## License

This is a proof of concept project. Use at your own risk.
