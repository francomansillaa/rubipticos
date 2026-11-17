import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button"]
  static values = {
    text: String,
    defaultLabel: String,
    copiedLabel: String
  }

  async copy() {
    const copied = await this.writeToClipboard(this.textValue)
    if (!copied) return

    this.showFeedback()
  }

  async writeToClipboard(text) {
    if (navigator.clipboard && window.isSecureContext) {
      try {
        await navigator.clipboard.writeText(text)
        return true
      } catch {
        return this.fallbackCopy(text)
      }
    }

    return this.fallbackCopy(text)
  }

  fallbackCopy(text) {
    const textarea = document.createElement("textarea")
    textarea.value = text
    textarea.style.position = "fixed"
    textarea.style.opacity = "0"
    document.body.appendChild(textarea)
    textarea.select()

    let success = false
    try {
      success = document.execCommand("copy")
    } catch {
      success = false
    }

    document.body.removeChild(textarea)
    return success
  }

  showFeedback() {
    if (!this.hasButtonTarget) return

    this.buttonTarget.textContent = this.copiedLabelValue
    this.buttonTarget.classList.remove("btn-outline-success")
    this.buttonTarget.classList.add("btn-success")

    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.buttonTarget.textContent = this.defaultLabelValue
      this.buttonTarget.classList.remove("btn-success")
      this.buttonTarget.classList.add("btn-outline-success")
    }, 2000)
  }
}
