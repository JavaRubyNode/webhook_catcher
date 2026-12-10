class Rack::Attack
  throttle("hooks/ip", limit: 60, period: 1.minute) do |req|
    req.ip if req.path.start_with?("/hooks/")
  end

  throttle("hooks/token", limit: 120, period: 1.minute) do |req|
    if req.path =~ %r{\A/hooks/([^/]+)}
      Regexp.last_match(1)
    end
  end

  self.throttled_responder = lambda do |_request|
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
