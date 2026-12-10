class ProcessWebhookJob < ApplicationJob
  queue_as :default

  def perform(endpoint_id:, http_method:, headers:, raw_body:, content_type:, source_ip:)
    endpoint = Endpoint.find(endpoint_id)

    Webhooks::PersistRequest.call(
      endpoint: endpoint,
      http_method: http_method,
      headers: headers,
      raw_body: raw_body,
      content_type: content_type,
      source_ip: source_ip
    )
  end
end
