require "rails_helper"

RSpec.describe AnalyzeQuiz do
  subject(:result) { described_class.call(answers: answers) }

  let(:answers) do
    {
      "q1" => "Je commence 12 projets en même temps",
      "q2" => "Les étiquettes de vêtements me rendent fou",
      "q3" => "Lancez un monologue de 4 heures sur les dinosaures",
      "q4" => "Je compte sur mes doigts",
      "q5" => "Relisez 7 fois puis demandez l'avis de 3 personnes"
    }
  end

  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "## TDAH + HPI\n\n- test") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  describe ".random_questions" do
    it "returns 5 questions" do
      questions = described_class.random_questions

      expect(questions.length).to eq(5)
    end

    it "returns questions with id, text, and choices" do
      questions = described_class.random_questions

      questions.each do |q|
        expect(q).to have_key(:id)
        expect(q).to have_key(:text)
        expect(q).to have_key(:choices)
        expect(q[:choices].length).to eq(3)
      end
    end

    it "selects from the pool of 15 questions" do
      all_keys = I18n.t("quiz_questions").keys.map(&:to_s)

      questions = described_class.random_questions

      questions.each do |q|
        expect(all_keys).to include(q[:id])
      end
    end
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("## TDAH + HPI\n\n- test")
  end

  it "sends formatted answers to the LLM" do
    result

    expect(mock_chat).to have_received(:ask).with(
      a_string_including("12 projets")
    )
  end

  it "passes a system prompt about quiz analysis" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("questionnaire")
    )
  end

  context "when answers are blank" do
    let(:answers) { {} }

    it "fails with an error" do
      expect(result).to be_failure
      expect(result.error).to eq(I18n.t("errors.quiz_blank"))
    end
  end
end
