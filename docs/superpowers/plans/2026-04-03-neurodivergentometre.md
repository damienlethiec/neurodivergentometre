# Neurodivergentometre Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a stateless Rails 8.1 mobile-first app that analyzes a photo via Claude and returns a humorous "neurodivergence diagnosis."

**Architecture:** Single controller (`AnalysesController`), one interactor (`AnalyzePhoto`), no database, no storage. Photo is sent to Claude via `ruby_llm` gem, result displayed inline via Turbo Frame.

**Tech Stack:** Rails 8.1 (no AR/AS/AC), Tailwind CSS v4 (Tailwind UI components), Turbo + Stimulus, ruby_llm gem, interactor gem, RSpec, StandardRB

**Conventions:** See `~/.claude/rules/` — rails.md, rspec.md, hotwire.md, tailwind-ui.md, hotwire-native.md

---

## File Structure

```
app/
  controllers/
    analyses_controller.rb          # new (form) + create (call interactor, show result)
  interactors/
    analyze_photo.rb                # interactor wrapping ruby_llm call
  views/
    analyses/
      new.html.erb                  # photo upload form inside turbo_frame_tag
      create.html.erb               # diagnosis result inside turbo_frame_tag
    layouts/
      application.html.erb          # mobile-first layout, viewport-fit=cover
  assets/
    stylesheets/
      application.css               # spinner CSS for turbo frame loading
config/
  initializers/
    ruby_llm.rb                     # RubyLLM configuration
  routes.rb                         # root + analyses resources
spec/
  interactors/
    analyze_photo_spec.rb           # interactor specs
  requests/
    analyses_spec.rb                # request specs for full HTTP flow
  rails_helper.rb
  spec_helper.rb
  fixtures/files/
    test_photo.jpg                  # minimal JPEG for specs
Gemfile                             # rails, ruby_llm, interactor, rspec-rails
```

---

### Task 1: Generate the Rails app

DONE - Rails 8.1 app skeleton generated and committed.

---

### Task 2: Add ruby_llm gem and configuration

DONE - ruby_llm gem installed, initializer created, .env.example added.

---

### Task 3: AnalyzePhoto interactor (TDD)

Replaces the existing `PhotoAnalyzer` PORO with an interactor. Delete `app/services/photo_analyzer.rb` and `test/services/`.

**Files:**
- Delete: `app/services/photo_analyzer.rb`
- Delete: `test/services/photo_analyzer_test.rb`
- Create: `spec/interactors/analyze_photo_spec.rb`
- Create: `app/interactors/analyze_photo.rb`
- Create: `spec/fixtures/files/test_photo.jpg`

- [ ] **Step 1: Delete old service and tests**

```bash
rm -rf app/services/ test/
```

- [ ] **Step 2: Create test fixture**

```bash
mkdir -p spec/fixtures/files
printf '\xFF\xD8\xFF\xE0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00\xFF\xD9' > spec/fixtures/files/test_photo.jpg
```

- [ ] **Step 3: Write the failing spec**

Create `spec/interactors/analyze_photo_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe AnalyzePhoto do
  subject(:result) { described_class.call(photo: uploaded_file) }

  let(:uploaded_file) do
    ActionDispatch::Http::UploadedFile.new(
      tempfile: File.open(Rails.root.join("spec/fixtures/files/test_photo.jpg")),
      filename: "test_photo.jpg",
      type: "image/jpeg"
    )
  end

  let(:mock_chat) { instance_double("RubyLLM::Chat") }
  let(:mock_response) { instance_double("RubyLLM::Response", content: "Diagnostic: Hyperactivite oculaire") }

  before do
    allow(RubyLLM).to receive(:chat).and_return(mock_chat)
    allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
    allow(mock_chat).to receive(:ask).and_return(mock_response)
  end

  it "succeeds and returns the diagnosis" do
    expect(result).to be_success
    expect(result.diagnosis).to eq("Diagnostic: Hyperactivite oculaire")
  end

  it "calls RubyLLM with the photo path" do
    result

    expect(mock_chat).to have_received(:ask).with("Analyse cette photo.", with: uploaded_file.tempfile.path)
  end

  it "passes the Dr. Neurovibes system prompt" do
    result

    expect(mock_chat).to have_received(:with_instructions).with(
      a_string_including("Dr. Neurovibes").and(including("neurodivergence"))
    )
  end

  context "when photo is missing" do
    subject(:result) { described_class.call(photo: nil) }

    it "fails with an error message" do
      expect(result).to be_failure
      expect(result.error).to eq("Veuillez selectionner une photo.")
    end
  end

  context "when RubyLLM raises an error" do
    before do
      allow(mock_chat).to receive(:ask).and_raise(StandardError, "API error")
    end

    it "fails with an error message" do
      expect(result).to be_failure
      expect(result.error).to eq("Erreur lors de l'analyse. Veuillez reessayer.")
    end
  end
end
```

- [ ] **Step 4: Run spec to verify it fails**

```bash
bundle exec rspec spec/interactors/analyze_photo_spec.rb
```

Expected: `NameError: uninitialized constant AnalyzePhoto`

