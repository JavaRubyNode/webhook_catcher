require "rails_helper"

RSpec.describe Endpoint, type: :model do
  it "assigns a uuid token on create" do
    endpoint = described_class.create!
    expect(endpoint.token).to match(/\A[0-9a-f-]{36}\z/)
  end

  it "keeps an explicitly provided token" do
    endpoint = described_class.create!(token: "custom-token")
    expect(endpoint.token).to eq("custom-token")
  end

  it "requires a unique token" do
    described_class.create!(token: "fixed-token")
    duplicate = described_class.new(token: "fixed-token")
    expect(duplicate).not_to be_valid
  end

  it "exposes a turbo stream name" do
    endpoint = build(:endpoint, token: "abc")
    expect(endpoint.turbo_stream_name).to eq("endpoint_abc")
  end

  it "exposes the hook path" do
    endpoint = build(:endpoint, token: "abc")
    expect(endpoint.hook_path).to eq("/hooks/abc")
  end

  it "destroys associated webhook requests" do
    endpoint = create(:endpoint)
    create(:webhook_request, endpoint: endpoint)

    expect { endpoint.destroy! }.to change(WebhookRequest, :count).by(-1)
  end
end
