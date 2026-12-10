class WebhookRequestsController < ApplicationController
  def show
    @endpoint = Endpoint.find_by!(token: params[:token])
    @webhook_request = @endpoint.webhook_requests.find(params[:id])
  end
end