- [ ] **Step 5: Write the interactor**

Create `app/interactors/analyze_photo.rb`:

```ruby
class AnalyzePhoto
  include Interactor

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

    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask("Analyse cette photo.", with: context.photo.tempfile.path)
    context.diagnosis = response.content
  rescue StandardError
    context.fail!(error: "Erreur lors de l'analyse. Veuillez reessayer.")
  end
end
```

- [ ] **Step 6: Run specs to verify they pass**

```bash
bundle exec rspec spec/interactors/analyze_photo_spec.rb
```

Expected: 5 examples, 0 failures

- [ ] **Step 7: Commit**

```bash
git add app/interactors/ spec/interactors/ spec/fixtures/
git add -u  # stages deletions of app/services/ and test/
git commit -m "feat: replace PhotoAnalyzer service with AnalyzePhoto interactor"
```

---

### Task 4: AnalysesController + routes (TDD)

**Files:**
- Create: `spec/requests/analyses_spec.rb`
- Modify: `app/controllers/analyses_controller.rb` (overwrite generated stub)
- Modify: `config/routes.rb`
- Create: `app/views/analyses/new.html.erb` (minimal, for specs to pass)
- Create: `app/views/analyses/create.html.erb` (minimal, for specs to pass)

- [ ] **Step 1: Write the failing request spec**

Create `spec/requests/analyses_spec.rb`:

```ruby
require "rails_helper"

RSpec.describe "Analyses" do
  describe "GET /analyses/new" do
    subject(:make_request) { get new_analysis_path }

    it "renders the upload form" do
      make_request

      expect(response).to have_http_status(:ok)
      expect(response.body).to include('type="file"')
    end
  end

  describe "POST /analyses" do
    subject(:make_request) { post analyses_path, params: params }

    let(:photo) { fixture_file_upload("test_photo.jpg", "image/jpeg") }
    let(:interactor_result) { double(success?: true, diagnosis: "Diagnostic: Test Result") }

    context "with a photo" do
      let(:params) { {photo: photo} }

      before do
        allow(AnalyzePhoto).to receive(:call).and_return(interactor_result)
      end

      it "calls the interactor and renders the result" do
        make_request

        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Diagnostic: Test Result")
        expect(AnalyzePhoto).to have_received(:call).with(photo: an_instance_of(ActionDispatch::Http::UploadedFile))
      end
    end

    context "without a photo" do
      let(:params) { {} }

      it "redirects to new with an alert" do
        make_request

        expect(response).to redirect_to(new_analysis_path)
        follow_redirect!
        expect(response.body).to include("Veuillez selectionner une photo")
      end
    end

    context "when the interactor fails" do
      let(:params) { {photo: photo} }
      let(:interactor_result) { double(success?: false, error: "Erreur lors de l'analyse.") }

      before do
        allow(AnalyzePhoto).to receive(:call).and_return(interactor_result)
      end

      it "redirects to new with the error" do
        make_request

        expect(response).to redirect_to(new_analysis_path)
        follow_redirect!
        expect(response.body).to include("Erreur lors de l'analyse.")
      end
    end
  end

  describe "GET /" do
    it "routes to analyses#new" do
      get root_path

      expect(response).to have_http_status(:ok)
    end
  end
end
```

- [ ] **Step 2: Set up routes**

Replace `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  root "analyses#new"
  resources :analyses, only: %i[new create]

  get "up" => "rails/health#show", as: :rails_health_check
end
```

- [ ] **Step 3: Run spec to verify it fails**

```bash
bundle exec rspec spec/requests/analyses_spec.rb
```

Expected: routing or template errors

- [ ] **Step 4: Write the controller**

Overwrite `app/controllers/analyses_controller.rb`:

```ruby
class AnalysesController < ApplicationController
  def new
  end

  def create
    if params[:photo].blank?
      redirect_to new_analysis_path, alert: "Veuillez selectionner une photo."
      return
    end

    result = AnalyzePhoto.call(photo: params[:photo])

    if result.success?
      @diagnosis = result.diagnosis
    else
      redirect_to new_analysis_path, alert: result.error
    end
  end
end
```

- [ ] **Step 5: Create minimal views**

Create `app/views/analyses/new.html.erb`:

```erb
<%= form_with url: analyses_path, method: :post, multipart: true do %>
  <input type="file" name="photo" id="photo">
<% end %>
```

Create `app/views/analyses/create.html.erb`:

```erb
<%= @diagnosis %>
```

- [ ] **Step 6: Run specs to verify they pass**

```bash
bundle exec rspec spec/requests/analyses_spec.rb
```

Expected: 4 examples, 0 failures

- [ ] **Step 7: Commit**

```bash
git add app/controllers/analyses_controller.rb app/views/analyses/ config/routes.rb spec/requests/
git commit -m "feat: add AnalysesController with request specs"
```

---

### Task 5: Views and layout (Tailwind UI + Hotwire)

Uses Tailwind UI v4 components. Uses `turbo_frame_tag` (not raw `<turbo-frame>`). Touch targets minimum 44x44px. `viewport-fit=cover` for Hotwire Native readiness.

