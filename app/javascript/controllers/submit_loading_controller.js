import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "loading"]

  submit() {
    this.formTarget.style.display = "none"
    this.loadingTarget.style.display = "block"
  }

  formTargetConnected() {
    this.formTarget.addEventListener("turbo:submit-end", (event) => {
      if (!event.detail.success) {
        this.formTarget.style.display = ""
        this.loadingTarget.style.display = "none"
      }
    })
  }
}
