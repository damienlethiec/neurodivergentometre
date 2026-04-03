# Neurodivergentometre Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a stateless Rails 8 mobile-first app that analyzes a photo via Claude and returns a humorous "neurodivergence diagnosis."

**Architecture:** Single controller (`AnalysesController`), one service (`PhotoAnalyzer`), no database, no storage. Photo is sent as base64 to Claude via `ruby_llm` gem, result displayed inline via Turbo Frame.

**Tech Stack:** Rails 8 (no AR/AS/AC), Tailwind CSS, Turbo, ruby_llm gem, Anthropic Claude

---

## File Structure

```
app/
  controllers/
    analyses_controller.rb          # new (form) + create (call AI, show result)
  views/
    analyses/
      new.html.erb                  # photo upload form inside turbo frame
      create.html.erb               # diagnosis result inside turbo frame
    layouts/
      application.html.erb          # mobile-first layout, max-w-md centered
  services/
    photo_analyzer.rb               # encapsulates ruby_llm call
config/
  initializers/
    ruby_llm.rb                     # RubyLLM configuration
  routes.rb                         # root + analyses resources
test/
  services/
    photo_analyzer_test.rb          # unit tests for PhotoAnalyzer
  controllers/
    analyses_controller_test.rb     # controller tests
  integration/
    analysis_flow_test.rb           # full flow integration test
Gemfile                             # add ruby_llm
```

---

### Task 1: Generate the Rails app

DONE - Rails 8.1 app skeleton already generated and committed.

---

### Task 2: Add ruby_llm gem and configuration

**Files:**
- Modify: `Gemfile`
- Create: `config/initializers/ruby_llm.rb`

- [ ] **Step 1: Add the gem to Gemfile**

Add to `Gemfile`:

```ruby
gem "ruby_llm"
```

- [ ] **Step 2: Bundle install**

```bash
bundle install
```

- [ ] **Step 3: Create the initializer**

Create `config/initializers/ruby_llm.rb`:

```ruby
RubyLLM.configure do |config|
  config.anthropic_api_key = ENV.fetch("ANTHROPIC_API_KEY")
  config.default_model = "claude-sonnet-4-6"
  config.request_timeout = 120
end
```

- [ ] **Step 4: Add ANTHROPIC_API_KEY to .env example**

Create `.env.example`:

```
ANTHROPIC_API_KEY=your-api-key-here
```

Add to `.gitignore`:

```
.env
```

- [ ] **Step 5: Commit**

```bash
git add Gemfile Gemfile.lock config/initializers/ruby_llm.rb .env.example .gitignore
git commit -m "feat: add ruby_llm gem and configuration"
```

---

### Task 3: PhotoAnalyzer service (TDD)

**Files:**
- Create: `test/services/photo_analyzer_test.rb`
- Create: `app/services/photo_analyzer.rb`

- [ ] **Step 1: Write the failing test**

Create `test/services/photo_analyzer_test.rb`:

```ruby
require "test_helper"

class PhotoAnalyzerTest < ActiveSupport::TestCase
  test "calls RubyLLM with image and system prompt and returns content" do
    mock_response = Minitest::Mock.new
    mock_response.expect :content, "Diagnostic: Hyperactivite oculaire"

    mock_chat = Minitest::Mock.new
    mock_chat.expect :with_instructions, mock_chat, [String]
    mock_chat.expect :ask, mock_response, ["Analyse cette photo."], with: String

    uploaded_file = ActionDispatch::Http::UploadedFile.new(
      tempfile: File.open(Rails.root.join("test/fixtures/files/test_photo.jpg")),
      filename: "test_photo.jpg",
      type: "image/jpeg"
    )

    RubyLLM.stub :chat, mock_chat do
      result = PhotoAnalyzer.new(uploaded_file).call
      assert_equal "Diagnostic: Hyperactivite oculaire", result
    end

    mock_chat.verify
    mock_response.verify
  end

  test "passes the correct system prompt" do
    captured_instructions = nil

    mock_response = Minitest::Mock.new
    mock_response.expect :content, "result"

    mock_chat = Object.new
    mock_chat.define_singleton_method(:with_instructions) do |instructions|
      captured_instructions = instructions
      self
    end
    mock_chat.define_singleton_method(:ask) do |_prompt, with:|
      mock_response
    end

    uploaded_file = ActionDispatch::Http::UploadedFile.new(
      tempfile: File.open(Rails.root.join("test/fixtures/files/test_photo.jpg")),
      filename: "test_photo.jpg",
      type: "image/jpeg"
    )

    RubyLLM.stub :chat, mock_chat do
      PhotoAnalyzer.new(uploaded_file).call
    end

    assert_includes captured_instructions, "Dr. Neurovibes"
    assert_includes captured_instructions, "neurodivergence"
  end
end
```

- [ ] **Step 2: Create test fixture**