**Files:**
- Modify: `app/views/layouts/application.html.erb`
- Modify: `app/views/analyses/new.html.erb`
- Modify: `app/views/analyses/create.html.erb`
- Modify: `app/assets/stylesheets/application.css`

- [ ] **Step 1: Update layout for mobile-first**

Modify `app/views/layouts/application.html.erb`:

```erb
<!DOCTYPE html>
<html>
  <head>
    <title>Neurodivergentometre</title>
    <meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= stylesheet_link_tag "tailwind", "inter-font", "data-turbo-track": "reload" %>
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body class="bg-gray-50 min-h-screen flex items-center justify-center p-4 dark:bg-gray-900">
    <div class="w-full max-w-md">
      <% if flash[:alert] %>
        <div class="mb-4 border-l-4 border-red-400 bg-red-50 p-4 dark:border-red-500 dark:bg-red-500/10">
          <p class="text-sm text-red-700 dark:text-red-300"><%= flash[:alert] %></p>
        </div>
      <% end %>
      <%= yield %>
    </div>
  </body>
</html>
```

- [ ] **Step 2: Build the upload form view**

Replace `app/views/analyses/new.html.erb`:

```erb
<div class="text-center">
  <h1 class="text-3xl font-bold text-gray-900 mb-2 dark:text-white">Neurodivergentometre</h1>
  <p class="text-gray-500 mb-8 text-sm dark:text-gray-400">Cabinet du Dr. Neurovibes — Specialiste en neurodivergence faciale</p>

  <%= turbo_frame_tag :analysis do %>
    <%= form_with url: analyses_path, method: :post, multipart: true,
        data: { turbo_frame: "analysis" } do %>
      <label for="photo" class="block cursor-pointer rounded-md bg-indigo-600 px-3.5 py-2.5 text-sm font-semibold text-white shadow-xs hover:bg-indigo-500 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 dark:bg-indigo-500 dark:shadow-none dark:hover:bg-indigo-400 dark:focus-visible:outline-indigo-500" style="min-height: 44px; display: flex; align-items: center; justify-content: center;">
        Prenez une photo
      </label>
      <input type="file" name="photo" id="photo" accept="image/*" capture="environment"
             class="hidden"
             onchange="this.form.requestSubmit()">
    <% end %>
  <% end %>
</div>
```

- [ ] **Step 3: Build the result view**

Replace `app/views/analyses/create.html.erb`:

```erb
<div class="text-center">
  <h1 class="text-3xl font-bold text-gray-900 mb-2 dark:text-white">Neurodivergentometre</h1>
  <p class="text-gray-500 mb-8 text-sm dark:text-gray-400">Cabinet du Dr. Neurovibes — Specialiste en neurodivergence faciale</p>

  <%= turbo_frame_tag :analysis do %>
    <div class="overflow-hidden rounded-lg bg-white shadow-sm dark:bg-gray-800/50 dark:shadow-none dark:outline dark:-outline-offset-1 dark:outline-white/10">
      <div class="px-4 py-5 sm:p-6 text-left prose prose-sm max-w-none dark:prose-invert">
        <%= simple_format(@diagnosis) %>
      </div>
    </div>

    <div class="mt-6">
      <%= link_to "Nouvelle consultation", new_analysis_path,
          data: { turbo_frame: "analysis" },
          class: "rounded-md bg-indigo-600 px-3.5 py-2.5 text-sm font-semibold text-white shadow-xs hover:bg-indigo-500 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-indigo-600 dark:bg-indigo-500 dark:shadow-none dark:hover:bg-indigo-400 dark:focus-visible:outline-indigo-500",
          style: "min-height: 44px; display: inline-flex; align-items: center;" %>
    </div>
  <% end %>
</div>
```

- [ ] **Step 4: Add Turbo Frame loading spinner**

Add to `app/assets/stylesheets/application.css`:

```css
turbo-frame[aria-busy="true"] > * {
  display: none;
}

turbo-frame[aria-busy="true"]::after {
  content: "Le Dr. Neurovibes examine votre cas...";
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 200px;
  font-size: 0.875rem;
  color: #6b7280;
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}
```

- [ ] **Step 5: Run all specs**

```bash
bundle exec rspec
```

Expected: all specs pass

- [ ] **Step 6: Run StandardRB**

```bash
bundle exec standardrb --fix
```

- [ ] **Step 7: Commit**

```bash
git add app/views/ app/assets/stylesheets/application.css
git commit -m "feat: add mobile-first views with Tailwind UI and Turbo Frame"
```

---

### Task 6: Final cleanup and commit

**Files:**
- Modify: `CLAUDE.md`
- Modify: `docs/superpowers/specs/2026-04-03-neurodivergentometre-design.md`

- [ ] **Step 1: Update CLAUDE.md to reflect interactor pattern**

- [ ] **Step 2: Run full spec suite**

```bash
bundle exec rspec
```

Expected: all specs pass

- [ ] **Step 3: Run StandardRB**

```bash
bundle exec standardrb --fix
```

- [ ] **Step 4: Commit**

```bash
git add -A
git commit -m "docs: update CLAUDE.md and spec for interactor pattern"
```
