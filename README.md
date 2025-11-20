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
- Create `.env` file from `.env.example` (if it doesn't exist)
- Check Redis connection
- Set up the database
- Start the development server

**Important:** After running `bin/setup`, make sure to:
1. Edit `.env` and add your `BOOMNOW_API_KEY`
2. Ensure Redis is running (the script will check and warn you if it's not)

## Manual Setup

If you prefer to set up manually:

1. **Install dependencies:**
   ```bash
   bundle install
   npm install
   ```

2. **Set up environment variables:**
   ```bash
   cp .env.example .env
   ```

   Then edit `.env` and add your Boomnow API key:
   ```
   BOOMNOW_API_KEY=your_actual_api_key_here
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
| `bin/setup` | Complete setup from scratch (installs deps, creates .env, checks Redis, starts server) |
| `bin/dev` | Start development server (Rails + Vite) |
| `foreman start -f Procfile.dev` | Alternative way to start development |
| `foreman start -f Procfile` | Start production server |
| `bin/rails server` | Start only Rails server |
| `bin/vite dev` | Start only Vite dev server |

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

- **Service Layer**: `app/services/boomnow_api_service.rb` - Handles API requests and Redis caching
- **Controller**: `app/controllers/api/boomnow_controller.rb` - Rails API endpoint
- **Frontend**: `app/frontend/components/App.vue` - Vue.js component for the UI
- **Caching**: Redis with 1-hour expiration for API responses

## Configuration

- Redis cache expiration: 1 hour (configurable in `BoomnowApiService::CACHE_EXPIRATION`)
- API base URL: Set via `BOOMNOW_API_URL` environment variable
- API authentication: Bearer token via `BOOMNOW_API_KEY` environment variable
