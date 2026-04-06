require "rails_helper"

RSpec.describe ApplicationHelper do
  describe "#random_disclaimer" do
    it "returns a string from the disclaimers pool" do
      disclaimers = [
        "*Precision scientifique de 0%. Aucun neurone n'a ete maltraite.",
        "*Approuve par 0 medecins sur 0.",
        "*Le Dr. Neurovibes a obtenu son diplome sur Wish.",
        "*Rembourse si votre neurodivergence disparait apres consultation.",
        "*Etude realisee sur un echantillon de 1 personne (le developpeur).",
        "*Aucune IA n'a ete blessee durant cette analyse. Juste un peu confuse.",
        "*Ce diagnostic a autant de valeur qu'un horoscope. Peut-etre moins."
      ]

      result = helper.random_disclaimer

      expect(disclaimers).to include(result)
    end
  end

  describe "#random_subtitle" do
    it "returns a string from the subtitles pool" do
      subtitles = [
        "Specialiste en neurodivergence faciale",
        "Diplomate en phrenologie numerique",
        "Neurologue auto-proclame depuis 2024",
        "Chercheur en vibes cerebrales",
        "Expert en diagnostic au doigt mouille"
      ]

      result = helper.random_subtitle

      expect(subtitles).to include(result)
    end
  end

  describe "#random_patient_count" do
    it "returns a formatted number between 100_000 and 999_999" do
      result = helper.random_patient_count

      expect(result).to match(/\A\d{3}\s\d{3}\z/)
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
