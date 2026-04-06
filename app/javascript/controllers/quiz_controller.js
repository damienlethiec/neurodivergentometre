import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["step", "form", "loading"]

  connect() {
    this.currentStep = 0
    this.answers = {}
  }

  choose(event) {
    const { id, value } = event.params
    this.answers[id] = value

    const step = this.stepTargets[this.currentStep]
    step.querySelectorAll(".quiz-choice").forEach(btn => {
      btn.classList.remove("border-indigo-500", "text-white", "bg-indigo-500/10")
    })
    event.currentTarget.classList.add("border-indigo-500", "text-white", "bg-indigo-500/10")

    setTimeout(() => this.advance(), 300)
  }

  advance() {
    this.currentStep++

    if (this.currentStep >= this.stepTargets.length) {
      this.submit()
      return
    }

    this.stepTargets.forEach((step, i) => {
      step.style.display = i === this.currentStep ? "" : "none"
    })
  }

  submit() {
    Object.entries(this.answers).forEach(([id, value]) => {
      const input = document.createElement("input")
      input.type = "hidden"
      input.name = `answers[${id}]`
      input.value = value
      this.formTarget.appendChild(input)
    })

    this.stepTargets.forEach(s => s.style.display = "none")
    this.loadingTarget.style.display = "block"
    this.formTarget.requestSubmit()
  }
}
