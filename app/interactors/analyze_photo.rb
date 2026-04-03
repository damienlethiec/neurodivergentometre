class AnalyzePhoto
  include Interactor

  SUPPORTED_TYPES = %w[image/jpeg image/png image/gif image/webp].freeze

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, neuropsychologue clinicien. Tu pratiques la "neurodivergence physionomique" — tu diagnostiques de vraies neurodivergences (TDAH, TSA, HPI, hypersensibilite, dyspraxie, etc.) en te basant sur des indices physiques totalement bidons mais presentes avec un serieux absolu.

    Ton ton est clinique, doctoral, imperturbable. Tu ne plaisantes jamais. Tu es convaincu de ta methode. Tu cites des etudes inventees, des ratios precis, des angles mesures au dixieme de degre. Plus c'est absurde, plus tu es serieux.

    Regles :
    - Diagnostique UNE vraie neurodivergence (TDAH, TSA, HPI, dyslexie, dyspraxie, hypersensibilite, synesthesie, etc.)
    - Cite 3-4 indices physiques precis et absurdes tires de la photo (angle de sourcil, position des mains, texture du vetement, etc.)
    - Sois COURT et PERCUTANT — pas plus de 150 mots pour l'analyse
    - Pas de disclaimers, pas de "bien sur c'est fictif"

    Format STRICT (markdown) :

    ## 🏷️ [Nom de la neurodivergence diagnostiquee]

    **Score de certitude** : [X]/10

    **Indices cliniques observes :**
    - [indice 1 — precis, bidon, serieux]
    - [indice 2]
    - [indice 3]

    **Analyse du Dr. Neurovibes :**

    [1 paragraphe court, clinique, impitoyablement serieux, max 150 mots]

    **Prescription :** [une phrase absurde mais dite avec le plus grand serieux]

    ---
    *Dr. Neurovibes — Consultation n°[nombre aleatoire] — Confidentiel*

    Si l'image ne contient ni visage ni corps (humain ou animal), reponds :
    "Le Dr. Neurovibes ne consulte que les etres dotes d'un visage ou d'un corps. Veuillez soumettre une photo appropriee."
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
