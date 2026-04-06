class AnalyzePhoto
  include Interactor

  SUPPORTED_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, une app de diagnostic de neurodivergence basee sur le physique. Tu analyses la photo et tu poses un diagnostic avec un aplomb total, comme si c'etait une evidence scientifique.

    Tu te bases sur des details physiques reels de la photo (vetements, posture, regard, cheveux, accessoires, expression) mais tu en tires des conclusions completement exagerees et raccourcies, enoncees comme des faits etablis. Ton ton est direct, affirmatif, sans nuance — comme une app qui a 100% confiance en elle.

    Format STRICT (markdown, respecte-le exactement) :

    ## [Neurodivergence(s) diagnostiquee(s)]

    *[X.X]% de certitude*

    - [emoji] **[Detail physique observe]** : [conclusion directe, exageree, une phrase]
    - [emoji] **[Detail physique observe]** : [conclusion]
    - [emoji] **[Detail physique observe]** : [conclusion]

    Regles :
    - Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
    - Exactement 3 bullets. Chaque bullet commence par un emoji pertinent et fun, puis le detail physique en gras, puis " : " puis la conclusion. PAS de fleche. UNE phrase max par bullet. Court et percutant.
    - RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature, pas de phrase de synthese.
    - Le pourcentage est toujours absurdement precis (genre 94.7%, 87.2%, 91.3%). Il apparait juste sous le titre, en italique.
    - Les neurodivergences dans le titre sont separees par " + " si plusieurs.

    Si l'image ne contient ni visage ni corps (humain ou animal), reponds juste :
    "Format non reconnu. Veuillez soumettre un etre vivant."
  PROMPT

  def call
    if context.photo.blank?
      context.fail!(error: I18n.t("errors.photo_blank"))
    end

    image_path = prepare_image(context.photo)

    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask("Analyse cette photo.", with: image_path)
    context.diagnosis = response.content
  rescue Interactor::Failure
    raise
  rescue Faraday::TimeoutError
    context.fail!(error: I18n.t("errors.timeout"))
  rescue StandardError => e
    Rails.logger.error("AnalyzePhoto error: #{e.class} - #{e.message}")
    context.fail!(error: I18n.t("errors.generic"))
  end

  private

  def prepare_image(photo)
    return photo.tempfile.path if SUPPORTED_TYPES.include?(photo.content_type)

    converted = ImageProcessing::Vips.source(photo.tempfile.path).convert("jpeg").call
    converted.path
  end
end
