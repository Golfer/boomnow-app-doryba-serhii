require 'json'

class BoomnowAuthService
  TOKEN_CACHE_KEY = "boomnow_auth_token"
  TOKEN_EXPIRATION_BUFFER = 5.minutes # Refresh token 5 minutes before it expires

  def initialize
    @api_id = ENV.fetch("BOOMNOW_API_ID")
    @api_secret = ENV.fetch("BOOMNOW_API_SECRET")
    @api_url = ENV.fetch("BOOMNOW_API_URL")
  end

  # Get a valid bearer token, fetching a new one if needed
  def get_bearer_token
    # Try to get token from Redis cache
    cached_token = get_cached_token
    return cached_token[:token] if cached_token && cached_token[:token]

    # If no valid token in cache, fetch a new one
    fetch_and_store_token
  end

  # Force refresh the token
  def refresh_token
    fetch_and_store_token
  end

  private

  def get_cached_token
    token_data = Rails.cache.read(TOKEN_CACHE_KEY)
    return nil unless token_data

    # Parse token data (should be a hash with :token and :expires_at)
    if token_data.is_a?(Hash)
      token_data
    elsif token_data.is_a?(String)
      # Legacy format - just the token string
      { token: token_data, expires_at: nil }
    else
      nil
    end
  end

  def fetch_and_store_token
    response = authenticate_with_api

    if response && response[:token]
      expires_in = response[:expires_in] || 3600 # Default to 1 hour if not provided

      # Store token in Redis with expiration
      token_data = {
        token: response[:token],
        expires_at: Time.current + expires_in.seconds,
        expires_in: expires_in
      }

      # Store in Redis with expiration (subtract buffer to ensure we refresh before expiry)
      Rails.cache.write(
        TOKEN_CACHE_KEY,
        token_data,
        expires_in: expires_in.seconds - TOKEN_EXPIRATION_BUFFER
      )

      response[:token]
    else
      nil
    end
  rescue StandardError => e
    nil
  end

  def authenticate_with_api
    # Based on Boomnow API documentation: https://boomnow.stoplight.io/docs/boom-booking-api/n8rmkni89kxf1-create-authentication-token
    # This endpoint requires API ID and API Secret and returns a bearer token

    auth_url = "#{@api_url}/open_api/v1/auth/token" # Adjust endpoint based on actual API docs

    conn = Faraday.new(url: auth_url) do |f|
      f.request :retry, {
        retry_statuses: [429, 500, 502, 503, 504],
        max: 3,
        interval: 0.5
      }
      f.adapter Faraday.default_adapter
    end

    response = conn.post do |req|
      req.headers["Accept"] = "application/json"
      req.headers["Content-Type"] = "application/json"
      # Send API ID and Secret in request body
      req.body = {
        api_id: @api_id,
        api_secret: @api_secret
      }.to_json
    end

    if response.success?
      # Check if response is HTML instead of JSON
      if response.body.strip.start_with?('<', '<!')
        return { error: "API returned HTML instead of JSON. Check endpoint URL: #{auth_url}. Response preview: #{response.body[0..200]}" }
      end

      begin
        parsed_response = JSON.parse(response.body)
      rescue JSON::ParserError => e
        return { error: "Invalid JSON response: #{e.message}. Response preview: #{response.body[0..200]}" }
      end

      # Try different possible token field names
      token = parsed_response["access_token"] ||
              parsed_response["token"] ||
              parsed_response["accessToken"] ||
              parsed_response["bearer_token"]

      expires_in = parsed_response["expires_in"] ||
                   parsed_response["expiresIn"] ||
                   parsed_response["expires_in_seconds"]

      if token
        { token: token, expires_in: expires_in }
      else
        { error: "Token not found in API response. Available keys: #{parsed_response.keys.join(', ')}" }
      end
    else
      # Check if error response is HTML
      error_body = response.body
      if error_body.strip.start_with?('<', '<!')
        return { error: "API endpoint returned HTML (status #{response.status}). Check if endpoint URL is correct: #{auth_url}" }
      end

      { error: "Authentication failed with status #{response.status}: #{error_body[0..500]}" }
    end
  end
end

