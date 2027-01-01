import { Controller } from "@hotwired/stimulus"

const KEY = "cookie-consent"
const MAX_AGE = 180 * 24 * 60 * 60 * 1000 // ask again after 6 months

// Connects to data-controller="consent"
// The Google Ads tag is loaded only after the visitor accepts.
export default class extends Controller {
  static targets = ["banner"]
  static values = { tagId: String, ask: Boolean }

  connect() {
    const choice = this.choice;
    if (choice === "accepted") this.loadTag();
    this.bannerTarget.hidden = choice !== null || !this.askValue;
  }

  accept() {
    this.save("accepted");
    this.bannerTarget.hidden = true;
    this.loadTag();
  }

  reject() {
    this.save("rejected");
    this.bannerTarget.hidden = true;
    this.deleteAdCookies();
    // A tag that is already running can only be fully stopped by reloading
    if (window.adsTagLoaded) window.location.reload();
  }

  // "Preferenze cookie" in the footer
  open() {
    this.bannerTarget.hidden = false;
    this.bannerTarget.focus();
  }

  loadTag() {
    if (window.adsTagLoaded) return;
    window.adsTagLoaded = true;

    window.dataLayer = window.dataLayer || [];
    window.gtag = function () { window.dataLayer.push(arguments); };
    window.gtag("consent", "default", {
      ad_storage: "granted",
      ad_user_data: "granted",
      ad_personalization: "granted",
      analytics_storage: "denied"
    });
    window.gtag("js", new Date());
    window.gtag("config", this.tagIdValue);

    const script = document.createElement("script");
    script.async = true;
    script.src = `https://www.googletagmanager.com/gtag/js?id=${this.tagIdValue}`;
    document.head.append(script);
  }

  deleteAdCookies() {
    const host = window.location.hostname;
    const domains = ["", `; domain=${host}`, `; domain=.${host.replace(/^www\./, "")}`];
    document.cookie.split("; ").map((cookie) => cookie.split("=")[0])
      .filter((name) => name.startsWith("_gcl_"))
      .forEach((name) => domains.forEach((domain) => {
        document.cookie = `${name}=; path=/; max-age=0${domain}`;
      }));
  }

  get choice() {
    try {
      const saved = JSON.parse(localStorage.getItem(KEY));
      return saved && Date.now() - saved.at < MAX_AGE ? saved.choice : null;
    } catch {
      return null;
    }
  }

  save(choice) {
    try {
      localStorage.setItem(KEY, JSON.stringify({ choice, at: Date.now() }));
    } catch {
      // Storage blocked by the browser: the banner will simply ask again
    }
  }
}
