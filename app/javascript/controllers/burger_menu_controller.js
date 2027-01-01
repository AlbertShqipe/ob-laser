import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="burger-menu"
export default class extends Controller {
  connect() {
    this.button = this.element.querySelector(".burger-menu");
    this.menu = this.element.querySelector(".menu");
    if (!this.button || !this.menu) return;

    this.button.addEventListener("click", () => this.toggle(!this.menu.classList.contains("open")));
    this.menu.querySelectorAll("a").forEach((link) => {
      link.addEventListener("click", () => this.toggle(false));
    });
    this.element.addEventListener("keydown", (event) => {
      if (event.key === "Escape") this.toggle(false);
    });
  }

  toggle(open) {
    this.button.classList.toggle("active", open);
    this.button.setAttribute("aria-expanded", open);
    this.menu.classList.toggle("open", open);
  }
}
