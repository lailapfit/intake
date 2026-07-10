import { Controller } from "@hotwired/stimulus"

// Debounced form auto-submit for search inputs and filter selects.
export default class extends Controller {
  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.element.requestSubmit(), 200)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
