require "rails_helper"

RSpec.describe ApplicationMailer, type: :mailer do
  it "sets the default from address and layout" do
    mailer = described_class.new

    expect(described_class.default[:from]).to eq("from@example.com")
    expect(described_class._layout).to eq("mailer")
    expect(mailer).to be_a(ActionMailer::Base)
  end
end
