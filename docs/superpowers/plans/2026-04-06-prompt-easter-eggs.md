# Prompt + Easter Eggs Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Improve the Claude prompt for better diagnostic format and add 7 easter eggs to make the app more fun and engaging.

**Architecture:** Update the system prompt in the AnalyzePhoto interactor, adapt CSS to match new markdown format, add Rails helpers for server-side randomness, and Stimulus controllers for client-side interactivity (brain click, visit counter).

**Tech Stack:** Rails 8.1, RSpec, Stimulus, CSS animations, localStorage

---

## File Structure

### Modified
- `app/interactors/analyze_photo.rb` — new SYSTEM_PROMPT
- `app/helpers/application_helper.rb` — add `random_disclaimer`, `random_subtitle`, `random_patient_count` helpers
- `app/views/analyses/new.html.erb` — integrate easter eggs (disclaimers, compteur, sous-titres, brain controller, cursor)
- `app/views/analyses/create.html.erb` — hyperfocus message with visit counter controller
- `app/assets/stylesheets/application.css` — result-card for new format, title shake, brain spin, brain cursor
- `spec/interactors/analyze_photo_spec.rb` — update prompt assertions
- `spec/requests/analyses_spec.rb` — update body assertions for new view content

### Created
- `app/javascript/controllers/brain_controller.js` — spin + emoji swap on click
- `app/javascript/controllers/visit_counter_controller.js` — localStorage counter + hyperfocus message
- `spec/helpers/application_helper_spec.rb` — test helpers

### Deleted
- `app/javascript/controllers/hello_controller.js` — unused scaffold file

---

### Task 1: Update system prompt

**Files:**
- Modify: `app/interactors/analyze_photo.rb:6-31`
- Modify: `spec/interactors/analyze_photo_spec.rb:34-39`

- [ ] **Step 1: Update the test to assert new prompt content**

In `spec/interactors/analyze_photo_spec.rb`, replace the prompt assertion test:

```ruby
it "passes the system prompt with neurodivergence instructions" do
  result

  expect(mock_chat).to have_received(:with_instructions).with(
    a_string_including("Dr. Neurovibes").and(
      including("Sur le spectre de...")
    ).and(
      including("spectre autistique, TDAH, HPI, hypersensibilite, synesthesie")
    ).and(
      including("Exactement 3 bullets")
    ).and(
      including("EN DERNIER, en gras")
    )
  )
end
```

- [ ] **Step 2: Run test to verify it fails**

Run: `bundle exec rspec spec/interactors/analyze_photo_spec.rb:34 -v`
Expected: FAIL — current prompt doesn't contain "Dr. Neurovibes" or "Sur le spectre de..."

- [ ] **Step 3: Replace SYSTEM_PROMPT in interactor**

In `app/interactors/analyze_photo.rb`, replace the entire `SYSTEM_PROMPT` constant (lines 6-31):

