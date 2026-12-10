require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  it "is available to views" do
    expect(helper).to be_a(Object)
    expect(ApplicationHelper).to be_a(Module)
  end
end
