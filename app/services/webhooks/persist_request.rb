module Webhooks
  class PersistRequest
    def self.call(**kwargs)
      new(**kwargs).call
    end

    def initialize(endpoint:, http_method:, headers:, raw_body:, content_type:, source_ip:)
      @endpoint = endpoint
      @http_method = http_method
      @headers = headers
      @raw_body = raw_body
      @content_type = content_type
      @source_ip = source_ip
    end

    def call
      started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      request = @endpoint.webhook_requests.create!(
        http_method: @http_method.to_s.upcase,
        headers: @headers,
        body: BodyNormalizer.call(@raw_body),
        content_type: @content_type,
        source_ip: @source_ip
      )

      broadcast!(request)

      duration_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round(1)
      Rails.logger.info(
        "[PersistRequest] endpoint=#{@endpoint.token[0, 8]}… " \
        "request_id=#{request.id} method=#{request.http_method} duration_ms=#{duration_ms}"
      )

      request
    end

    private

    def broadcast!(request)
      Turbo::StreamsChannel.broadcast_remove_to(
        @endpoint.turbo_stream_name,
        target: "empty_requests"
      )

      Turbo::StreamsChannel.broadcast_prepend_to(
        @endpoint.turbo_stream_name,
        target: "webhook_requests",
        partial: "webhook_requests/request_row",
        locals: { webhook_request: request, endpoint: @endpoint }
      )
    end
  end
end
