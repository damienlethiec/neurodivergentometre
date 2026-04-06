import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "loading"]

  submit() {
    this.formTarget.style.display = "none"
    this.loadingTarget.style.display = "block"
  }
}
