# New Diagnostic Modes Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add 2 new diagnostic modes (message, quiz) with tab navigation on the landing page, while keeping the existing photo mode. Voice mode dropped (Web Speech API too unreliable).

**Architecture:** Single `AnalysesController` with a `mode` param routing to dedicated interactors per mode (`AnalyzePhoto`, `AnalyzeMessage`, `AnalyzeVoice`, `AnalyzeQuiz`). Tabs on the landing page via Stimulus controller. Voice uses browser SpeechRecognition API for transcription. Quiz is fully client-side (Stimulus) until final submission.

**Tech Stack:** Rails 8.1, Stimulus, Web Speech API, RSpec

---

## File Structure

### Created
- `app/interactors/analyze_message.rb` — text analysis interactor
- `app/interactors/analyze_voice.rb` — voice transcript analysis interactor
- `app/interactors/analyze_quiz.rb` — quiz answers analysis interactor
- `app/javascript/controllers/tabs_controller.js` — tab navigation
- `app/javascript/controllers/voice_controller.js` — SpeechRecognition + recording UI
- `app/javascript/controllers/quiz_controller.js` — multi-step quiz flow
- `app/views/analyses/_tab_photo.html.erb` — photo tab content
- `app/views/analyses/_tab_message.html.erb` — message tab content
- `app/views/analyses/_tab_voice.html.erb` — voice tab content
- `app/views/analyses/_tab_quiz.html.erb` — quiz tab content
- `spec/interactors/analyze_message_spec.rb` — message interactor tests
- `spec/interactors/analyze_voice_spec.rb` — voice interactor tests
- `spec/interactors/analyze_quiz_spec.rb` — quiz interactor tests

### Modified
- `app/controllers/analyses_controller.rb` — route to correct interactor per mode
- `app/views/analyses/new.html.erb` — tabs + partials
- `app/views/analyses/create.html.erb` — adapt for all modes (no photo_data_url for non-photo)
- `app/assets/stylesheets/application.css` — tab styles
- `spec/requests/analyses_spec.rb` — tests for all modes

---

### Task 1: Create tab navigation Stimulus controller + CSS

**Files:**
- Create: `app/javascript/controllers/tabs_controller.js`
- Modify: `app/assets/stylesheets/application.css`

- [ ] **Step 1: Create the tabs controller**

Create `app/javascript/controllers/tabs_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["btn", "panel"]
  static values = { active: { type: String, default: "photo" } }

  connect() {
    this.show(this.activeValue)
  }

  switch(event) {
    this.show(event.currentTarget.dataset.tab)
  }

  show(tab) {
    this.activeValue = tab

    this.btnTargets.forEach(btn => {
      const isActive = btn.dataset.tab === tab
      btn.classList.toggle("tab-active", isActive)
      btn.classList.toggle("tab-inactive", !isActive)
    })

    this.panelTargets.forEach(panel => {
      panel.classList.toggle("hidden", panel.dataset.tab !== tab)
    })
  }
}
```

- [ ] **Step 2: Add tab CSS**

Append to `app/assets/stylesheets/application.css`:

```css
/* === Tabs === */
.tab-bar {
  display: flex;
  gap: 0.25rem;
  background: rgba(255, 255, 255, 0.04);
  border-radius: 9999px;
  padding: 0.25rem;
  margin-bottom: 1.5rem;
}

.tab-bar button {
  flex: 1;
  padding: 0.5rem 0.25rem;
  border-radius: 9999px;
  font-size: 0.75rem;
  font-weight: 500;
  transition: all 0.2s ease;
  border: none;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 0.25rem;
}

.tab-active {
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  color: white;
  box-shadow: 0 2px 8px rgba(99, 102, 241, 0.3);
}

.tab-inactive {
  background: transparent;
  color: #9ca3af;
}

.tab-inactive:hover {
  color: #c7d2fe;
  background: rgba(255, 255, 255, 0.04);
}
```

- [ ] **Step 3: Commit**

```bash
git add app/javascript/controllers/tabs_controller.js app/assets/stylesheets/application.css
git commit -m "feat: add tab navigation controller and styles"
```

---

### Task 2: Create AnalyzeMessage interactor

**Files:**
- Create: `app/interactors/analyze_message.rb`
- Create: `spec/interactors/analyze_message_spec.rb`

- [ ] **Step 1: Write the test**

