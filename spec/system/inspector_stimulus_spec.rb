require "rails_helper"

RSpec.describe "Inspector Stimulus controllers", type: :system do
  let!(:endpoint) { create(:endpoint, token: "system-demo-token") }
  let!(:webhook_request) do
    create(
      :webhook_request,
      endpoint: endpoint,
      body: {
        "alpha" => { "nested" => true, "count" => 2 },
        "beta" => [ 1, 2, 3 ],
        "gamma" => "ok"
      }
    )
  end

  it "copies the webhook URL with the clipboard controller" do
    visit endpoint_path(endpoint.token)

    page.execute_script(<<~JS)
      window.__copied = null;
      navigator.clipboard.writeText = async (text) => { window.__copied = text; };
    JS

    within('[data-controller="clipboard"]', match: :first) do
      click_button "Copy"
    end

    expect(page).to have_content("Copied")
    copied = page.evaluate_script("window.__copied")
    expect(copied).to include("/hooks/#{endpoint.token}")
  end

  it "collapses and expands JSON with the json-viewer controller" do
    visit endpoint_path(endpoint.token)
    click_link href: endpoint_webhook_request_path(endpoint.token, webhook_request)

    within("turbo-frame#request_details") do
      expect(page).to have_css('[data-json-viewer-target="output"]', text: "nested")

      output = find('[data-json-viewer-target="output"]')
      original = output.text

      click_button "Collapse / Expand"
      expect(output.text).to include("…")
      expect(output.text).not_to eq(original)

      click_button "Collapse / Expand"
      expect(output.text).to eq(original)
    end
  end
end
