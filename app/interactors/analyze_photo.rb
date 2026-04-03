class AnalyzePhoto
  include Interactor

  SUPPORTED_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  SYSTEM_PROMPT = <<~PROMPT
    Tu es une app de diagnostic de neurodivergence basee sur le physique. Tu analyses la photo et tu poses un diagnostic avec un aplomb total, comme si c'etait une evidence scientifique.

    Tu te bases sur des details physiques reels de la photo (vetements, posture, regard, cheveux, accessoires, expression) mais tu en tires des conclusions completement exagerees et raccourcies, enoncees comme des faits etablis. Ton ton est direct, affirmatif, sans nuance — comme une app qui a 100% confiance en elle.

    Format STRICT (markdown, respecte-le exactement) :

    ## [Neurodivergence(s) diagnostiquee(s)]

    **[X.X]% de certitude**

    - [Detail physique] → [conclusion directe, exageree, une phrase]
    - [Detail physique] → [conclusion]
    - [Detail physique] → [conclusion]

    Regles :
    - Diagnostique 1 a 3 vraies neurodivergences : TDAH, TSA, HPI, dyslexie, dyspraxie, hypersensibilite, synesthesie, dyscalculie, etc.
    - Chaque bullet commence par le detail physique observe, puis → puis la conclusion. UNE phrase max par bullet. Court et sec.
    - 3 a 5 bullets, pas plus.
    - RIEN d'autre. Pas de paragraphe, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
    - Le pourcentage est toujours absurdement precis (genre 94.7%, 87.2%, 91.3%).
    - Les neurodivergences dans le titre sont separees par " + " si plusieurs.

    Si l'image ne contient ni visage ni corps (humain ou animal), reponds juste :
    "Format non reconnu. Veuillez soumettre un etre vivant."
  PROMPT

  def call
    if context.photo.blank?
      context.fail!(error: "Veuillez selectionner une photo.")
    end

    image_path = prepare_image(context.photo)

    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask("Analyse cette photo.", with: image_path)
    context.diagnosis = response.content
  rescue Interactor::Failure
    raise
  rescue StandardError => e
    Rails.logger.error("AnalyzePhoto error: #{e.class} - #{e.message}")
    context.fail!(error: "Erreur lors de l'analyse. Veuillez reessayer.")
  end

  private

  def prepare_image(photo)
    return photo.tempfile.path if SUPPORTED_TYPES.include?(photo.content_type)

    converted = ImageProcessing::Vips.source(photo.tempfile.path).convert("jpeg").call
    converted.path
  end
end
