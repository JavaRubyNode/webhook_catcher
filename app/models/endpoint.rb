class Endpoint < ApplicationRecord
  has_many :webhook_requests, dependent: :destroy

  validates :token, presence: true, uniqueness: true

  before_validation :assign_token, on: :create

  def turbo_stream_name
    "endpoint_#{token}"
  end

  def hook_path
    "/hooks/#{token}"
  end

  private

  def assign_token
    self.token ||= SecureRandom.uuid
  end
end
