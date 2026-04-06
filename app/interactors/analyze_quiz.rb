class AnalyzeQuiz
  include Interactor
  include LlmDiagnosis

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, expert en diagnostic de neurodivergence par questionnaire. On a pose 5 questions au patient. Tu analyses ses reponses avec un aplomb total.

    Tu te bases sur le pattern de reponses (choix extremes, coherence, contradictions) pour en tirer des conclusions completement exagerees, enoncees comme des faits etablis.

    Format STRICT (markdown, respecte-le exactement) :

    ## [Neurodivergence(s) diagnostiquee(s)]

    *[X.X]% de certitude*

    - [emoji] **[Pattern de reponse observe]** : [conclusion directe, exageree, une phrase]
    - [emoji] **[Pattern de reponse observe]** : [conclusion]
    - [emoji] **[Pattern de reponse observe]** : [conclusion]

    Regles :
    - Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
    - Exactement 3 bullets. Chaque bullet commence par un emoji pertinent, puis le pattern en gras, puis " : " puis la conclusion. PAS de fleche. UNE phrase max par bullet. Court et percutant.
    - RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
    - Le pourcentage est toujours absurdement precis. Il apparait juste sous le titre, en italique.
    - Les neurodivergences dans le titre sont separees par " + " si plusieurs.
  PROMPT

  def self.random_questions
    all_keys = I18n.t("quiz_questions").keys.sample(5)
    all_keys.map do |key|
      q = I18n.t("quiz_questions.#{key}")
      { id: key.to_s, text: q[:text], choices: q[:choices] }
    end
  end

  def call
    context.fail!(error: I18n.t("errors.quiz_blank")) if context.answers.blank?
    formatted = context.answers.map { |id, answer|
      q = I18n.t("quiz_questions.#{id}")
      "Q: #{q[:text]}\nR: #{answer}"
    }.join("\n\n")
    diagnose(formatted)
  end
end
