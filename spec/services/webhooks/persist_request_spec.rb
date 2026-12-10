require "rails_helper"

RSpec.describe Webhooks::PersistRequest do
  let(:endpoint) { create(:endpoint) }

  it "persists a normalized webhook request" do
    expect {
      described_class.call(
        endpoint: endpoint,
        http_method: "post",
        headers: { "Content-Type" => "application/json" },
        raw_body: '{"event":"ping"}',
        content_type: "application/json",
        source_ip: "1.2.3.4"
      )
    }.to change(WebhookRequest, :count).by(1)

    request = WebhookRequest.last
    expect(request.http_method).to eq("POST")
    expect(request.body).to eq("event" => "ping")
    expect(request.source_ip).to eq("1.2.3.4")
  end

  it "broadcasts a turbo stream prepend" do
    expect(Turbo::StreamsChannel).to receive(:broadcast_remove_to).with(
      endpoint.turbo_stream_name,
      target: "empty_requests"
    )
    expect(Turbo::StreamsChannel).to receive(:broadcast_prepend_to).with(
      endpoint.turbo_stream_name,
      hash_including(target: "webhook_requests")
    )

    described_class.call(
      endpoint: endpoint,
      http_method: "POST",
      headers: {},
      raw_body: "{}",
      content_type: "application/json",
      source_ip: "127.0.0.1"
    )
  end
end