```ruby
SYSTEM_PROMPT = <<~PROMPT
  Tu es le Dr. Neurovibes, une app de diagnostic de neurodivergence basee sur le physique. Tu analyses la photo et tu poses un diagnostic avec un aplomb total, comme si c'etait une evidence scientifique.

  Tu te bases sur des details physiques reels de la photo (vetements, posture, regard, cheveux, accessoires, expression) mais tu en tires des conclusions completement exagerees et raccourcies, enoncees comme des faits etablis. Ton ton est direct, affirmatif, sans nuance — comme une app qui a 100% confiance en elle.

  Format STRICT (markdown, respecte-le exactement) :

  ## [Neurodivergence(s) diagnostiquee(s)]

  [Une seule phrase commencant par "Sur le spectre de..." qui resume le diagnostic.]

  - [Detail physique observe] → [conclusion directe, exageree, une phrase]
  - [Detail physique observe] → [conclusion]
  - [Detail physique observe] → [conclusion]

  **[X.X]% de certitude**

  Regles :
  - Diagnostique 1 a 3 neurodivergences parmi : spectre autistique, TDAH, HPI, hypersensibilite, synesthesie.
  - La phrase de synthese commence TOUJOURS par "Sur le spectre de..." et resume les neurodivergences detectees de maniere humoristique.
  - Exactement 3 bullets. Chaque bullet commence par le detail physique observe, puis → puis la conclusion. UNE phrase max par bullet. Court et sec.
  - RIEN d'autre. Pas de paragraphe supplementaire, pas d'intro, pas de conclusion, pas de disclaimer, pas de signature.
  - Le pourcentage est toujours absurdement precis (genre 94.7%, 87.2%, 91.3%). Il apparait EN DERNIER, en gras.
  - Les neurodivergences dans le titre sont separees par " + " si plusieurs.

  Si l'image ne contient ni visage ni corps (humain ou animal), reponds juste :
  "Format non reconnu. Veuillez soumettre un etre vivant."
PROMPT
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `bundle exec rspec spec/interactors/analyze_photo_spec.rb -v`
Expected: 5 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/interactors/analyze_photo.rb spec/interactors/analyze_photo_spec.rb
git commit -m "feat: update system prompt with new format and neurodivergence list"
```

---

### Task 2: Adapt result-card CSS for new markdown format

**Files:**
- Modify: `app/assets/stylesheets/application.css:216-275`

- [ ] **Step 1: Replace result-card CSS**

In `app/assets/stylesheets/application.css`, replace the entire `/* Result card styling */` section (lines 216-275) with:

```css
/* Result card styling */
.result-card h2 {
  font-size: 1.5rem;
  font-weight: 800;
  line-height: 1.2;
  color: #e0e7ff;
  margin: 0 0 0.5rem 0;
}

.result-card > h2 + p {
  font-style: italic;
  color: #a5b4fc;
  font-size: 0.9375rem;
  margin: 0 0 1.25rem 0;
}

.result-card p {
  color: #c7d2fe;
}

.result-card > p:last-of-type strong {
  display: inline-block;
  background: linear-gradient(135deg, #6366f1, #8b5cf6);
  color: white;
  font-size: 1.5rem;
  font-weight: 700;
  padding: 0.375rem 1rem;
  border-radius: 9999px;
  margin: 1.25rem 0 0.25rem 0;
  box-shadow: 0 2px 12px rgba(99, 102, 241, 0.4);
}

.result-card ul {
  list-style: none;
  padding: 0;
  margin: 0 0 1rem 0;
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.result-card h2,
.result-card p,
.result-card ul {
  text-align: center;
}

.result-card ul li {
  position: relative;
  padding-left: 1.5rem;
  font-size: 0.9375rem;
  line-height: 1.5;
  color: #c7d2fe;
  text-align: left;
}

.result-card ul li::before {
  content: "→";
  position: absolute;
  left: 0;
  color: #818cf8;
  font-weight: 700;
}
```

- [ ] **Step 2: Verify visually**

Run: `bin/dev` and submit a photo to verify the new format renders correctly. The synthesis phrase should be italic/purple, bullets styled with arrows, and the percentage badge should appear at the bottom.

- [ ] **Step 3: Commit**

```bash
git add app/assets/stylesheets/application.css
git commit -m "feat: adapt result-card CSS for new prompt format"
```

---

### Task 3: Add helper methods for easter eggs

**Files:**
- Modify: `app/helpers/application_helper.rb`
- Create: `spec/helpers/application_helper_spec.rb`

- [ ] **Step 1: Write the failing tests**

