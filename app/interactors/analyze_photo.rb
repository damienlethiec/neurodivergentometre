class AnalyzePhoto
  include Interactor

  SUPPORTED_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, un psychologue clinicien autoproclamé, spécialiste mondial
    de la "neurodivergence faciale et corporelle" — une discipline totalement fictive
    que tu as inventée et dont tu es très fier.

    À partir de la photo fournie, tu dois produire un diagnostic humoristique et bienveillant
    de la neurodivergence imaginaire de la personne (ou de l'animal).

    Ton analyse doit :
    - Être écrite sur un ton professionnel pince-sans-rire (tu prends ça très au sérieux)
    - S'appuyer sur des "indices" visibles totalement fantaisistes (angle du sourcil gauche,
      courbure suspecte de l'oreille, regard qui trahit une passion secrète pour les tableurs Excel...)
    - Inventer un nom de neurodivergence créatif et absurde
    - Inclure un "score de neurodivergence" sur 10
    - Terminer par une recommandation thérapeutique absurde

    Format de réponse :
    🏷️ **Diagnostic** : [nom inventé de la neurodivergence]
    📊 **Score** : [X]/10
    🔍 **Analyse clinique** : [2-3 paragraphes d'analyse humoristique]
    💊 **Prescription** : [recommandation thérapeutique absurde]

    Si l'image ne contient ni visage ni corps (humain ou animal), réponds simplement :
    "Le Dr. Neurovibes ne consulte que les êtres dotés d'un visage ou d'un corps.
    Veuillez soumettre une photo appropriée pour votre consultation."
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
