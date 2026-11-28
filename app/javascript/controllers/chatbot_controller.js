import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "panel"]

  panelTargetConnected() {
    this.#setExpanded(!this.#hidden)
  }

  toggle() {
    if (this.#hidden) {
      this.open()
    } else {
      this.close()
    }
  }

  open() {
    this.panelTarget.classList.remove("d-none")
    this.#setExpanded(true)
  }

  close() {
    this.panelTarget.classList.add("d-none")
    this.#setExpanded(false)
  }

  get #hidden() {
    return this.panelTarget.classList.contains("d-none")
  }

  #setExpanded(expanded) {
    this.buttonTargets.forEach((button) => button.setAttribute("aria-expanded", expanded))
  }
}
