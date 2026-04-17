RubyLLM.configure do |config|
  config.anthropic_api_key = Rails.application.credentials.anthropic_api_key
  config.default_model = "claude-opus-4-7"
  config.request_timeout = 30
end
