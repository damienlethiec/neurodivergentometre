require "rails_helper"

RSpec.describe AnalyzePhoto do
  subject(:result) { described_class.call(photo: uploaded_file) }

  let(:uploaded_file) do
    ActionDispatch::Http::UploadedFile.new(
      tempfile: File.open(Rails.root.join("spec/fixtures/files/test_photo.jpg")),
      filename: "test_photo.jpg",
      type: "image/jpeg"
    )
  end

  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "Diagnostic: Hyperactivite oculaire") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("Diagnostic: Hyperactivite oculaire")
  end

  it "calls RubyLLM with the photo path" do
    result

    expect(mock_chat).to have_received(:ask).with("Analyse cette photo.", with: uploaded_file.tempfile.path)
  end

  it "passes the system prompt with neurodivergence instructions" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("Dr. Neurovibes").and(
        including("spectre autistique, TDAH, HPI, hypersensibilite, synesthesie")
      ).and(
        including("Exactement 3 bullets")
      ).and(
        including("EN DERNIER, en gras")
      ).and(
        including("PAS de fleche")
      )
    )
  end

  context "when photo is missing" do
    subject(:result) { described_class.call(photo: nil) }

    it "fails with an error message" do
      expect(result).to be_failure
      expect(result.error).to eq("Veuillez selectionner une photo.")
    end
  end

  context "when RubyLLM raises an error" do
    before do
      allow(mock_chat).to receive(:ask).and_raise(StandardError, "API error")
    end

    it "fails with an error message" do
      expect(result).to be_failure
      expect(result.error).to eq("Erreur lors de l'analyse. Veuillez reessayer.")
    end
  end

  context "when RubyLLM times out" do
    before do
      allow(mock_chat).to receive(:ask).and_raise(Faraday::TimeoutError)
    end

    it "fails with a timeout-specific error message" do
      expect(result).to be_failure
      expect(result.error).to eq("Le Dr. Neurovibes est deborde. Reessayez dans quelques instants.")
    end
  end
end
