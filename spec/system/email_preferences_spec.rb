# frozen_string_literal: true

describe "MLM daily summary email preferences" do
  fab!(:user)

  let(:field) { "user_mlm_daily_summary_enabled" }
  let(:checkbox) { '[data-setting-name="user-mlm-daily-summary-enabled"] input' }

  before do
    SiteSetting.mlm_daily_summary_enabled = true
    sign_in(user)
  end

  it "saves both choices across page loads without creating a default on read" do
    visit "/my/preferences/emails"
    expect(page).to have_css("#{checkbox}:not(:checked)")
    expect(UserCustomField.exists?(user_id: user.id, name: field)).to be(false)

    [true, false].each do |enabled|
      find(checkbox).click
      find("button.save-changes").click
      expect(page).to have_css(".save-button .saved")
      expect(user.reload.custom_fields[field]).to eq(enabled)

      page.refresh
      expect(page).to have_css(enabled ? "#{checkbox}:checked" : "#{checkbox}:not(:checked)")
    end
  end

  it "hides the preference when disabled" do
    SiteSetting.mlm_daily_summary_enabled = false
    visit "/my/preferences/emails"
    expect(page).to have_css("button.save-changes")
    expect(page).to have_no_css(checkbox)
  end
end
