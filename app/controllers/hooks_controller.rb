class HooksController < ApplicationController
  skip_forgery_protection

  def create
    endpoint = Endpoint.find_by(token: params[:token])
    return head :not_found unless endpoint

    job = ProcessWebhookJob.perform_later(
      endpoint_id: endpoint.id,
      http_method: request.request_method,
      headers: filtered_headers,
      raw_body: request.raw_post.to_s,
      content_type: request.media_type,
      source_ip: request.remote_ip
    )

    render json: { status: "accepted", jid: job.provider_job_id }, status: :accepted
  end

  private

  EXCLUDED_HEADERS = %w[
    HTTP_COOKIE
    HTTP_CONNECTION
    HTTP_KEEP_ALIVE
    HTTP_PROXY_AUTHENTICATE
    HTTP_PROXY_AUTHORIZATION
    HTTP_TE
    HTTP_TRAILER
    HTTP_TRANSFER_ENCODING
    HTTP_UPGRADE
  ].freeze

  def filtered_headers
    request.headers.each_with_object({}) do |(key, value), memo|
      next unless key.start_with?("HTTP_") || %w[CONTENT_TYPE CONTENT_LENGTH].include?(key)
      next if EXCLUDED_HEADERS.include?(key)

      header_name =
        case key
        when "CONTENT_TYPE" then "Content-Type"
        when "CONTENT_LENGTH" then "Content-Length"
        else key.delete_prefix("HTTP_").split("_").map(&:capitalize).join("-")
        end

      memo[header_name] = value.to_s
    end
  end
end
