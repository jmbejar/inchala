import { Controller } from "@hotwired/stimulus"

// Envía el formulario apenas cambia un campo (tics, agua, observaciones).
export default class extends Controller {
  submit() {
    this.element.requestSubmit()
  }
}
