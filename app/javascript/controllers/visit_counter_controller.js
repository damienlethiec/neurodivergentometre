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
