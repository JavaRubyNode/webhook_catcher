require "rails_helper"

RSpec.describe Webhooks::BodyNormalizer do
  it "parses json objects" do
    expect(described_class.call('{"hello":"world"}')).to eq("hello" => "world")
  end

  it "wraps arrays" do
    expect(described_class.call("[1,2]")).to eq("_items" => [ 1, 2 ])
  end

  it "wraps scalar json values" do
    expect(described_class.call("true")).to eq("_value" => true)
    expect(described_class.call("42")).to eq("_value" => 42)
  end

  it "wraps non-json as _raw" do
    expect(described_class.call("not-json")).to eq("_raw" => "not-json")
  end

  it "handles blank bodies" do
    expect(described_class.call("")).to eq("_raw" => "")
    expect(described_class.call("   ")).to eq("_raw" => "")
  end
end
