import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="notice"
export default class extends Controller {
  connect() {
    // Moves screen reader and keyboard users to the message
    this.element.focus({ preventScroll: true });
  }

  close() {
    this.element.remove();
  }
}
