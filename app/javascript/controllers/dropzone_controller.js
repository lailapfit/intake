import { Controller } from "@hotwired/stimulus"

// "Drop CSV here or browse" — assigns dropped files to the hidden file input.
export default class extends Controller {
  static targets = ["filename", "input"]

  dragover(event) {
    event.preventDefault()
  }

  drop(event) {
    event.preventDefault()
    this.inputTarget.files = event.dataTransfer.files
    this.showName()
  }

  showName() {
    this.filenameTarget.textContent = this.inputTarget.files[0]?.name ?? ""
  }
}
