FactoryBot.define do
  factory :webhook_request do
    endpoint
    http_method { "POST" }
    headers { { "Content-Type" => "application/json" } }
    body { { "ok" => true } }
    content_type { "application/json" }
    source_ip { "127.0.0.1" }
  end
end
