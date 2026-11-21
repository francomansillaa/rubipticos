import { Controller } from "@hotwired/stimulus"

let pendingFocus = null

export default class extends Controller {
  static targets = [ "preserveFocus" ]
  static values = { debounce: { type: Number, default: 0 } }

  connect() {
    this.boundBeforeFrameRender = this.beforeFrameRender.bind(this)
    document.addEventListener("turbo:before-frame-render", this.boundBeforeFrameRender)
    this.restoreFocus()
  }

  disconnect() {
    document.removeEventListener("turbo:before-frame-render", this.boundBeforeFrameRender)
    if (this.timeout) clearTimeout(this.timeout)
  }

  submit() {
    const form = this.element.form ?? this.element

    if (this.timeout) clearTimeout(this.timeout)

    if (this.debounceValue > 0) {
      this.timeout = setTimeout(() => {
        this.timeout = null
        form.requestSubmit()
      }, this.debounceValue)
    } else {
      form.requestSubmit()
    }
  }

  beforeFrameRender(event) {
    if (!this.hasPreserveFocusTarget) return

    const field = this.preserveFocusTarget
    if (document.activeElement !== field) return

    const newField = event.detail.newFrame.querySelector(`[name="${field.name}"]`)
    if (newField) newField.value = field.value

    pendingFocus = { name: field.name, selectionStart: field.selectionStart, selectionEnd: field.selectionEnd, pendingSubmit: !!this.timeout }
  }

  restoreFocus() {
    if (!pendingFocus || !this.hasPreserveFocusTarget) return

    const field = this.preserveFocusTarget
    if (field.name !== pendingFocus.name) return

    const { selectionStart, selectionEnd, pendingSubmit } = pendingFocus
    pendingFocus = null
    field.focus()
    field.setSelectionRange(selectionStart, selectionEnd)

    if (pendingSubmit) this.submit()
  }
}