```bash
mkdir -p test/fixtures/files
convert -size 100x100 xc:red test/fixtures/files/test_photo.jpg 2>/dev/null || \
  printf '\xFF\xD8\xFF\xE0' > test/fixtures/files/test_photo.jpg
```

A minimal JPEG file for testing (content doesn't matter since we mock the API).

- [ ] **Step 3: Run test to verify it fails**

```bash
bin/rails test test/services/photo_analyzer_test.rb
```

Expected: `NameError: uninitialized constant PhotoAnalyzer`

- [ ] **Step 4: Write minimal implementation**

Create `app/services/photo_analyzer.rb`:

```ruby
class PhotoAnalyzer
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

  def initialize(uploaded_file)
    @uploaded_file = uploaded_file
  end

  def call
    chat = RubyLLM.chat
    chat.with_instructions(SYSTEM_PROMPT)
    response = chat.ask("Analyse cette photo.", with: @uploaded_file.tempfile.path)
    response.content
  end
end
```

- [ ] **Step 5: Run tests to verify they pass**

```bash
bin/rails test test/services/photo_analyzer_test.rb
```

Expected: 2 tests, 0 failures

- [ ] **Step 6: Commit**

```bash
git add app/services/photo_analyzer.rb test/services/photo_analyzer_test.rb test/fixtures/files/
git commit -m "feat: add PhotoAnalyzer service with TDD"
```

---

### Task 4: AnalysesController (TDD)

**Files:**
- Create: `test/controllers/analyses_controller_test.rb`
- Create: `app/controllers/analyses_controller.rb`
- Modify: `config/routes.rb`

- [ ] **Step 1: Write the failing test**

Create `test/controllers/analyses_controller_test.rb`:

```ruby
require "test_helper"

class AnalysesControllerTest < ActionDispatch::IntegrationTest
  test "GET new renders the upload form" do
    get new_analysis_path
    assert_response :success
    assert_select "input[type=file]"
  end

  test "POST create calls PhotoAnalyzer and renders result" do
    mock_analyzer = Minitest::Mock.new
    mock_analyzer.expect :call, "Diagnostic: Test Result"

    photo = fixture_file_upload("test_photo.jpg", "image/jpeg")

    PhotoAnalyzer.stub :new, ->(_file) { mock_analyzer } do
      post analyses_path, params: { photo: photo }
    end

    assert_response :success
    assert_match "Diagnostic: Test Result", response.body
    mock_analyzer.verify
  end

  test "POST create without photo redirects to new with alert" do
    post analyses_path, params: {}
    assert_redirected_to new_analysis_path
    assert_equal "Veuillez selectionner une photo.", flash[:alert]
  end
end
```

- [ ] **Step 2: Set up routes**

Replace the content of `config/routes.rb`:

```ruby
Rails.application.routes.draw do
  root "analyses#new"
  resources :analyses, only: [ :new, :create ]

  get "up" => "rails/health#show", as: :rails_health_check
end
```

- [ ] **Step 3: Run test to verify it fails**

```bash
bin/rails test test/controllers/analyses_controller_test.rb
```

Expected: `ActionController::RoutingError` or missing template

- [ ] **Step 4: Write minimal controller**

Create `app/controllers/analyses_controller.rb`:

```ruby
class AnalysesController < ApplicationController
  def new
  end

  def create
    photo = params[:photo]

    if photo.blank?
      redirect_to new_analysis_path, alert: "Veuillez selectionner une photo."
      return
    end

    @result = PhotoAnalyzer.new(photo).call
  end
end
```

- [ ] **Step 5: Create minimal views (just enough for tests to pass)**

Create `app/views/analyses/new.html.erb`:

```erb
<input type="file" name="photo">
```

Create `app/views/analyses/create.html.erb`:

```erb
<%= @result %>
```

- [ ] **Step 6: Run tests to verify they pass**

```bash
bin/rails test test/controllers/analyses_controller_test.rb
```

Expected: 3 tests, 0 failures

- [ ] **Step 7: Commit**

```bash
git add app/controllers/analyses_controller.rb app/views/analyses/ test/controllers/ config/routes.rb
git commit -m "feat: add AnalysesController with routes and TDD"
```

---

### Task 5: Views and layout (mobile-first design)

**Files:**
- Modify: `app/views/layouts/application.html.erb`
- Modify: `app/views/analyses/new.html.erb`
- Modify: `app/views/analyses/create.html.erb`

- [ ] **Step 1: Update layout for mobile-first**

Modify `app/views/layouts/application.html.erb`:

```erb
<!DOCTYPE html>
<html>
  <head>
    <title>Neurodivergentometre</title>
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <%= csrf_meta_tags %>
    <%= csp_meta_tag %>
    <%= stylesheet_link_tag "tailwind", "inter-font", "data-turbo-track": "reload" %>
    <%= stylesheet_link_tag "application", "data-turbo-track": "reload" %>
    <%= javascript_importmap_tags %>
  </head>

  <body class="bg-gray-50 min-h-screen flex items-center justify-center p-4">
    <div class="w-full max-w-md">
      <% if flash[:alert] %>
        <div class="mb-4 p-3 bg-red-100 text-red-700 rounded-lg text-sm text-center">
          <%= flash[:alert] %>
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
  <h1 class="text-3xl font-bold text-gray-900 mb-2">Neurodivergentometre</h1>
  <p class="text-gray-500 mb-8 text-sm">Cabinet du Dr. Neurovibes - Specialiste en neurodivergence faciale</p>

  <turbo-frame id="analysis">
    <%= form_with url: analyses_path, method: :post, multipart: true,
        data: { turbo_frame: "analysis" } do |f| %>
      <label for="photo" class="block cursor-pointer bg-indigo-600 hover:bg-indigo-700 text-white font-semibold py-4 px-6 rounded-xl text-lg transition-colors">
        Prenez une photo
      </label>
      <input type="file" name="photo" id="photo" accept="image/*" capture="environment"
             class="hidden"
             onchange="this.form.requestSubmit()">
    <% end %>
  </turbo-frame>
</div>
```

- [ ] **Step 3: Build the result view**

Replace `app/views/analyses/create.html.erb`:

```erb
<div class="text-center">
  <h1 class="text-3xl font-bold text-gray-900 mb-2">Neurodivergentometre</h1>
  <p class="text-gray-500 mb-8 text-sm">Cabinet du Dr. Neurovibes - Specialiste en neurodivergence faciale</p>

  <turbo-frame id="analysis">
    <div class="bg-white rounded-2xl shadow-lg p-6 text-left prose prose-sm max-w-none">
      <%= simple_format(@result) %>
    </div>

    <div class="mt-6">
      <%= link_to "Nouvelle consultation", new_analysis_path,
          data: { turbo_frame: "analysis" },
          class: "inline-block bg-indigo-600 hover:bg-indigo-700 text-white font-semibold py-3 px-6 rounded-xl transition-colors" %>
    </div>
  </turbo-frame>
</div>
```

- [ ] **Step 4: Add Turbo Frame loading spinner**

The Turbo Frame `analysis` automatically gets an `aria-busy="true"` attribute while loading. Add CSS to show a spinner during loading.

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
  font-size: 1rem;
  color: #6b7280;
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}
```

- [ ] **Step 5: Verify visually**

```bash
bin/rails server -p 3000
```

Open http://localhost:3000 in a mobile-sized browser window. Verify:
- Title and subtitle appear centered
- "Prenez une photo" button is visible and styled
- Clicking it opens the file picker / camera

- [ ] **Step 6: Run all tests**

```bash
bin/rails test
```

Expected: all tests pass (the controller tests still work because `assert_select "input[type=file]"` matches the hidden input)

- [ ] **Step 7: Commit**

```bash
git add app/views/ app/assets/stylesheets/application.css
git commit -m "feat: add mobile-first views with Turbo Frame and spinner"
```

---

### Task 6: Integration test

**Files:**
- Create: `test/integration/analysis_flow_test.rb`

- [ ] **Step 1: Write integration test**

Create `test/integration/analysis_flow_test.rb`:

```ruby
require "test_helper"

