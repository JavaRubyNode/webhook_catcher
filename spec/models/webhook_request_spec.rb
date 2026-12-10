require "rails_helper"

RSpec.describe WebhookRequest, type: :model do
  it "belongs to an endpoint" do
    request = create(:webhook_request)
    expect(request.endpoint).to be_present
  end

  it "detects raw body payloads" do
    request = build(:webhook_request, body: { "_raw" => "hello" })
    expect(request).to be_raw_body
  end

  it "does not treat structured payloads as raw" do
    request = build(:webhook_request, body: { "ok" => true })
    expect(request).not_to be_raw_body
  end

  it "pretty prints json bodies" do
    request = build(:webhook_request, body: { "a" => 1 })
    expect(request.pretty_body).to include('"a": 1')
  end

  it "falls back to to_s when json generation fails" do
    request = build(:webhook_request, body: { "a" => 1 })
    allow(JSON).to receive(:pretty_generate).and_raise(JSON::GeneratorError.new("boom"))

    expect(request.pretty_body).to eq({ "a" => 1 }.to_s)
  end

  it "orders recent first" do
    endpoint = create(:endpoint)
    older = create(:webhook_request, endpoint: endpoint, created_at: 2.hours.ago)
    newer = create(:webhook_request, endpoint: endpoint, created_at: 1.hour.ago)

    expect(endpoint.webhook_requests.recent_first).to eq([ newer, older ])
  end

  it "requires http_method" do
    request = build(:webhook_request, http_method: nil)
    expect(request).not_to be_valid
  end
end
