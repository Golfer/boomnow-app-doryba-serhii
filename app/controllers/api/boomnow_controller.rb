module Api
  class BoomnowController < ApplicationController
    skip_before_action :verify_authenticity_token

    def fetch
      endpoint = params[:endpoint]
      query_params = params.except(:endpoint, :controller, :action).permit!.to_h

      service = BoomnowApiService.new
      result = service.fetch_data(endpoint, query_params)

      render json: result, status: result[:error] ? :unprocessable_entity : :ok
    end

    def refresh_token
      auth_service = BoomnowAuthService.new
      token = auth_service.refresh_token

      if token
        render json: {
          success: true,
          message: "Token refreshed successfully",
          token_preview: "#{token[0..10]}..."
        }
      else
        render json: {
          success: false,
          error: "Failed to refresh token"
        }, status: :unprocessable_entity
      end
    end
  end
end

