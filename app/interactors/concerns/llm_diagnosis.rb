module LlmDiagnosis
  extend ActiveSupport::Concern

  private

  def diagnose(prompt_text, with: nil)
    chat = RubyLLM.chat(provider: :anthropic, assume_model_exists: true)
    chat.with_instructions(self.class::SYSTEM_PROMPT)
    response = with ? chat.ask(prompt_text, with: with) : chat.ask(prompt_text)
    context.diagnosis = response.content
  rescue Interactor::Failure
    raise
  rescue Faraday::TimeoutError
    context.fail!(error: I18n.t("errors.timeout"))
  rescue StandardError => e
    Rails.logger.error("#{self.class} error: #{e.class} - #{e.message}")
    context.fail!(error: I18n.t("errors.generic"))
  end
end
