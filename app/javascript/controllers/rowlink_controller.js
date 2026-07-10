import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Makes a whole table row navigate like a link. CSS-only stretched links don't work
// here: position:relative on <tr> is undefined per CSS 2.1 and Chrome ignores it.
// Real links/buttons inside the row, modified clicks, and text selection keep their
// native behavior.
export default class extends Controller {
  static values = { url: String }

  visit(event) {
    if (event.target.closest("a, button")) return
    if (event.metaKey || event.ctrlKey || event.shiftKey) return
    if (window.getSelection().toString() !== "") return

    Turbo.visit(this.urlValue)
  }
}
