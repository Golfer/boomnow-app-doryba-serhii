require 'json'

class BoomnowApiService
  CACHE_EXPIRATION = 1.hour

  def initialize
    @api_key = ENV.fetch("BOOMNOW_API_KEY")
    @api_url = ENV.fetch("BOOMNOW_API_URL", "https://api.boomnow.com")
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
    Rails.logger.error "Boomnow API Error: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    { error: e.message }
  end

  private

  def make_api_request(endpoint, params = {})
    url = "#{@api_url}/#{endpoint}"

    conn = Faraday.new(url: url) do |f|
      f.request :retry, {
        retry_statuses: [429, 500, 502, 503, 504],
        max: 3,
        interval: 0.5
      }
      f.adapter Faraday.default_adapter
    end

    response = conn.get do |req|
      req.headers["Authorization"] = "Bearer #{@api_key}"
      req.headers["Content-Type"] = "application/json"
      req.params.merge!(params) if params.any?
    end

    if response.success?
      JSON.parse(response.body)
    else
      { error: "API request failed with status #{response.status}: #{response.body}" }
    end
  end

  def build_cache_key(endpoint, params)
    "boomnow_api:#{endpoint}:#{Digest::MD5.hexdigest(params.to_json)}"
  end
end

