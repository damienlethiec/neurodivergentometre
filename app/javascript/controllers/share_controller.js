import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { title: String, text: String }

  async share() {
    const data = {
      title: this.titleValue,
      text: this.textValue,
      url: window.location.href
    }

    try {
      if (navigator.share) {
        await navigator.share(data)
      } else {
        await navigator.clipboard.writeText(`${this.textValue}\n${window.location.href}`)
        this.element.textContent = "✅ Copié !"
        setTimeout(() => {
          this.element.innerHTML = '<span class="cta-icon">📤</span> Partager'
        }, 2000)
      }
    } catch (err) {
      if (err.name !== "AbortError") console.error("Share failed:", err)
    }
  }
}