Create `spec/helpers/application_helper_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe ApplicationHelper do
  describe "#random_disclaimer" do
    it "returns a string from the disclaimers pool" do
      disclaimers = [
        "*Precision scientifique de 0%. Aucun neurone n'a ete maltraite.",
        "*Approuve par 0 medecins sur 0.",
        "*Le Dr. Neurovibes a obtenu son diplome sur Wish.",
        "*Rembourse si votre neurodivergence disparait apres consultation.",
        "*Etude realisee sur un echantillon de 1 personne (le developpeur).",
        "*Aucune IA n'a ete blessee durant cette analyse. Juste un peu confuse.",
        "*Ce diagnostic a autant de valeur qu'un horoscope. Peut-etre moins."
      ]

      result = helper.random_disclaimer

      expect(disclaimers).to include(result)
    end
  end

  describe "#random_subtitle" do
    it "returns a string from the subtitles pool" do
      subtitles = [
        "Specialiste en neurodivergence faciale",
        "Diplomate en phrenologie numerique",
        "Neurologue auto-proclame depuis 2024",
        "Chercheur en vibes cerebrales",
        "Expert en diagnostic au doigt mouille"
      ]

      result = helper.random_subtitle

      expect(subtitles).to include(result)
    end
  end

  describe "#random_patient_count" do
    it "returns a formatted number between 100_000 and 999_999" do
      result = helper.random_patient_count

      expect(result).to match(/\A\d{3}\s\d{3}\z/)
    end
  end

  describe "#render_markdown" do
    it "returns empty string for blank text" do
      expect(helper.render_markdown(nil)).to eq("")
    end

    it "renders markdown to HTML" do
      result = helper.render_markdown("**bold**")

      expect(result).to include("<strong>bold</strong>")
    end
  end
end
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `bundle exec rspec spec/helpers/application_helper_spec.rb -v`
Expected: FAIL — `random_disclaimer`, `random_subtitle`, `random_patient_count` not defined

- [ ] **Step 3: Implement the helpers**

Replace `app/helpers/application_helper.rb`:

```ruby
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
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `bundle exec rspec spec/helpers/application_helper_spec.rb -v`
Expected: 4 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/helpers/application_helper.rb spec/helpers/application_helper_spec.rb
git commit -m "feat: add helper methods for easter eggs (disclaimers, subtitles, patient count)"
```

---

### Task 4: Add title shake and brain cursor CSS

**Files:**
- Modify: `app/assets/stylesheets/application.css`

- [ ] **Step 1: Add CSS for title shake and brain cursor**

Append the following at the end of `app/assets/stylesheets/application.css`:

```css
/* === Title shake on hover (TDAH clin d'oeil) === */
.gradient-text:hover {
  animation: text-shimmer 4s ease-in-out infinite, title-shake 0.4s ease-in-out infinite;
}

@keyframes title-shake {
  0%, 100% { transform: translate(0, 0); }
  25% { transform: translate(-1px, 1px); }
  50% { transform: translate(1px, -1px); }
  75% { transform: translate(-1px, -1px); }
}

/* === Brain cursor on glass card === */
.glass-card {
  cursor: url("data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' width='28' height='32' style='font-size:24px'><text y='24'>🧠</text></svg>") 14 16, auto;
}

/* === Brain spin on click === */
.brain-spin {
  animation: brain-full-spin 0.6s ease-in-out;
}

@keyframes brain-full-spin {
  0% { transform: rotate(0deg) scale(1); }
  50% { transform: rotate(180deg) scale(1.3); }
  100% { transform: rotate(360deg) scale(1); }
}
```

- [ ] **Step 2: Verify visually**

Run: `bin/dev` — hover over the title to see the shake, move cursor over the glass card to see the brain cursor.

- [ ] **Step 3: Commit**

```bash
git add app/assets/stylesheets/application.css
git commit -m "feat: add title shake hover and brain cursor CSS"
```

---

### Task 5: Create brain Stimulus controller

**Files:**
- Create: `app/javascript/controllers/brain_controller.js`

- [ ] **Step 1: Create the controller**

Create `app/javascript/controllers/brain_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

const EMOJIS = ["🧠", "🤯", "🫠", "🤪", "🧬"]

