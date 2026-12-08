import { Controller } from "@hotwired/stimulus"

// Las secciones completas llegan plegadas desde el servidor. Si la persona
// abre o cierra una a mano, se respeta su elección cuando la página se
// refresca (morph) después de tildar algo.
export default class extends Controller {
  connect() {
    this.keep = this.keep.bind(this)
    this.element.addEventListener("turbo:before-morph-attribute", this.keep)
  }

  disconnect() {
    this.element.removeEventListener("turbo:before-morph-attribute", this.keep)
  }

  userToggled() {
    this.touched = true
  }

  keep(event) {
    if (this.touched && event.target === this.element && event.detail.attributeName === "open") {
      event.preventDefault()
    }
  }
}