Create `spec/interactors/analyze_message_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe AnalyzeMessage do
  subject(:result) { described_class.call(message: message) }

  let(:message) { "Salut !!! Bon alors j'ai 47 onglets ouverts et je viens de passer 3h sur Wikipedia" }
  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "## TDAH\n\n- test") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("## TDAH\n\n- test")
  end

  it "sends the message to the LLM" do
    result

    expect(mock_chat).to have_received(:ask).with(message)
  end

  it "passes a system prompt about text analysis" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("style d'ecriture")
    )
  end

  context "when message is blank" do
    let(:message) { "" }

    it "fails with an error" do
      expect(result).to be_failure
      expect(result.error).to eq("Veuillez saisir un message.")
    end
  end
end
```

- [ ] **Step 2: Run test, verify it fails**

Run: `bundle exec rspec spec/interactors/analyze_message_spec.rb`

- [ ] **Step 3: Create the interactor**

Create `app/interactors/analyze_message.rb`:

```ruby
class AnalyzeMessage
  include Interactor

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, expert en diagnostic de neurodivergence par analyse textuelle. Tu analyses le style d'ecriture d'un message et tu poses un diagnostic avec un aplomb total.

    Tu te bases sur des elements reels du texte (longueur des phrases, ponctuation, digressions, structure, vocabulaire, emojis, parentheses dans les parentheses) pour en tirer des conclusions completement exagerees, enoncees comme des faits etablis.

    Format STRICT (markdown, respecte-le exactement) :

    ## [Neurodivergence(s) diagnostiquee(s)]

    - [emoji] **[Element textuel observe]** : [conclusion directe, exageree, une phrase]
    - [emoji] **[Element textuel observe]** : [conclusion]
    - [emoji] **[Element textuel observe]** : [conclusion]

    **[X.X]% de certitude**

    Regles :
    - Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
    - Exactement 3 bullets. Chaque bullet commence par un emoji pertinent, puis l'element textuel en gras, puis " : " puis la conclusion. PAS de fleche. UNE phrase max par bullet. Court et percutant.
    - RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
    - Le pourcentage est toujours absurdement precis (genre 94.7%, 87.2%, 91.3%). Il apparait EN DERNIER, en gras.
    - Les neurodivergences dans le titre sont separees par " + " si plusieurs.
  PROMPT

  def call
    if context.message.blank?
      context.fail!(error: "Veuillez saisir un message.")
    end

    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask(context.message)
    context.diagnosis = response.content
  rescue Interactor::Failure
    raise
  rescue Faraday::TimeoutError
    context.fail!(error: "Le Dr. Neurovibes est deborde. Reessayez dans quelques instants.")
  rescue StandardError => e
    Rails.logger.error("AnalyzeMessage error: #{e.class} - #{e.message}")
    context.fail!(error: "Erreur lors de l'analyse. Veuillez reessayer.")
  end
end
```

- [ ] **Step 4: Run tests, verify they pass**

Run: `bundle exec rspec spec/interactors/analyze_message_spec.rb`
Expected: 4 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/interactors/analyze_message.rb spec/interactors/analyze_message_spec.rb
git commit -m "feat: add AnalyzeMessage interactor for text-based diagnosis"
```

---

### Task 3: Create AnalyzeVoice interactor

**Files:**
- Create: `app/interactors/analyze_voice.rb`
- Create: `spec/interactors/analyze_voice_spec.rb`

- [ ] **Step 1: Write the test**

Create `spec/interactors/analyze_voice_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe AnalyzeVoice do
  subject(:result) { described_class.call(question: question, transcript: transcript) }

  let(:question) { "Decrivez votre matin ideal" }
  let(:transcript) { "Bon alors euh mon matin ideal c'est genre euh me lever tranquille" }
  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "## TDAH\n\n- test") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("## TDAH\n\n- test")
  end

  it "sends both the question and transcript to the LLM" do
    result

    expect(mock_chat).to have_received(:ask).with(
      a_string_including(question).and(including(transcript))
    )
  end

  it "passes a system prompt about vocal analysis" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("reponse orale")
    )
  end

  context "when transcript is blank" do
    let(:transcript) { "" }

    it "fails with an error" do
      expect(result).to be_failure
      expect(result.error).to eq("Aucune reponse vocale detectee.")
    end
  end
