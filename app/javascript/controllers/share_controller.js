import { Controller } from "@hotwired/stimulus"
import { domToBlob } from "modern-screenshot"

export default class extends Controller {
  static targets = ["card"]
  static values = { title: String }

  async share() {
    const btn = this.element.querySelector("[data-action]")
    const originalHTML = btn.innerHTML
    btn.innerHTML = '<span>⏳</span><span>Capture en cours...</span>'

    try {
      const blob = await domToBlob(this.cardTarget, {
        backgroundColor: "#0f0b1e",
        scale: 2
      })

      if (blob) {
        const file = new File([blob], "diagnostic-neurodivergentometre.png", { type: "image/png" })

        if (navigator.canShare?.({ files: [file] })) {
          await navigator.share({ title: this.titleValue, files: [file] })
        } else {
          this.download(blob)
          btn.innerHTML = '<span>✅</span><span>Image téléchargée !</span>'
          setTimeout(() => { btn.innerHTML = originalHTML }, 2000)
          return
        }
      } else {
        await this.shareText()
        btn.innerHTML = '<span>✅</span><span>Copié !</span>'
        setTimeout(() => { btn.innerHTML = originalHTML }, 2000)
        return
      }
    } catch (err) {
      if (err.name === "AbortError") {
        btn.innerHTML = originalHTML
        return
      }
      await this.shareText()
      btn.innerHTML = '<span>✅</span><span>Copié !</span>'
      setTimeout(() => { btn.innerHTML = originalHTML }, 2000)
      return
    }

    btn.innerHTML = originalHTML
  }

  download(blob) {
    const url = URL.createObjectURL(blob)
    const link = document.createElement("a")
    link.download = "diagnostic-neurodivergentometre.png"
    link.href = url
    link.click()
    URL.revokeObjectURL(url)
  }

  async shareText() {
    const text = `🧠 ${this.titleValue}\n\n${this.cardTarget.innerText.trim()}\n\nFais le test : ${window.location.origin}`
    if (navigator.share) {
      await navigator.share({ title: this.titleValue, text })
    } else {
      await navigator.clipboard.writeText(text)
    }
  }
}
