# Quality & Performance Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix security vulnerabilities, add rate limiting, improve test coverage, and optimize image upload performance.

**Architecture:** Fix XSS in markdown helper, add native Rails 8.1 rate limiting, add controller tests for image conversion, add client-side image compression via Stimulus, and improve timeout error messaging.

**Tech Stack:** Rails 8.1 (native rate_limit), RSpec, Stimulus, Canvas API

---

## File Structure

### Modified
- `app/helpers/application_helper.rb` — fix XSS in render_markdown
- `app/controllers/analyses_controller.rb` — add rate_limit, improve error handling
- `app/views/analyses/new.html.erb` — wire image compression controller
- `spec/helpers/application_helper_spec.rb` — add XSS test
- `spec/requests/analyses_spec.rb` — add rate limiting and photo_to_data_url tests

### Created
- `app/javascript/controllers/image_compress_controller.js` — client-side image resize before upload

---

### Task 1: Fix XSS in render_markdown

**Files:**
- Modify: `app/helpers/application_helper.rb:33-37`
- Modify: `spec/helpers/application_helper_spec.rb`

- [ ] **Step 1: Write the failing test**

Add to `spec/helpers/application_helper_spec.rb`, inside the `describe "#render_markdown"` block:

```ruby
it "strips dangerous HTML tags" do
  result = helper.render_markdown('<script>alert("xss")</script> hello')

  expect(result).not_to include("<script>")
  expect(result).to include("hello")
end
```

- [ ] **Step 2: Run test to verify it fails**

Run: `bundle exec rspec spec/helpers/application_helper_spec.rb -v`
Expected: FAIL — current implementation passes `<script>` through with `filter_html: false`

- [ ] **Step 3: Fix the helper**

In `app/helpers/application_helper.rb`, change the `render_markdown` method:

```ruby
def render_markdown(text)
  return "" if text.blank?

  renderer = Redcarpet::Render::HTML.new(hard_wrap: true, filter_html: true)
  markdown = Redcarpet::Markdown.new(renderer, autolink: true, fenced_code_blocks: true)
  markdown.render(text).html_safe
end
```

Only change: `filter_html: false` → `filter_html: true`

- [ ] **Step 4: Run tests to verify they pass**

Run: `bundle exec rspec spec/helpers/application_helper_spec.rb -v`
Expected: 6 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/helpers/application_helper.rb spec/helpers/application_helper_spec.rb
git commit -m "fix: prevent XSS in markdown rendering (filter_html: true)"
```

---

### Task 2: Add rate limiting

**Files:**
- Modify: `app/controllers/analyses_controller.rb:1`
- Modify: `spec/requests/analyses_spec.rb`

- [ ] **Step 1: Write the failing test**

Add to `spec/requests/analyses_spec.rb`, inside the `describe "POST /analyses"` block:

```ruby
context "when rate limited" do
  let(:params) { { photo: photo } }

  before do
    allow(AnalyzePhoto).to receive(:call).and_return(interactor_result)
  end

  it "returns 429 after exceeding the limit" do
    6.times { post analyses_path, params: params }

    expect(response).to have_http_status(:too_many_requests)
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

Run: `bundle exec rspec spec/requests/analyses_spec.rb -v`
Expected: FAIL — no rate limiting in place, all 6 requests return 200

- [ ] **Step 3: Add rate_limit to controller**

In `app/controllers/analyses_controller.rb`, add rate limiting at the top of the class:

```ruby
class AnalysesController < ApplicationController
  rate_limit to: 5, within: 1.minute, only: :create

  def new
  end
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `bundle exec rspec spec/requests/analyses_spec.rb -v`
Expected: 6 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/controllers/analyses_controller.rb spec/requests/analyses_spec.rb
git commit -m "feat: add rate limiting (5 requests/minute) on analyses#create"
```

---

### Task 3: Add tests for photo_to_data_url

**Files:**
- Modify: `spec/requests/analyses_spec.rb`

- [ ] **Step 1: Add tests for photo rendering in response**

Add to `spec/requests/analyses_spec.rb`, inside the `context "with a photo"` block, after the existing test:

```ruby
it "includes the photo as a base64 data URL" do
  make_request

  expect(response.body).to include("data:image/jpeg;base64,")
end
```

- [ ] **Step 2: Run tests**

Run: `bundle exec rspec spec/requests/analyses_spec.rb -v`
Expected: all pass (this tests existing behavior)

- [ ] **Step 3: Commit**

```bash
git add spec/requests/analyses_spec.rb
git commit -m "test: add coverage for photo_to_data_url base64 rendering"
```

---

### Task 4: Add client-side image compression

**Files:**
- Create: `app/javascript/controllers/image_compress_controller.js`
- Modify: `app/views/analyses/new.html.erb`

- [ ] **Step 1: Create the Stimulus controller**