end
```

- [ ] **Step 2: Run test, verify it fails**

Run: `bundle exec rspec spec/interactors/analyze_voice_spec.rb`

- [ ] **Step 3: Create the interactor**

Create `app/interactors/analyze_voice.rb`:

```ruby
class AnalyzeVoice
  include Interactor

  QUESTIONS = [
    "Decrivez votre matin ideal en 30 secondes.",
    "Racontez la derniere fois que vous avez ete en retard.",
    "Expliquez-moi pourquoi les chats sont superieurs aux chiens. Ou l'inverse.",
    "Decrivez votre bureau ou espace de travail en ce moment.",
    "Quelle est la derniere chose que vous avez googlée a 3h du matin ?",
    "Racontez votre derniere tentative de rangement.",
    "Comment expliquez-vous votre metier a un enfant de 5 ans ?",
    "Decrivez ce que vous faites quand vous devriez dormir."
  ].freeze

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, expert en diagnostic de neurodivergence par analyse de reponse orale. On a pose une question au patient et il a repondu a voix haute. Tu analyses la transcription de sa reponse.

    Tu te bases sur des elements reels de la reponse (hesitations, digressions, structure du discours, coq-a-l'ane, niveau de detail, tangentes, auto-corrections) pour en tirer des conclusions completement exagerees, enoncees comme des faits etablis.

    Format STRICT (markdown, respecte-le exactement) :

    ## [Neurodivergence(s) diagnostiquee(s)]

    - [emoji] **[Element vocal observe]** : [conclusion directe, exageree, une phrase]
    - [emoji] **[Element vocal observe]** : [conclusion]
    - [emoji] **[Element vocal observe]** : [conclusion]

    **[X.X]% de certitude**

    Regles :
    - Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
    - Exactement 3 bullets. Chaque bullet commence par un emoji pertinent, puis l'element en gras, puis " : " puis la conclusion. PAS de fleche. UNE phrase max par bullet. Court et percutant.
    - RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
    - Le pourcentage est toujours absurdement precis. Il apparait EN DERNIER, en gras.
    - Les neurodivergences dans le titre sont separees par " + " si plusieurs.
  PROMPT

  def call
    if context.transcript.blank?
      context.fail!(error: "Aucune reponse vocale detectee.")
    end

    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask("Question posee : #{context.question}\n\nReponse du patient : #{context.transcript}")
    context.diagnosis = response.content
  rescue Interactor::Failure
    raise
  rescue Faraday::TimeoutError
    context.fail!(error: "Le Dr. Neurovibes est deborde. Reessayez dans quelques instants.")
  rescue StandardError => e
    Rails.logger.error("AnalyzeVoice error: #{e.class} - #{e.message}")
    context.fail!(error: "Erreur lors de l'analyse. Veuillez reessayer.")
  end
end
```

- [ ] **Step 4: Run tests, verify they pass**

Run: `bundle exec rspec spec/interactors/analyze_voice_spec.rb`
Expected: 4 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/interactors/analyze_voice.rb spec/interactors/analyze_voice_spec.rb
git commit -m "feat: add AnalyzeVoice interactor for vocal diagnosis"
```

---

### Task 4: Create AnalyzeQuiz interactor

**Files:**
- Create: `app/interactors/analyze_quiz.rb`
- Create: `spec/interactors/analyze_quiz_spec.rb`

- [ ] **Step 1: Write the test**

Create `spec/interactors/analyze_quiz_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe AnalyzeQuiz do
  subject(:result) { described_class.call(answers: answers) }

  let(:answers) do
    {
      "q1" => "Je commence 12 projets en meme temps",
      "q2" => "Les etiquettes de vetements me rendent fou",
      "q3" => "Je peux parler de dinosaures pendant 4 heures",
      "q4" => "Je compte sur mes doigts",
      "q5" => "Je relis mes mails 7 fois avant d'envoyer"
    }
  end

  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "## TDAH + HPI\n\n- test") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("## TDAH + HPI\n\n- test")
  end

  it "sends formatted answers to the LLM" do
    result

    expect(mock_chat).to have_received(:ask).with(
      a_string_including("12 projets")
    )
  end

  it "passes a system prompt about quiz analysis" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("questionnaire")
    )
  end

  context "when answers are blank" do
    let(:answers) { {} }

    it "fails with an error" do
      expect(result).to be_failure
      expect(result.error).to eq("Veuillez repondre au questionnaire.")
    end
  end
end
```

- [ ] **Step 2: Run test, verify it fails**

Run: `bundle exec rspec spec/interactors/analyze_quiz_spec.rb`

- [ ] **Step 3: Create the interactor**

Create `app/interactors/analyze_quiz.rb`:

```ruby
class AnalyzeQuiz
  include Interactor

  QUESTIONS = [
    { id: "q1", text: "Combien de projets avez-vous en cours en ce moment ?", choices: [
      "Un seul, je suis methodique",
      "2-3, c'est gerable",
      "J'ai arrete de compter",
      "Je commence 12 projets en meme temps"
    ]},
    { id: "q2", text: "Comment reagissez-vous aux etiquettes de vetements ?", choices: [
      "Je ne les remarque pas",
      "Ca me gene un peu",
      "Je les decoupe systematiquement",
      "Les etiquettes de vetements me rendent fou"
    ]},
    { id: "q3", text: "Quelqu'un vous parle de son sujet prefere. Vous :", choices: [
      "Ecoutez poliment",
      "Posez des questions par politesse",
      "Rebondissez sur 3 sujets differents",
      "Je peux parler de dinosaures pendant 4 heures"
    ]},
    { id: "q4", text: "Comment faites-vous du calcul mental ?", choices: [
      "Facilement, dans ma tete",
      "Avec un effort raisonnable",
      "Je compte sur mes doigts",
      "Je sors la calculatrice pour 7+8"
    ]},
    { id: "q5", text: "Avant d'envoyer un message important, vous :", choices: [
      "L'envoyez direct sans relire",
      "Relisez une fois rapidement",
      "Relisez 3 fois et changez 2 mots",
      "Je relis mes mails 7 fois avant d'envoyer"
    ]}
  ].freeze

  SYSTEM_PROMPT = <<~PROMPT
    Tu es le Dr. Neurovibes, expert en diagnostic de neurodivergence par questionnaire. On a pose 5 questions au patient. Tu analyses ses reponses avec un aplomb total.

    Tu te bases sur le pattern de reponses (choix extremes, coherence, contradictions) pour en tirer des conclusions completement exagerees, enoncees comme des faits etablis.

    Format STRICT (markdown, respecte-le exactement) :

    ## [Neurodivergence(s) diagnostiquee(s)]

    - [emoji] **[Pattern de reponse observe]** : [conclusion directe, exageree, une phrase]
    - [emoji] **[Pattern de reponse observe]** : [conclusion]
    - [emoji] **[Pattern de reponse observe]** : [conclusion]

    **[X.X]% de certitude**

    Regles :
    - Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
    - Exactement 3 bullets. Chaque bullet commence par un emoji pertinent, puis le pattern en gras, puis " : " puis la conclusion. PAS de fleche. UNE phrase max par bullet. Court et percutant.
    - RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
    - Le pourcentage est toujours absurdement precis. Il apparait EN DERNIER, en gras.
    - Les neurodivergences dans le titre sont separees par " + " si plusieurs.
  PROMPT

  def call
    if context.answers.blank?
      context.fail!(error: "Veuillez repondre au questionnaire.")
    end

    formatted = QUESTIONS.map { |q|
      answer = context.answers[q[:id]]
      "Q: #{q[:text]}\nR: #{answer}"
    }.join("\n\n")

    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask(formatted)
    context.diagnosis = response.content
  rescue Interactor::Failure
    raise
  rescue Faraday::TimeoutError
    context.fail!(error: "Le Dr. Neurovibes est deborde. Reessayez dans quelques instants.")
  rescue StandardError => e
    Rails.logger.error("AnalyzeQuiz error: #{e.class} - #{e.message}")
    context.fail!(error: "Erreur lors de l'analyse. Veuillez reessayer.")
  end
end
```

- [ ] **Step 4: Run tests, verify they pass**

Run: `bundle exec rspec spec/interactors/analyze_quiz_spec.rb`
Expected: 4 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/interactors/analyze_quiz.rb spec/interactors/analyze_quiz_spec.rb
git commit -m "feat: add AnalyzeQuiz interactor for quiz-based diagnosis"
```

---

### Task 5: Update controller to handle all modes

**Files:**
- Modify: `app/controllers/analyses_controller.rb`
- Modify: `spec/requests/analyses_spec.rb`

- [ ] **Step 1: Write the tests**

Add to `spec/requests/analyses_spec.rb`, inside `describe "POST /analyses"`:

```ruby
context "with mode=message" do
  let(:params) { { mode: "message", message: "J'ai 47 onglets ouverts" } }
  let(:interactor_result) { double(success?: true, diagnosis: "## TDAH") }

  before do
    allow(AnalyzeMessage).to receive(:call).and_return(interactor_result)
  end

  it "calls AnalyzeMessage and renders the result" do
    make_request

    expect(response).to have_http_status(:ok)
    expect(AnalyzeMessage).to have_received(:call).with(message: "J'ai 47 onglets ouverts")
  end
end

context "with mode=voice" do
  let(:params) { { mode: "voice", question: "Decrivez votre matin", transcript: "Euh bon alors" } }
  let(:interactor_result) { double(success?: true, diagnosis: "## TDAH") }

  before do
    allow(AnalyzeVoice).to receive(:call).and_return(interactor_result)
  end

  it "calls AnalyzeVoice and renders the result" do
    make_request

    expect(response).to have_http_status(:ok)
    expect(AnalyzeVoice).to have_received(:call).with(question: "Decrivez votre matin", transcript: "Euh bon alors")
  end
end

context "with mode=quiz" do
  let(:params) { { mode: "quiz", answers: { "q1" => "J'ai arrete de compter" } } }
  let(:interactor_result) { double(success?: true, diagnosis: "## TDAH") }

  before do
    allow(AnalyzeQuiz).to receive(:call).and_return(interactor_result)
  end

  it "calls AnalyzeQuiz and renders the result" do
    make_request

    expect(response).to have_http_status(:ok)
    expect(AnalyzeQuiz).to have_received(:call).with(answers: { "q1" => "J'ai arrete de compter" })
  end
end
```

- [ ] **Step 2: Run tests, verify they fail**

Run: `bundle exec rspec spec/requests/analyses_spec.rb`

- [ ] **Step 3: Update the controller**

Replace `app/controllers/analyses_controller.rb`:

```ruby
class AnalysesController < ApplicationController
  rate_limit to: 5, within: 1.minute, only: :create

  def new
  end

  def create
    result = case params[:mode]
    when "message"
      AnalyzeMessage.call(message: params[:message])
    when "voice"
      AnalyzeVoice.call(question: params[:question], transcript: params[:transcript])
    when "quiz"
      AnalyzeQuiz.call(answers: params[:answers]&.to_unsafe_h || {})
    else
      if params[:photo].blank?
        @error = "Veuillez selectionner une photo."
        return render :new, status: :unprocessable_entity
      end
      @photo_data_url = photo_to_data_url(params[:photo])
      AnalyzePhoto.call(photo: params[:photo])
    end

    if result.success?
      @diagnosis = result.diagnosis
    else
      @error = result.error
      render :new, status: :unprocessable_entity
    end
  end

  private

  def photo_to_data_url(photo)
    if %w[image/jpeg image/png image/gif image/webp].include?(photo.content_type)
      data = Base64.strict_encode64(photo.read)
      photo.rewind
      "data:#{photo.content_type};base64,#{data}"
    else
      converted = ImageProcessing::Vips.source(photo.tempfile.path).convert("jpeg").call
      data = Base64.strict_encode64(File.read(converted.path))
      "data:image/jpeg;base64,#{data}"
    end
  end
end
```

- [ ] **Step 4: Run tests, verify they pass**

Run: `bundle exec rspec spec/requests/analyses_spec.rb`

- [ ] **Step 5: Commit**

```bash
git add app/controllers/analyses_controller.rb spec/requests/analyses_spec.rb
git commit -m "feat: route analyses#create to per-mode interactors"
```

---

### Task 6: Create view partials for each tab

**Files:**
- Create: `app/views/analyses/_tab_photo.html.erb`
- Create: `app/views/analyses/_tab_message.html.erb`
- Create: `app/views/analyses/_tab_voice.html.erb`
- Create: `app/views/analyses/_tab_quiz.html.erb`

- [ ] **Step 1: Create photo tab partial**

Create `app/views/analyses/_tab_photo.html.erb`:

```erb
<div data-controller="image-compress">
  <div id="upload-form" data-image-compress-target="uploadForm">
    <%= form_with url: analyses_path, method: :post, multipart: true,
        data: { turbo_frame: "analysis", image_compress_target: "form" } do %>
      <label for="photo" class="cta-button">
        <span class="cta-icon">📸</span>
        Scanner un patient
      </label>
      <input type="file" name="photo" id="photo" accept="image/*" capture="environment"
             class="hidden"
             data-image-compress-target="input"
             data-action="change->image-compress#compress">
    <% end %>
  </div>

  <div id="loading-screen" style="display: none;" data-controller="loading" data-image-compress-target="loadingScreen">
    <div class="flex flex-col items-center gap-4">
      <div class="loading-brain" data-loading-target="emoji">🧠</div>
      <div class="loading-dots">
        <span></span><span></span><span></span>
      </div>
      <p class="text-sm text-gray-400 loading-message" data-loading-target="message">Calibrage du neurodivergentometre...</p>
      <div class="loading-progress-bar">
        <div class="loading-progress-fill"></div>
      </div>
    </div>
  </div>
</div>
```

- [ ] **Step 2: Create message tab partial**

Create `app/views/analyses/_tab_message.html.erb`:

```erb
<%= form_with url: analyses_path, method: :post,
    data: { turbo_frame: "analysis" } do %>
  <input type="hidden" name="mode" value="message">
  <textarea name="message" rows="5" placeholder="Collez un message, un email, un texte que vous avez ecrit..."
            class="w-full rounded-xl bg-white/5 border border-white/10 text-gray-200 text-sm p-4 mb-4 placeholder-gray-500 focus:outline-none focus:border-indigo-500 focus:ring-1 focus:ring-indigo-500 resize-none"></textarea>
  <button type="submit" class="cta-button w-full">
    <span class="cta-icon">💬</span>
    Analyser le message
  </button>
<% end %>
```

- [ ] **Step 3: Create voice tab partial**

Create `app/views/analyses/_tab_voice.html.erb`:

```erb
<div data-controller="voice">
  <div class="text-center mb-4">
    <p class="text-indigo-300 text-sm font-medium mb-1">Le Dr. Neurovibes vous demande :</p>
    <p class="text-gray-200 text-base italic" data-voice-target="question"><%= AnalyzeVoice::QUESTIONS.sample %></p>
  </div>

  <%= form_with url: analyses_path, method: :post,
      data: { turbo_frame: "analysis", voice_target: "form" } do %>
    <input type="hidden" name="mode" value="voice">
    <input type="hidden" name="question" data-voice-target="questionInput" value="">
    <input type="hidden" name="transcript" data-voice-target="transcript" value="">

    <div class="flex flex-col items-center gap-3">
      <button type="button" class="cta-button w-full" data-action="click->voice#toggle" data-voice-target="recordBtn">
        <span class="cta-icon">🎙</span>
        Commencer a parler
      </button>
      <p class="text-gray-500 text-xs" data-voice-target="status">Appuyez pour enregistrer votre reponse</p>
    </div>
  <% end %>
</div>
```

- [ ] **Step 4: Create quiz tab partial**

Create `app/views/analyses/_tab_quiz.html.erb`:

```erb
<div data-controller="quiz">
  <%= form_with url: analyses_path, method: :post,
      data: { turbo_frame: "analysis", quiz_target: "form" } do %>
    <input type="hidden" name="mode" value="quiz">

    <% AnalyzeQuiz::QUESTIONS.each_with_index do |q, i| %>
      <div class="quiz-step" data-quiz-target="step" data-index="<%= i %>" <%= "style=display:none" unless i == 0 %>>
        <p class="text-gray-400 text-xs mb-2">Question <%= i + 1 %>/<%= AnalyzeQuiz::QUESTIONS.length %></p>
        <p class="text-gray-200 text-sm font-medium mb-4"><%= q[:text] %></p>
        <div class="flex flex-col gap-2">
          <% q[:choices].each do |choice| %>
            <button type="button"
                    class="quiz-choice text-left text-sm px-4 py-3 rounded-xl border border-white/10 text-gray-300 hover:border-indigo-500 hover:text-white transition-all"
                    data-action="click->quiz#choose"
                    data-quiz-id-param="<%= q[:id] %>"
                    data-quiz-value-param="<%= choice %>">
              <%= choice %>
            </button>
          <% end %>
        </div>
      </div>
    <% end %>
  <% end %>
</div>
```

- [ ] **Step 5: Commit**

```bash
git add app/views/analyses/_tab_photo.html.erb app/views/analyses/_tab_message.html.erb app/views/analyses/_tab_voice.html.erb app/views/analyses/_tab_quiz.html.erb
git commit -m "feat: add view partials for all diagnostic mode tabs"
```

---

### Task 7: Create voice Stimulus controller

**Files:**
- Create: `app/javascript/controllers/voice_controller.js`

- [ ] **Step 1: Create the controller**

Create `app/javascript/controllers/voice_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["question", "questionInput", "transcript", "form", "recordBtn", "status"]

  connect() {
    this.recording = false
    this.questionInputTarget.value = this.questionTarget.textContent.trim()

    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition
    if (!SpeechRecognition) {
      this.statusTarget.textContent = "Reconnaissance vocale non supportee par votre navigateur"
      this.recordBtnTarget.disabled = true
      return
    }

    this.recognition = new SpeechRecognition()
    this.recognition.lang = "fr-FR"
    this.recognition.continuous = true
    this.recognition.interimResults = true

    this.recognition.onresult = (event) => {
      const text = Array.from(event.results)
        .map(r => r[0].transcript)
        .join("")
      this.transcriptTarget.value = text
      this.statusTarget.textContent = text || "Ecoute en cours..."
      this.statusTarget.classList.remove("text-gray-500")
      this.statusTarget.classList.add("text-gray-300")
    }

    this.recognition.onend = () => {
      if (this.recording) {
        this.stop()
      }
    }

    this.recognition.onerror = (event) => {
      console.error("[voice] error:", event.error)
      this.stop()
      this.statusTarget.textContent = "Erreur de reconnaissance vocale. Reessayez."
    }
  }

  toggle() {
    this.recording ? this.stop() : this.start()
  }

  start() {
    this.recording = true
    this.recognition.start()
    this.recordBtnTarget.innerHTML = '<span class="cta-icon">⏹</span> Arreter et analyser'
    this.recordBtnTarget.classList.add("recording")
    this.statusTarget.textContent = "Ecoute en cours..."
  }

  stop() {
    this.recording = false
    this.recognition.stop()
    this.recordBtnTarget.innerHTML = '<span class="cta-icon">🎙</span> Commencer a parler'
    this.recordBtnTarget.classList.remove("recording")

    if (this.transcriptTarget.value.trim()) {
      this.formTarget.requestSubmit()
    } else {
      this.statusTarget.textContent = "Aucune parole detectee. Reessayez."
    }
  }

  disconnect() {
    if (this.recognition && this.recording) {
      this.recognition.stop()
    }
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add app/javascript/controllers/voice_controller.js
git commit -m "feat: add voice Stimulus controller with SpeechRecognition"
```

---

### Task 8: Create quiz Stimulus controller

**Files:**
- Create: `app/javascript/controllers/quiz_controller.js`

- [ ] **Step 1: Create the controller**

Create `app/javascript/controllers/quiz_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["step", "form"]

  connect() {
    this.currentStep = 0
    this.answers = {}
  }

  choose(event) {
    const { idParam, valueParam } = event.params
    this.answers[idParam] = valueParam

    // Highlight selected choice
    const step = this.stepTargets[this.currentStep]
    step.querySelectorAll(".quiz-choice").forEach(btn => {
      btn.classList.remove("border-indigo-500", "text-white", "bg-indigo-500/10")
    })
    event.currentTarget.classList.add("border-indigo-500", "text-white", "bg-indigo-500/10")

    // Advance after brief delay
    setTimeout(() => this.advance(), 300)
  }

  advance() {
    this.currentStep++

    if (this.currentStep >= this.stepTargets.length) {
      this.submit()
      return
    }

    this.stepTargets.forEach((step, i) => {
      step.style.display = i === this.currentStep ? "" : "none"
    })
  }

  submit() {
    // Add hidden inputs for all answers
    Object.entries(this.answers).forEach(([id, value]) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = `answers[${id}]`
      input.value = value
      this.formTarget.appendChild(input)
    })

    // Hide quiz, show loading
    this.stepTargets.forEach(s => s.style.display = "none")
    const loading = document.createElement("div")
    loading.innerHTML = `
      <div class="flex flex-col items-center gap-4">
        <div class="loading-brain">🧠</div>
        <div class="loading-dots"><span></span><span></span><span></span></div>
        <p class="text-sm text-gray-400">Le Dr. Neurovibes analyse vos reponses...</p>
        <div class="loading-progress-bar"><div class="loading-progress-fill"></div></div>
      </div>
    `
    this.formTarget.appendChild(loading)

    this.formTarget.requestSubmit()
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add app/javascript/controllers/quiz_controller.js
git commit -m "feat: add quiz Stimulus controller with multi-step flow"
```

---

### Task 9: Rewrite new.html.erb with tabs and partials

**Files:**
- Modify: `app/views/analyses/new.html.erb`

- [ ] **Step 1: Replace the entire view**

Replace `app/views/analyses/new.html.erb`:

```erb
<div class="text-center fade-in-up">
  <div class="mb-6">
    <h1 class="gradient-text text-4xl font-extrabold tracking-tight mb-3">Neurodivergentometre</h1>
    <p class="text-gray-400 text-sm tracking-wide">Cabinet du Dr. Neurovibes</p>
    <p class="text-gray-500 text-xs mt-1"><%= random_subtitle %></p>
  </div>

  <%= turbo_frame_tag :analysis do %>
    <div class="glass-card p-8 rounded-2xl mb-6" data-controller="tabs">
      <div class="text-5xl mb-4 float-animation" data-controller="brain" data-action="click->brain#click">🧠</div>
      <p class="text-gray-500 text-xs mb-4"><%= random_patient_count %> patients diagnostiques</p>

      <div class="tab-bar">
        <button type="button" data-tab="photo" data-tabs-target="btn" data-action="click->tabs#switch" class="tab-active">📸 Photo</button>
        <button type="button" data-tab="message" data-tabs-target="btn" data-action="click->tabs#switch" class="tab-inactive">💬 Message</button>
        <button type="button" data-tab="voice" data-tabs-target="btn" data-action="click->tabs#switch" class="tab-inactive">🎙 Vocal</button>
        <button type="button" data-tab="quiz" data-tabs-target="btn" data-action="click->tabs#switch" class="tab-inactive">🧩 Quiz</button>
      </div>

      <% if @error %>
        <div class="mb-4 border-l-4 border-red-400 bg-red-50/10 backdrop-blur-sm p-4 rounded-r-lg">
          <p class="text-sm text-red-300"><%= @error %></p>
        </div>
      <% end %>

      <div data-tab="photo" data-tabs-target="panel">
        <%= render "tab_photo" %>
      </div>
      <div data-tab="message" data-tabs-target="panel" class="hidden">
        <%= render "tab_message" %>
      </div>
      <div data-tab="voice" data-tabs-target="panel" class="hidden">
        <%= render "tab_voice" %>
      </div>
      <div data-tab="quiz" data-tabs-target="panel" class="hidden">
        <%= render "tab_quiz" %>
      </div>
    </div>

    <p class="text-gray-600 text-xs"><%= random_disclaimer %></p>
  <% end %>
</div>
```

- [ ] **Step 2: Update create.html.erb for non-photo modes**

In `app/views/analyses/create.html.erb`, the `@photo_data_url` block already has a `if @photo_data_url` guard, so non-photo modes will just skip the image — no change needed.

- [ ] **Step 3: Run tests**

Run: `bundle exec rspec`
Expected: all pass

- [ ] **Step 4: Commit**

```bash
git add app/views/analyses/new.html.erb
git commit -m "feat: rewrite landing page with tab navigation for all diagnostic modes"
```

---

### Task 10: Add recording CSS + quiz choice styles

**Files:**
- Modify: `app/assets/stylesheets/application.css`

- [ ] **Step 1: Add styles**

Append to `app/assets/stylesheets/application.css`:

```css
/* === Voice recording === */
.recording {
  background: linear-gradient(135deg, #ef4444, #dc2626) !important;
  animation: recording-pulse 1.5s ease-in-out infinite;
}

@keyframes recording-pulse {
  0%, 100% { box-shadow: 0 4px 20px rgba(239, 68, 68, 0.4); }
  50% { box-shadow: 0 4px 30px rgba(239, 68, 68, 0.7); }
}

/* === Quiz === */
.quiz-choice {
  background: rgba(255, 255, 255, 0.02);
  cursor: pointer;
}

.quiz-choice:hover {
  background: rgba(99, 102, 241, 0.08);
}

.quiz-step {
  animation: fade-in-up 0.3s ease-out;
}
```

- [ ] **Step 2: Commit**

```bash
git add app/assets/stylesheets/application.css
git commit -m "feat: add recording pulse and quiz choice styles"
```

---

### Task 11: Run full test suite

**Files:** none (verification only)

- [ ] **Step 1: Run full test suite**

Run: `bundle exec rspec -v`
Expected: all pass (~27 examples)

- [ ] **Step 2: Run linter**

Run: `bundle exec rubocop -a`

- [ ] **Step 3: Final commit if needed**

```bash
git add -A && git commit -m "fix: rubocop auto-fixes"
```
