module Api
  class BoomnowController < ApplicationController
    skip_before_action :verify_authenticity_token

    def fetch
      endpoint = params[:endpoint] || "default"
      query_params = params.except(:endpoint, :controller, :action).permit!.to_h

      service = BoomnowApiService.new
      result = service.fetch_data(endpoint, query_params)

      render json: result, status: result[:error] ? :unprocessable_entity : :ok
    end
  end
end

