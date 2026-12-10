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

  it "filters hop-by-hop and cookie headers while keeping content metadata" do
    perform_enqueued_jobs do
      post hook_path(endpoint.token),
           params: "{}",
           headers: {
             "CONTENT_TYPE" => "application/json",
             "CONTENT_LENGTH" => "2",
             "HTTP_COOKIE" => "session=secret",
             "HTTP_CONNECTION" => "keep-alive",
             "HTTP_X_CUSTOM_HOOK" => "demo"
           }
    end

    expect(response).to have_http_status(:accepted)
    stored = WebhookRequest.order(:id).last
    expect(stored.headers).to include(
      "Content-Type" => "application/json",
      "X-Custom-Hook" => "demo"
    )
    expect(stored.headers.keys).not_to include("Cookie")
    expect(stored.headers.keys).not_to include("Connection")
  end

  it "accepts put patch delete and get" do
    %i[put patch delete get].each do |http_verb|
      expect {
        public_send(http_verb, hook_path(endpoint.token), params: "{}", headers: { "CONTENT_TYPE" => "application/json" })
      }.to have_enqueued_job(ProcessWebhookJob)

      expect(response).to have_http_status(:accepted)
    end
  end
end
