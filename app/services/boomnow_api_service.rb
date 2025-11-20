require 'json'

class BoomnowApiService
  CACHE_EXPIRATION = 1.hour

  def initialize
    @api_url = ENV.fetch("BOOMNOW_API_URL", "https://api.boomnow.com")
    @auth_service = BoomnowAuthService.new
  end

  def fetch_data(endpoint, params = {})
    cache_key = build_cache_key(endpoint, params)

    # Try to get from cache first
    cached_response = Rails.cache.read(cache_key)
    return cached_response if cached_response

    # Fetch from API
    response = make_api_request(endpoint, params)

    # Cache the response (only if successful and no error)
    if response && !response[:error]
      Rails.cache.write(cache_key, response, expires_in: CACHE_EXPIRATION)
    end

    response
  rescue StandardError => e
    { error: e.message }
  end

  private

  def make_api_request(endpoint, params = {})
    # Use the same API path structure as authentication
    # If endpoint already includes the full path, use it as-is, otherwise prepend /open_api/v1/
    if endpoint.start_with?('/')
      url = "#{@api_url}#{endpoint}"
    else
      url = "#{@api_url}/open_api/v1/#{endpoint}"
    end

    # Get bearer token from auth service (will fetch from Redis or API)
    bearer_token = @auth_service.get_bearer_token

    unless bearer_token
      return { error: "Failed to obtain authentication token" }
    end

    conn = Faraday.new(url: url) do |f|
      f.request :retry, {
        retry_statuses: [429, 500, 502, 503, 504],
        max: 3,
        interval: 0.5
      }
      f.adapter Faraday.default_adapter
    end

    # Try POST first (many booking APIs use POST for search), fallback to GET
    response = conn.post do |req|
      req.headers["Accept"] = "application/json"
      req.headers["Authorization"] = "Bearer #{bearer_token}"
      req.headers["Content-Type"] = "application/json"
      req.body = params.to_json if params.any?
    end

    # If POST returns 405 (Method Not Allowed), try GET
    if response.status == 405
      response = conn.get do |req|
        req.headers["Accept"] = "application/json"
        req.headers["Authorization"] = "Bearer #{bearer_token}"
        req.headers["Content-Type"] = "application/json"
        req.params.merge!(params) if params.any?
      end
    end

    # If token expired, try refreshing and retry once
    if response.status == 401
      bearer_token = @auth_service.refresh_token

      if bearer_token
        response = conn.post do |req|
          req.headers["Accept"] = "application/json"
          req.headers["Authorization"] = "Bearer #{bearer_token}"
          req.headers["Content-Type"] = "application/json"
          req.body = params.to_json if params.any?
        end

        # If POST fails, try GET
        if response.status == 405
          response = conn.get do |req|
            req.headers["Accept"] = "application/json"
            req.headers["Authorization"] = "Bearer #{bearer_token}"
            req.headers["Content-Type"] = "application/json"
            req.params.merge!(params) if params.any?
          end
        end
      end
    end

    if response.success?
      # Check if response is HTML instead of JSON
      if response.body.strip.start_with?('<', '<!')
        return { error: "API returned HTML instead of JSON. Check endpoint URL: #{url}. Response preview: #{response.body[0..200]}" }
      end

      begin
        JSON.parse(response.body)
      rescue JSON::ParserError => e
        return { error: "Invalid JSON response: #{e.message}. Response preview: #{response.body[0..200]}" }
      end
    else
      # Check if error response is HTML
      error_body = response.body
      if error_body.strip.start_with?('<', '<!')
        return { error: "API endpoint returned HTML (status #{response.status}). Check if endpoint URL is correct: #{url}" }
      end

      # Try to parse error response as JSON to get detailed error message
      begin
        error_json = JSON.parse(error_body)
        error_message = error_json["error"] || error_json["message"] || error_json["errors"] || error_body[0..500]
        { error: error_message, status: response.status, details: error_json }
      rescue JSON::ParserError
        { error: "API request failed with status #{response.status}: #{error_body[0..500]}", status: response.status }
      end
    end
  end

  def build_cache_key(endpoint, params)
    "boomnow_api:#{endpoint}:#{Digest::MD5.hexdigest(params.to_json)}"
  end
end

