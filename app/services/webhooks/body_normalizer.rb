module Webhooks
  class BodyNormalizer
    def self.call(raw_body)
      new(raw_body).call
    end

    def initialize(raw_body)
      @raw_body = raw_body.to_s
    end

    def call
      return { "_raw" => "" } if @raw_body.strip.empty?

      parsed = JSON.parse(@raw_body)
      case parsed
      when Hash
        parsed
      when Array
        { "_items" => parsed }
      else
        { "_value" => parsed }
      end
    rescue JSON::ParserError
      { "_raw" => @raw_body }
    end
  end
end
