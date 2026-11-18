import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "cryptics:columns"

export default class extends Controller {
  static targets = ["checkbox"]

  connect() {
    this.applyVisibility()
    this.reapply = () => this.applyVisibility()
    this.element.addEventListener("turbo:frame-load", this.reapply)
    this.element.addEventListener("turbo:frame-render", this.reapply)
  }

  disconnect() {
    this.element.removeEventListener("turbo:frame-load", this.reapply)
    this.element.removeEventListener("turbo:frame-render", this.reapply)
  }

  toggle() {
    this.save()
    this.applyVisibility()
  }

  applyVisibility() {
    const visible = this.readVisible()

    if (visible) {
      this.checkboxTargets.forEach((checkbox) => {
        checkbox.checked = visible.includes(checkbox.dataset.column)
      })
    }

    this.checkboxTargets.forEach((checkbox) => {
      const cells = this.element.querySelectorAll(`th[data-column="${checkbox.dataset.column}"], td[data-column="${checkbox.dataset.column}"]`)
      cells.forEach((cell) => cell.classList.toggle("d-none", !checkbox.checked))
    })
  }

  save() {
    const visible = this.checkboxTargets
      .filter((checkbox) => checkbox.checked)
      .map((checkbox) => checkbox.dataset.column)

    try {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(visible))
    } catch {
      return
    }
  }

  readVisible() {
    try {
      const stored = localStorage.getItem(STORAGE_KEY)
      return stored ? JSON.parse(stored) : null
    } catch {
      return null
    }
  }
}