class AnalysisFlowTest < ActionDispatch::IntegrationTest
  test "full analysis flow: upload photo and see result" do
    mock_analyzer = Minitest::Mock.new
    mock_analyzer.expect :call, "🏷️ **Diagnostic** : Hyperactivite oculaire\n📊 **Score** : 8/10"

    photo = fixture_file_upload("test_photo.jpg", "image/jpeg")

    PhotoAnalyzer.stub :new, ->(_file) { mock_analyzer } do
      post analyses_path, params: { photo: photo }
    end

    assert_response :success
    assert_match "Hyperactivite oculaire", response.body
    assert_match "8/10", response.body
    mock_analyzer.verify
  end

  test "submitting without photo shows error" do
    post analyses_path, params: {}
    assert_redirected_to new_analysis_path
    follow_redirect!
    assert_match "Veuillez selectionner une photo", response.body
  end

  test "home page renders the form" do
    get root_path
    assert_response :success
    assert_select "label[for=photo]", text: /Prenez une photo/
    assert_select "turbo-frame#analysis"
  end
end
```

- [ ] **Step 2: Run integration tests**

```bash
bin/rails test test/integration/analysis_flow_test.rb
```

Expected: 3 tests, 0 failures

- [ ] **Step 3: Run full test suite**

```bash
bin/rails test
```

Expected: all tests pass

- [ ] **Step 4: Commit**

```bash
git add test/integration/analysis_flow_test.rb
git commit -m "test: add integration tests for analysis flow"
```
