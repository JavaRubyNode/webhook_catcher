require "rails_helper"

RSpec.describe "Rack::Attack on hooks", type: :request, rack_attack: true do
  let(:endpoint) { create(:endpoint) }

  it "returns 429 when the IP throttle is exceeded" do
    2.times do
      post hook_path(endpoint.token), params: "{}", headers: { "CONTENT_TYPE" => "application/json" }
      expect(response).to have_http_status(:accepted)
    end

    post hook_path(endpoint.token), params: "{}", headers: { "CONTENT_TYPE" => "application/json" }

    expect(response).to have_http_status(:too_many_requests)
    expect(response.headers["Retry-After"]).to eq("60")
    expect(response.parsed_body["error"]).to eq("rate_limited")
  end
end