Create `app/javascript/controllers/image_compress_controller.js`:

```javascript
import { Controller } from "@hotwired/stimulus"

const MAX_WIDTH = 1200
const MAX_HEIGHT = 1200
const QUALITY = 0.8

export default class extends Controller {
  static targets = ["input", "form", "uploadForm", "loadingScreen"]

  compress(event) {
    const file = this.inputTarget.files[0]
    if (!file) return

    this.uploadFormTarget.style.display = "none"
    this.loadingScreenTarget.style.display = "block"

    if (!file.type.startsWith("image/") || file.size < 500_000) {
      this.formTarget.requestSubmit()
      return
    }

    const img = new Image()
    img.onload = () => {
      const { width, height } = this.dimensions(img.width, img.height)
      const canvas = document.createElement("canvas")
      canvas.width = width
      canvas.height = height
      canvas.getContext("2d").drawImage(img, 0, 0, width, height)

      canvas.toBlob((blob) => {
        const compressed = new File([blob], file.name, { type: "image/jpeg" })
        const dataTransfer = new DataTransfer()
        dataTransfer.items.add(compressed)
        this.inputTarget.files = dataTransfer.files
        this.formTarget.requestSubmit()
      }, "image/jpeg", QUALITY)
    }
    img.src = URL.createObjectURL(file)
  }

  dimensions(w, h) {
    if (w <= MAX_WIDTH && h <= MAX_HEIGHT) return { width: w, height: h }
    const ratio = Math.min(MAX_WIDTH / w, MAX_HEIGHT / h)
    return { width: Math.round(w * ratio), height: Math.round(h * ratio) }
  }
}
```

- [ ] **Step 2: Update new.html.erb to wire the controller**

In `app/views/analyses/new.html.erb`, update the form section inside the turbo frame. Replace the `<div id="upload-form">` block and the `<input>` with Stimulus targets:

Replace:
```erb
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
```

With:
```erb
      <div id="upload-form" data-controller="image-compress" data-image-compress-upload-form-target="uploadForm" data-image-compress-loading-screen-outlet="#loading-screen">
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
```

Also update the loading-screen div to add a target:
Replace `<div id="loading-screen" style="display: none;" data-controller="loading">`
With `<div id="loading-screen" style="display: none;" data-controller="loading" data-image-compress-target="loadingScreen">`

- [ ] **Step 3: Verify it works**

Run: `bin/dev`, upload a large photo (>500KB). Check browser Network tab — the uploaded file should be smaller than the original.

- [ ] **Step 4: Commit**

```bash
git add app/javascript/controllers/image_compress_controller.js app/views/analyses/new.html.erb
git commit -m "feat: compress images client-side before upload (max 1200px, 80% quality)"
```

---

### Task 5: Improve timeout error message

**Files:**
- Modify: `app/interactors/analyze_photo.rb`
- Modify: `spec/interactors/analyze_photo_spec.rb`

- [ ] **Step 1: Write the failing test**

Add to `spec/interactors/analyze_photo_spec.rb`:

```ruby
context "when RubyLLM times out" do
  before do
    allow(mock_chat).to receive(:ask).and_raise(Faraday::TimeoutError)
  end

  it "fails with a timeout-specific error message" do
    expect(result).to be_failure
    expect(result.error).to eq("Le Dr. Neurovibes est deborde. Reessayez dans quelques instants.")
  end
end
```

- [ ] **Step 2: Run test to verify it fails**

Run: `bundle exec rspec spec/interactors/analyze_photo_spec.rb -v`
Expected: FAIL — current rescue catches all StandardError with generic message

- [ ] **Step 3: Add timeout-specific rescue**

In `app/interactors/analyze_photo.rb`, add a rescue clause before the generic `StandardError` rescue:

```ruby
  rescue Interactor::Failure
    raise
  rescue Faraday::TimeoutError
    context.fail!(error: "Le Dr. Neurovibes est deborde. Reessayez dans quelques instants.")
  rescue StandardError => e
    Rails.logger.error("AnalyzePhoto error: #{e.class} - #{e.message}")
    context.fail!(error: "Erreur lors de l'analyse. Veuillez reessayer.")
  end
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `bundle exec rspec spec/interactors/analyze_photo_spec.rb -v`
Expected: 6 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
git add app/interactors/analyze_photo.rb spec/interactors/analyze_photo_spec.rb
git commit -m "feat: add timeout-specific error message for slow API responses"
```

---

### Task 6: Run full test suite and lint

**Files:** none (verification only)

- [ ] **Step 1: Run full test suite**

Run: `bundle exec rspec -v`
Expected: all tests pass

- [ ] **Step 2: Run linter**

Run: `bundle exec rubocop -a`
Expected: no offenses or auto-fixed

- [ ] **Step 3: Final commit if linter made changes**

```bash
git add -A && git commit -m "fix: rubocop auto-fixes"
```
