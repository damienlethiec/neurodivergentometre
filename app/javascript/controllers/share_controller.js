import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { title: String, text: String }

  async share() {
    const diagnosis = this.cleanMarkdown(this.textValue)
    const shareText = `🧠 ${this.titleValue}\n\n${diagnosis}\n\nFais le test : ${window.location.origin}`

    try {
      if (navigator.share) {
        await navigator.share({ title: this.titleValue, text: shareText })
      } else {
        await navigator.clipboard.writeText(shareText)
        this.showCopied()
      }
    } catch (err) {
      if (err.name !== "AbortError") {
        await navigator.clipboard.writeText(shareText)
        this.showCopied()
      }
    }
  }

  cleanMarkdown(md) {
    return md
      .replace(/^## (.+)$/gm, "✨ $1 ✨")
      .replace(/\*\*(.+?)\*\*/g, "$1")
      .replace(/^- /gm, "→ ")
      .trim()
  }

  showCopied() {
    const original = this.element.innerHTML
    this.element.textContent = "✅"
    setTimeout(() => { this.element.innerHTML = original }, 2000)
  }
}
