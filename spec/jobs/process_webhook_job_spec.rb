require "rails_helper"

RSpec.describe ProcessWebhookJob, type: :job do
  let(:endpoint) { create(:endpoint) }

  it "delegates persistence to the service object" do
    expect(Webhooks::PersistRequest).to receive(:call).with(
      hash_including(
        endpoint: endpoint,
        http_method: "POST",
        raw_body: '{"ok":true}'
      )
    )

    described_class.perform_now(
      endpoint_id: endpoint.id,
      http_method: "POST",
      headers: { "Content-Type" => "application/json" },
      raw_body: '{"ok":true}',
      content_type: "application/json",
      source_ip: "127.0.0.1"
    )
  end

  it "persists when executed end-to-end" do
    expect {
      described_class.perform_now(
        endpoint_id: endpoint.id,
        http_method: "POST",
        headers: { "Content-Type" => "text/plain" },
        raw_body: "plain-text",
        content_type: "text/plain",
        source_ip: "10.0.0.1"
      )
    }.to change(WebhookRequest, :count).by(1)

    expect(WebhookRequest.last.body).to eq("_raw" => "plain-text")
  end
end
