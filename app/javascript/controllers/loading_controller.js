import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["message", "progress", "emoji"]
  static values = { messages: Array }

  connect() {
    this.index = 0
    this.messages = this.messagesValue.length > 0 ? this.messagesValue : ["Chargement..."]
    this.emojis = ["🧠", "🔬", "⚡", "🌀", "💊", "🎯", "🧩", "🔍"]
    this.emojiIndex = 0
    this.startAnimation()
  }

  disconnect() {
    clearInterval(this.messageInterval)
    clearInterval(this.emojiInterval)
    if (this.fadeTimeout) clearTimeout(this.fadeTimeout)
    if (this.fadeInTimeout) clearTimeout(this.fadeInTimeout)
  }

  startAnimation() {
    this.rotateMessage()
    this.messageInterval = setInterval(() => this.rotateMessage(), 2200)
    this.emojiInterval = setInterval(() => this.rotateEmoji(), 600)
  }

  rotateMessage() {
    const target = this.messageTarget
    target.classList.add("loading-fade-out")

    this.fadeTimeout = setTimeout(() => {
      this.index = (this.index + 1) % this.messages.length
      target.textContent = this.messages[this.index]
      target.classList.remove("loading-fade-out")
      target.classList.add("loading-fade-in")

      this.fadeInTimeout = setTimeout(() => target.classList.remove("loading-fade-in"), 300)
    }, 300)
  }

  rotateEmoji() {
    this.emojiIndex = (this.emojiIndex + 1) % this.emojis.length
    this.emojiTarget.textContent = this.emojis[this.emojiIndex]
  }
}
