require "rails_helper"

RSpec.describe ApplicationHelper do
  describe "#random_disclaimer" do
    it "returns a string from the disclaimers pool" do
      result = helper.random_disclaimer

      expect(I18n.t("disclaimers")).to include(result)
    end
  end

  describe "#random_subtitle" do
    it "returns a string from the subtitles pool" do
      result = helper.random_subtitle

      expect(I18n.t("subtitles")).to include(result)
    end
  end

  describe "#random_patient_count" do
    it "returns a formatted number between 100_000 and 999_999" do
      result = helper.random_patient_count

      expect(result).to match(/\A\d{3}\s\d{3}\z/)
    end
  end

  describe "#loading_messages_json" do
    it "returns a JSON array of loading messages" do
      result = JSON.parse(helper.loading_messages_json)

      expect(result).to be_an(Array)
      expect(result).to eq(I18n.t("loading_messages"))
    end
  end

  describe "#render_markdown" do
    it "returns empty string for blank text" do
      expect(helper.render_markdown(nil)).to eq("")
    end

    it "renders markdown to HTML" do
      result = helper.render_markdown("**bold**")

      expect(result).to include("<strong>bold</strong>")
    end

    it "strips dangerous HTML tags" do
      result = helper.render_markdown('<script>alert("xss")</script> hello')

      expect(result).not_to include("<script>")
      expect(result).to include("hello")
    end
  end
end
