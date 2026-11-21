import { Controller } from "@hotwired/stimulus"

let pendingFocus = null

export default class extends Controller {
  static targets = [ "preserveFocus" ]

  connect() {
    this.boundBeforeFrameRender = this.beforeFrameRender.bind(this)
    document.addEventListener("turbo:before-frame-render", this.boundBeforeFrameRender)
    this.restoreFocus()
  }

  disconnect() {
    document.removeEventListener("turbo:before-frame-render", this.boundBeforeFrameRender)
    if (this.timeout) clearTimeout(this.timeout)
  }

  submit(event) {
    const form = this.element.form ?? this.element
    const delay = event?.params?.delay ?? 0

    if (this.timeout) clearTimeout(this.timeout)

    if (delay > 0) {
      this.timeout = setTimeout(() => {
        this.timeout = null
        form.requestSubmit()
      }, delay)
    } else {
      form.requestSubmit()
    }
  }

  beforeFrameRender(event) {
    if (!this.hasPreserveFocusTarget) return

    const field = this.preserveFocusTarget
    if (document.activeElement !== field) return

    pendingFocus = { name: field.name, previousField: field }
  }

  restoreFocus() {
    if (!pendingFocus || !this.hasPreserveFocusTarget) return

    const field = this.preserveFocusTarget
    if (field.name !== pendingFocus.name) return

    const { previousField } = pendingFocus
    pendingFocus = null

    field.value = previousField.value
    field.focus()
    field.setSelectionRange(previousField.selectionStart, previousField.selectionEnd)

    if (field.value !== field.defaultValue) this.submit()
  }
}
