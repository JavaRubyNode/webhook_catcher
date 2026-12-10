class WebhookRequest < ApplicationRecord
  belongs_to :endpoint

  validates :http_method, presence: true

  scope :recent_first, -> { order(created_at: :desc) }

  def pretty_body
    JSON.pretty_generate(body)
  rescue JSON::GeneratorError
    body.to_s
  end

  def raw_body?
    body.is_a?(Hash) && body.keys == [ "_raw" ]
  end
end
