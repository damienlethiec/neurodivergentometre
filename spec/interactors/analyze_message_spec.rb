require "rails_helper"

RSpec.describe AnalyzeMessage do
  subject(:result) { described_class.call(message: message) }

  let(:message) { "Salut !!! Bon alors j'ai 47 onglets ouverts et je viens de passer 3h sur Wikipedia" }
  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "## TDAH\n\n- test") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("## TDAH\n\n- test")
  end

  it "sends the message to the LLM" do
    result

    expect(mock_chat).to have_received(:ask).with(message)
  end

  it "passes a system prompt about text analysis" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("style d'ecriture")
    )
  end

  context "when message is blank" do
    let(:message) { "" }

    it "fails with an error" do
      expect(result).to be_failure
      expect(result.error).to eq(I18n.t("errors.message_blank"))
    end
  end
end
