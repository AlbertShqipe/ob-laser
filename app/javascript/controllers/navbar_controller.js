import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="navbar"
export default class extends Controller {
  connect() {
    this.navbar = this.element.querySelector("#navbar");
    if (!this.navbar) return;

    this.update = () => {
      const opacity = Math.max(1 - window.scrollY / 50, 0); // Fades out over the first 50px
      this.navbar.style.opacity = opacity;
      // Once invisible it must not catch clicks meant for the page below
      this.navbar.style.visibility = opacity === 0 ? "hidden" : "visible";
    };
    window.addEventListener("scroll", this.update);
  }

  disconnect() {
    if (this.update) window.removeEventListener("scroll", this.update);
  }
}
