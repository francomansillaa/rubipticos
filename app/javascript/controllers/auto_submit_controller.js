import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  submit() {
    const form = this.element.form ?? this.element
    form.requestSubmit()
  }
}