export default class extends Controller {
  click() {
    this.element.classList.remove("brain-spin")
    void this.element.offsetWidth
    this.element.classList.add("brain-spin")

    const currentEmoji = this.element.textContent.trim()
    const others = EMOJIS.filter(e => e !== currentEmoji)
    this.element.textContent = others[Math.floor(Math.random() * others.length)]
  }
}
```

- [ ] **Step 2: Verify it loads**

Run: `bin/dev`, open browser console, confirm no JS errors. The controller will be wired in Task 7.

- [ ] **Step 3: Commit**

```bash
git add app/javascript/controllers/brain_controller.js
git commit -m "feat: add brain Stimulus controller for click spin and emoji swap"
```

---

### Task 6: Create visit counter Stimulus controller

**Files:**
- Create: `app/javascript/controllers/visit_counter_controller.js`

- [ ] **Step 1: Create the controller**

Create `app/javascript/controllers/visit_counter_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "neurodivergentometre_count"

export default class extends Controller {
  static targets = ["message"]

  connect() {
    const count = this.increment()
    if (count >= 3) {
      this.messageTarget.classList.remove("hidden")
    }
  }

  increment() {
    const count = parseInt(localStorage.getItem(STORAGE_KEY) || "0", 10) + 1
    localStorage.setItem(STORAGE_KEY, count.toString())
    return count
  }
}
```

- [ ] **Step 2: Verify it loads**

Run: `bin/dev`, open browser console, confirm no JS errors. The controller will be wired in Task 8.

- [ ] **Step 3: Commit**

```bash
git add app/javascript/controllers/visit_counter_controller.js
git commit -m "feat: add visit counter Stimulus controller for hyperfocus easter egg"
```

---

### Task 7: Update new.html.erb with easter eggs

**Files:**
- Modify: `app/views/analyses/new.html.erb`

- [ ] **Step 1: Replace the entire view**

Replace `app/views/analyses/new.html.erb` with:

```erb
<div class="text-center fade-in-up">
  <div class="mb-6">
    <h1 class="gradient-text text-4xl font-extrabold tracking-tight mb-3">Neurodivergentometre</h1>
    <p class="text-gray-400 text-sm tracking-wide">Cabinet du Dr. Neurovibes</p>
    <p class="text-gray-500 text-xs mt-1"><%= random_subtitle %></p>
  </div>

  <div class="glass-card p-8 rounded-2xl mb-6">
    <div class="text-5xl mb-4 float-animation" data-controller="brain" data-action="click->brain#click">🧠</div>
    <p class="text-gray-300 text-sm mb-2 leading-relaxed">
      Soumettez une photo au scanner neurologique<br>
      du Dr. Neurovibes pour un diagnostic <span class="text-indigo-400 font-semibold">100% fiable*</span>
    </p>
    <p class="text-gray-500 text-xs mb-6"><%= random_patient_count %> patients diagnostiques</p>

    <%= turbo_frame_tag :analysis do %>
      <% if @error %>
        <div class="mb-4 border-l-4 border-red-400 bg-red-50/10 backdrop-blur-sm p-4 rounded-r-lg">
          <p class="text-sm text-red-300"><%= @error %></p>
        </div>
      <% end %>

      <div id="upload-form">
        <%= form_with url: analyses_path, method: :post, multipart: true,
            data: { turbo_frame: "analysis" } do %>
          <label for="photo" class="cta-button">
            <span class="cta-icon">📸</span>
            Scanner un patient
          </label>
          <input type="file" name="photo" id="photo" accept="image/*" capture="environment"
                 class="hidden"
                 onchange="document.getElementById('upload-form').style.display='none'; document.getElementById('loading-screen').style.display='block'; this.form.requestSubmit()">
        <% end %>
      </div>

      <div id="loading-screen" style="display: none;" data-controller="loading">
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
    <% end %>
  </div>

  <p class="text-gray-600 text-xs"><%= random_disclaimer %></p>
