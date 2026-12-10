class EndpointsController < ApplicationController
  def create
    endpoint = Endpoint.create!
    redirect_to endpoint_path(endpoint.token)
  end

  def show
    @endpoint = Endpoint.find_by!(token: params[:token])
    @webhook_requests = @endpoint.webhook_requests.recent_first.limit(100)
  end
end
