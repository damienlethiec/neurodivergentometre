import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["btn", "panel"]
  static values = { active: { type: String, default: "photo" } }

  connect() {
    this.show(this.activeValue)
  }

  select(event) {
    this.show(event.currentTarget.dataset.tab)
  }

  show(tab) {
    this.activeValue = tab

    this.btnTargets.forEach(btn => {
      const isActive = btn.dataset.tab === tab
      btn.classList.toggle("tab-active", isActive)
      btn.classList.toggle("tab-inactive", !isActive)
    })

    this.panelTargets.forEach(panel => {
      panel.classList.toggle("hidden", panel.dataset.tab !== tab)
    })
  }
}
