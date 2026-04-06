module ApplicationHelper
  def random_disclaimer
    I18n.t("disclaimers").sample
  end

  def random_subtitle
    I18n.t("subtitles").sample
  end

  def random_patient_count
    number_with_delimiter(rand(100_000..999_999), delimiter: " ")
  end

  def loading_messages_json
    @loading_messages_json ||= I18n.t("loading_messages").to_json
  end

  def render_markdown(text)
    return "" if text.blank?

    renderer = Redcarpet::Render::HTML.new(hard_wrap: true, filter_html: true)
    markdown = Redcarpet::Markdown.new(renderer, autolink: true, fenced_code_blocks: true)
    markdown.render(text).html_safe
  end
end
