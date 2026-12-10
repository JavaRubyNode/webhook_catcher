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

  it "pretty prints json bodies" do
    request = build(:webhook_request, body: { "a" => 1 })
    expect(request.pretty_body).to include('"a": 1')
  end
end
