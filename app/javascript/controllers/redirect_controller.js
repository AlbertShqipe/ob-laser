import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="redirect"
export default class extends Controller {
  connect() {
    setTimeout(() => {
      // Keeps the ad-click code (gclid) that Google Ads adds to the address
      window.location.href = "/macchinario_laser_808_1064" + window.location.search;
    }, 3000); // Redirect after 3 seconds
  }
}
