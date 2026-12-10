require "rails_helper"

RSpec.describe "Hooks ingest", type: :request do
  let(:endpoint) { create(:endpoint) }

  it "accepts a webhook and enqueues processing" do
    expect {
      post hook_path(endpoint.token),
           params: { hello: "world" }.to_json,
           headers: { "CONTENT_TYPE" => "application/json" }
    }.to have_enqueued_job(ProcessWebhookJob)

    expect(response).to have_http_status(:accepted)
    expect(response.parsed_body["status"]).to eq("accepted")
  end

  it "returns not found for unknown tokens" do
    post hook_path("missing-token"), params: "{}"
    expect(response).to have_http_status(:not_found)
  end

  it "accepts non-json bodies" do
    expect {
      post hook_path(endpoint.token),
           params: "foo=bar",
           headers: { "CONTENT_TYPE" => "text/plain" }
    }.to have_enqueued_job(ProcessWebhookJob)

    expect(response).to have_http_status(:accepted)
  end
end