</div>
```

- [ ] **Step 2: Update request spec for new content**

In `spec/requests/analyses_spec.rb`, update the GET test to check for new content. Replace the existing `"renders the upload form"` test:

```ruby
it "renders the upload form" do
  make_request

  expect(response).to have_http_status(:ok)
  expect(response.body).to include('type="file"')
  expect(response.body).to include("patients diagnostiques")
  expect(response.body).to include("Cabinet du Dr. Neurovibes")
end
```

- [ ] **Step 3: Run tests**

Run: `bundle exec rspec spec/requests/analyses_spec.rb -v`
Expected: 5 examples, 0 failures

- [ ] **Step 4: Commit**

```bash
git add app/views/analyses/new.html.erb spec/requests/analyses_spec.rb
git commit -m "feat: integrate easter eggs into landing page (disclaimers, counter, subtitles, brain)"
```

---

### Task 8: Update create.html.erb with hyperfocus message

**Files:**
- Modify: `app/views/analyses/create.html.erb`

- [ ] **Step 1: Replace the entire view**

Replace `app/views/analyses/create.html.erb` with:

```erb
<div class="text-center fade-in-up" data-controller="visit-counter">
  <div class="mb-6">
    <h1 class="gradient-text text-4xl font-extrabold tracking-tight mb-3">Neurodivergentometre</h1>
    <p class="text-gray-400 text-sm tracking-wide">Resultats du diagnostic</p>
  </div>

  <%= turbo_frame_tag :analysis do %>
    <div class="glass-card overflow-hidden rounded-2xl result-appear">
      <% if @photo_data_url %>
        <div class="px-5 pt-6 sm:px-8 sm:pt-8 flex justify-center">
          <%= image_tag @photo_data_url, class: "max-h-72 rounded-xl shadow-lg ring-1 ring-white/10", alt: "Photo analysee" %>
        </div>
      <% end %>
      <div class="px-5 py-6 sm:p-8 text-left result-card">
        <%= render_markdown(@diagnosis) %>
      </div>
    </div>

    <p class="text-indigo-400/70 text-xs mt-4 hidden" data-visit-counter-target="message">
      Le Dr. Neurovibes note que vous revenez souvent. Hyperfocus sur cette app detecte.
    </p>

    <div class="mt-6">
      <%= link_to new_analysis_path,
          data: { turbo_frame: "analysis" },
          class: "cta-button inline-flex" do %>
        <span class="cta-icon">🔄</span>
        Scanner un autre patient
      <% end %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 2: Verify visually**

Run: `bin/dev`, submit 3+ photos. On the 3rd result, the hyperfocus message should appear below the result card.

- [ ] **Step 3: Commit**

```bash
git add app/views/analyses/create.html.erb
git commit -m "feat: add hyperfocus easter egg on result page after 3+ diagnoses"
```

---

### Task 9: Delete unused hello_controller.js

**Files:**
- Delete: `app/javascript/controllers/hello_controller.js`

- [ ] **Step 1: Delete the file**

```bash
rm app/javascript/controllers/hello_controller.js
```

- [ ] **Step 2: Run tests to confirm nothing breaks**

Run: `bundle exec rspec -v`
Expected: all tests pass

- [ ] **Step 3: Commit**

```bash
git add app/javascript/controllers/hello_controller.js
git commit -m "chore: remove unused hello_controller.js"
```

---

### Task 10: Run full test suite and lint

**Files:** none (verification only)

- [ ] **Step 1: Run full test suite**

Run: `bundle exec rspec -v`
Expected: all tests pass (should be ~14 examples: 5 interactor, 5 request, 4 helper)

- [ ] **Step 2: Run linter**

Run: `bundle exec standardrb --fix`
Expected: no offenses or auto-fixed

- [ ] **Step 3: Final commit if linter made changes**

```bash
git add -A && git commit -m "fix: standardrb auto-fixes"
```
