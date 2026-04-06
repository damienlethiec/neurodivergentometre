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
