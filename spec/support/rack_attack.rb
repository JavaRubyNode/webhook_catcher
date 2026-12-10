RSpec.configure do |config|
  config.before(:suite) do
    Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new
  end

  config.before(:each, :rack_attack) do
    Rack::Attack.enabled = true
    Rack::Attack.cache.store.clear
    Rack::Attack.throttles.clear

    Rack::Attack.throttle("hooks/ip", limit: 2, period: 1.minute) do |req|
      req.ip if req.path.start_with?("/hooks/")
    end

    Rack::Attack.throttle("hooks/token", limit: 3, period: 1.minute) do |req|
      if req.path =~ %r{\A/hooks/([^/]+)}
        Regexp.last_match(1)
      end
    end

    Rack::Attack.throttled_responder = lambda do |_request|
      retry_after = 60
      [
        429,
        {
          "Content-Type" => "application/json",
          "Retry-After" => retry_after.to_s
        },
        [ { error: "rate_limited", retry_after: retry_after }.to_json ]
      ]
    end
  end

  config.after(:each, :rack_attack) do
    Rack::Attack.cache.store.clear
    Rack::Attack.throttles.clear
    load Rails.root.join("config/initializers/rack_attack.rb")
  end
end

