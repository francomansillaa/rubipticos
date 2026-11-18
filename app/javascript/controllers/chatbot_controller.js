import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "panel", "messages", "option"]

  connect() {
    this.scrollToBottom()
  }

  toggle() {
    if (this.panelTarget.classList.contains("d-none")) {
      this.open()
    } else {
      this.close()
    }
  }

  open() {
    this.panelTarget.classList.remove("d-none")
    this.buttonTarget.setAttribute("aria-expanded", "true")
    this.scrollToBottom()
    this.focusFirstOption()
  }

  close() {
    if (this.panelTarget.classList.contains("d-none")) return

    this.panelTarget.classList.add("d-none")
    this.buttonTarget.setAttribute("aria-expanded", "false")
    this.buttonTarget.focus()
  }

  scrollToBottom() {
    this.messagesTarget.scrollTop = this.messagesTarget.scrollHeight
  }

  focusFirstOption() {
    if (this.panelTarget.classList.contains("d-none")) return

    const target = this.hasOptionTarget ? this.optionTarget : this.panelTarget
    target.focus()
  }
}
