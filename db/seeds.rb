demo = Endpoint.find_or_create_by!(token: "demo-webhook-catcher")

demo.webhook_requests.destroy_all

samples = [
  {
    http_method: "POST",
    content_type: "application/json",
    source_ip: "203.0.113.10",
    headers: {
      "Content-Type" => "application/json",
      "User-Agent" => "Stripe/1.0",
      "Stripe-Signature" => "t=1710000000,v1=demo"
    },
    body: {
      "id" => "evt_1DemoStripe",
      "object" => "event",
      "type" => "payment_intent.succeeded",
      "data" => {
        "object" => {
          "id" => "pi_3Demo",
          "amount" => 2500,
          "currency" => "usd",
          "status" => "succeeded"
        }
      }
    }
  },
  {
    http_method: "POST",
    content_type: "application/json",
    source_ip: "140.82.112.4",
    headers: {
      "Content-Type" => "application/json",
      "User-Agent" => "GitHub-Hookshot/demo",
      "X-GitHub-Event" => "push",
      "X-Hub-Signature-256" => "sha256=demo"
    },
    body: {
      "ref" => "refs/heads/main",
      "repository" => { "full_name" => "acme/webhook_catcher" },
      "pusher" => { "name" => "octocat" },
      "commits" => [ { "id" => "abc123", "message" => "Improve ingest latency" } ]
    }
  },
  {
    http_method: "POST",
    content_type: "application/json",
    source_ip: "23.227.38.65",
    headers: {
      "Content-Type" => "application/json",
      "X-Shopify-Topic" => "orders/create",
      "X-Shopify-Shop-Domain" => "demo.myshopify.com"
    },
    body: {
      "id" => 5_678_901_234,
      "email" => "customer@example.com",
      "total_price" => "129.00",
      "currency" => "USD",
      "line_items" => [ { "title" => "WebhookCatcher Sticker", "quantity" => 2 } ]
    }
  },
  {
    http_method: "POST",
    content_type: "application/json",
    source_ip: "54.230.12.8",
    headers: {
      "Content-Type" => "application/json",
      "User-Agent" => "Slackbot 1.0"
    },
    body: {
      "token" => "demo",
      "team_id" => "T0001",
      "type" => "event_callback",
      "event" => { "type" => "message", "text" => "deploy succeeded", "user" => "U123" }
    }
  },
  {
    http_method: "POST",
    content_type: "text/plain",
    source_ip: "198.51.100.42",
    headers: {
      "Content-Type" => "text/plain",
      "X-Custom-Hook" => "legacy-system"
    },
    body: { "_raw" => "order=42&status=paid&legacy=true" }
  }
]

samples.each_with_index do |sample, index|
  demo.webhook_requests.create!(
    sample.merge(created_at: Time.current - index.minutes)
  )
end

puts "Seeded endpoint token=demo-webhook-catcher with #{demo.webhook_requests.count} requests"
puts "Inspector: /e/demo-webhook-catcher"
puts "Ingest:    /hooks/demo-webhook-catcher"
