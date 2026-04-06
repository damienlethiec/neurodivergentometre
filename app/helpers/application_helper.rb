module ApplicationHelper
  DISCLAIMERS = [
    "*Precision scientifique de 0%. Aucun neurone n'a ete maltraite.",
    "*Approuve par 0 medecins sur 0.",
    "*Le Dr. Neurovibes a obtenu son diplome sur Wish.",
    "*Rembourse si votre neurodivergence disparait apres consultation.",
    "*Etude realisee sur un echantillon de 1 personne (le developpeur).",
    "*Aucune IA n'a ete blessee durant cette analyse. Juste un peu confuse.",
    "*Ce diagnostic a autant de valeur qu'un horoscope. Peut-etre moins."
  ].freeze

  SUBTITLES = [
    "Specialiste en neurodivergence faciale",
    "Diplomate en phrenologie numerique",
    "Neurologue auto-proclame depuis 2024",
    "Chercheur en vibes cerebrales",
    "Expert en diagnostic au doigt mouille"
  ].freeze

  def random_disclaimer
    DISCLAIMERS.sample
  end

  def random_subtitle
    SUBTITLES.sample
  end

  def random_patient_count
    rand(100_000..999_999).to_s.gsub(/(\d)(?=(\d{3})+$)/, '\1 ')
  end

  def render_markdown(text)
    return "" if text.blank?

    renderer = Redcarpet::Render::HTML.new(hard_wrap: true, filter_html: false)
    markdown = Redcarpet::Markdown.new(renderer, autolink: true, fenced_code_blocks: true)
    markdown.render(text).html_safe
  end
end
