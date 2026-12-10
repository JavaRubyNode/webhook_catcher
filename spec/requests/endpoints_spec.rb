require "rails_helper"

RSpec.describe "Endpoints", type: :request do
  it "creates an endpoint and redirects to the inspector" do
    expect {
      post endpoints_path
    }.to change(Endpoint, :count).by(1)

    endpoint = Endpoint.order(:id).last
    expect(response).to redirect_to(endpoint_path(endpoint.token))
  end

  it "renders the inspector" do
    endpoint = create(:endpoint)
    create(:webhook_request, endpoint: endpoint)

    get endpoint_path(endpoint.token)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Endpoint inspector")
    expect(response.body).to include(endpoint.token)
  end

  it "loads request details in a turbo frame" do
    endpoint = create(:endpoint)
    request_row = create(:webhook_request, endpoint: endpoint, body: { "ping" => true })

    get endpoint_webhook_request_path(endpoint.token, request_row)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("request_details")
    expect(response.body).to include("ping")
    expect(response.body).to include("true")
  end
end

