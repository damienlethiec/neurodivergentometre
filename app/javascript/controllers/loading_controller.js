import { Controller } from "@hotwired/stimulus"

const MESSAGES = [
  "Calibrage du neurodivergentometre...",
  "Scan des ondes cerebrales en cours...",
  "Detection de traces de TDAH...",
  "Analyse du spectre autistique...",
  "Consultation du DSM-42...",
  "Recherche de hyperfocus residuel...",
  "Mesure du taux de dopamine oculaire...",
  "Evaluation de la resistance au small talk...",
  "Comptage des onglets ouverts mentalement...",
  "Verification du syndrome de l'imposteur...",
  "Calcul du ratio cafe/productivite...",
  "Scan des pensees en arborescence...",
  "Detection de sensibilite aux etiquettes de vetements...",
  "Analyse de la capacite a rester assis en reunion..."
]

export default class extends Controller {
  static targets = ["message", "progress", "emoji"]

  connect() {
    this.index = 0
    this.emojis = ["🧠", "🔬", "⚡", "🌀", "💊", "🎯", "🧩", "🔍"]
    this.emojiIndex = 0
    this.startAnimation()
  }

  disconnect() {
    clearInterval(this.messageInterval)
    clearInterval(this.emojiInterval)
  }

  startAnimation() {
    this.rotateMessage()
    this.messageInterval = setInterval(() => this.rotateMessage(), 2200)
    this.emojiInterval = setInterval(() => this.rotateEmoji(), 600)
  }

  rotateMessage() {
    const target = this.messageTarget
    target.classList.add("loading-fade-out")

    setTimeout(() => {
      this.index = (this.index + 1) % MESSAGES.length
      target.textContent = MESSAGES[this.index]
      target.classList.remove("loading-fade-out")
      target.classList.add("loading-fade-in")

      setTimeout(() => target.classList.remove("loading-fade-in"), 300)
    }, 300)
  }

  rotateEmoji() {
    this.emojiIndex = (this.emojiIndex + 1) % this.emojis.length
    this.emojiTarget.textContent = this.emojis[this.emojiIndex]
  }
}
