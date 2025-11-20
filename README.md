# Boomnow API Client

A Rails application with Vue.js frontend for making requests to the Boomnow API with Redis caching.

## Features

- 🚀 Rails 8.0 API backend
- ⚡ Vue.js 3 frontend with Vite
- 🎨 Tailwind CSS for styling
- 💾 Redis caching (1 hour expiration)
- 🔐 Environment-based API key configuration

## Prerequisites

- Ruby (check `.ruby-version` for the required version)
- Node.js and npm
- Redis server

## Quick Setup (Recommended)

Run the automated setup script which handles everything:

```bash
bin/setup
```

This will:
- Install Ruby and JavaScript dependencies
- Create `.env` file with all required environment variables (if it doesn't exist)
- Check Redis connection
- Set up the database
- Start the development server

**Important:** After running `bin/setup`, make sure to:
1. Edit `.env` and add your `BOOMNOW_API_ID` and `BOOMNOW_API_SECRET` (the file is created automatically)
2. Ensure Redis is running (the script will check and warn you if it's not)

## Manual Setup

If you prefer to set up manually:

1. **Install dependencies:**
   ```bash
   bundle install
   npm install
   ```

2. **Set up environment variables (one-line command):**
   ```bash
   bin/setup-env
   ```

   Or manually:
   ```bash
   cp .env.example .env
   ```

   Then edit `.env` and add your Boomnow API credentials:
   ```
   BOOMNOW_API_ID=your_actual_api_id_here
   BOOMNOW_API_SECRET=your_actual_api_secret_here
   BOOMNOW_API_URL=https://api.boomnow.com
   REDIS_URL=redis://localhost:6379/0
   ```

3. **Start Redis:**
   ```bash
   redis-server
   ```
   Or if using Homebrew on macOS:
   ```bash
   brew services start redis
   ```

4. **Set up the database:**
   ```bash
   rails db:create db:migrate
   ```

## Running the Application

### Development Mode

**Simplest way - run both Rails and Vite together:**

```bash
bin/dev
```

This uses `Procfile.dev` to start:
- Rails server on `http://localhost:3000`
- Vite dev server for hot-reloading

**Alternative - use Foreman directly:**
```bash
foreman start -f Procfile.dev
```

**Or run processes separately:**
```bash
# Terminal 1
bin/rails server

# Terminal 2
bin/vite dev
```

### Production Mode

Use the `Procfile` for production deployments:

```bash
foreman start -f Procfile
```

Or deploy to platforms like Heroku, which automatically use the Procfile.

### Visit the Application

Open [http://localhost:3000](http://localhost:3000) in your browser.

## Quick Reference

| Command | Description |
|---------|-------------|
| `bin/setup` | Complete setup from scratch (installs deps, creates .env with all API keys, checks Redis, starts server) |
| `bin/setup-env` | Standalone command to set up/overwrite .env file (useful if you need to recreate it) |
| `bin/dev` | Start development server (Rails + Vite) |
| `foreman start -f Procfile.dev` | Alternative way to start development |
| `foreman start -f Procfile` | Start production server |
| `bin/rails server` | Start only Rails server |
| `bin/vite dev` | Start only Vite dev server |

### Quick .env Setup

The `.env` file is automatically created when you run `bin/setup`. If you need to recreate it separately:

**Standalone .env setup (with overwrite confirmation):**
```bash
bin/setup-env
```

This will:
- Create `.env` file from `.env.example` template (or create default template)
- Ask for confirmation before overwriting existing `.env`
- Show detailed instructions for editing the file

**Or manually:**
```bash
cp .env.example .env && nano .env  # or use your preferred editor
```

## Usage

1. Enter an API endpoint (e.g., `users`, `products`, `orders`)
2. Optionally add query parameters as JSON
3. Click "Fetch Data" to make the API request
4. Responses are cached in Redis for 1 hour

## API Endpoint

The backend exposes an API endpoint at:
```
GET /api/boomnow/fetch?endpoint=YOUR_ENDPOINT&param1=value1&param2=value2
```

## Architecture

- **Authentication Service**: `app/services/boomnow_auth_service.rb` - Handles bearer token retrieval and Redis caching
- **API Service**: `app/services/boomnow_api_service.rb` - Handles API requests with automatic token management
- **Controller**: `app/controllers/api/boomnow_controller.rb` - Rails API endpoint
- **Frontend**: `app/frontend/components/App.vue` - Vue.js component for the UI
- **Caching**: Redis with expiration for both auth tokens and API responses

## Authentication Flow

The app uses a two-step authentication process:

1. **Token Retrieval**: `BoomnowAuthService` fetches a bearer token from the Boomnow API authentication endpoint
2. **Token Storage**: The token is stored in Redis with automatic expiration
3. **Token Usage**: `BoomnowApiService` automatically retrieves and uses the cached token for API requests
4. **Token Refresh**: Tokens are automatically refreshed when they expire or become invalid

### Authentication Endpoint Configuration

The authentication service is configured to work with the Boomnow API. You may need to adjust the following in `app/services/boomnow_auth_service.rb` based on the actual API documentation:

- **Authentication URL**: Currently set to `/auth/token` (line 80)
- **Request Body Format**: Currently sends `{ api_key: @api_key }` (line 94-96)
- **Response Field Names**: Looks for `access_token`, `token`, or `bearer_token` (line 103)

Refer to the [Boomnow API Documentation](https://boomnow.stoplight.io/docs/boom-booking-api/n8rmkni89kxf1-create-authentication-token) for the exact endpoint and format.

### Manual Token Refresh

You can manually refresh the authentication token via API:

```bash
POST /api/boomnow/refresh_token
```

## Configuration

- **Redis cache expiration**: 1 hour for API responses (configurable in `BoomnowApiService::CACHE_EXPIRATION`)
- **Token expiration buffer**: 5 minutes before actual expiry (configurable in `BoomnowAuthService::TOKEN_EXPIRATION_BUFFER`)
- **API base URL**: Set via `BOOMNOW_API_URL` environment variable
- **API credentials**: Set via `BOOMNOW_API_ID` and `BOOMNOW_API_SECRET` environment variables (used for authentication)
