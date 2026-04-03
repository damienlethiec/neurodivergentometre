require "test_helper"

class PhotoAnalyzerTest < ActiveSupport::TestCase
  setup do
    @uploaded_file = ActionDispatch::Http::UploadedFile.new(
      tempfile: File.open(Rails.root.join("test/fixtures/files/test_photo.jpg")),
      filename: "test_photo.jpg",
      type: "image/jpeg"
    )
  end

  test "calls RubyLLM with image and system prompt and returns content" do
    asked_prompt = nil
    asked_with = nil

    mock_chat = Object.new
    mock_chat.define_singleton_method(:with_instructions) { |_| self }
    mock_chat.define_singleton_method(:ask) do |prompt, with:|
      asked_prompt = prompt
      asked_with = with
      Struct.new(:content).new("Diagnostic: Hyperactivite oculaire")
    end

    original_chat = RubyLLM.method(:chat)
    RubyLLM.define_singleton_method(:chat) { mock_chat }

    result = PhotoAnalyzer.new(@uploaded_file).call
    assert_equal "Diagnostic: Hyperactivite oculaire", result
    assert_equal "Analyse cette photo.", asked_prompt
    assert_kind_of String, asked_with
  ensure
    RubyLLM.define_singleton_method(:chat, original_chat)
  end

  test "passes the correct system prompt" do
    captured_instructions = nil

    mock_chat = Object.new
    mock_chat.define_singleton_method(:with_instructions) do |instructions|
      captured_instructions = instructions
      self
    end
    mock_chat.define_singleton_method(:ask) do |_prompt, with:|
      Struct.new(:content).new("result")
    end

    original_chat = RubyLLM.method(:chat)
    RubyLLM.define_singleton_method(:chat) { mock_chat }

    PhotoAnalyzer.new(@uploaded_file).call

    assert_includes captured_instructions, "Dr. Neurovibes"
    assert_includes captured_instructions, "neurodivergence"
  ensure
    RubyLLM.define_singleton_method(:chat, original_chat)
  end
end
