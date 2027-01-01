require "test_helper"

# Nothing may load from other servers before the visitor accepts cookies.
# The Google Ads tag is added later, in consent_controller.js.
class PagesControllerTest < ActionDispatch::IntegrationTest
  test "pages load nothing from other servers" do
    [root_path, macchinario_laser_808_1064_path, cookie_path].each do |path|
      get path
      assert_response :success
      urls = css_select("script[src], img[src], iframe[src]").map { |e| e["src"] } +
             css_select("link[href]").map { |e| e["href"] } +
             JSON.parse(css_select("script[type=importmap]").text)["imports"].values
      external = urls.reject { |url| url.start_with?("/", "data:") && !url.start_with?("//") }
      assert_empty external, "#{path} loads external files"
      assert_no_match(/googletagmanager/, response.body)
      assert_select ".cookie-banner[hidden]" do
        assert_select "button", "Rifiuta"
        assert_select "button", "Accetta"
      end
    end
  end

  test "shared links have a title, description and absolute image" do
    get root_path
    %w[og:title og:description].each { |name| assert_select "meta[property='#{name}'][content]:not([content=''])" }
    image = css_select("meta[property='og:image']").first["content"]
    assert_match %r{\Ahttps?://[^/]+/assets/og-image-\h+\.png\z}, image
  end

  test "stylesheets load nothing from other servers" do
    %w[application.css swiper-bundle.min.css].each do |name|
      css = Rails.application.assets[name].to_s
      assert_no_match(%r{url\(\s*["']?(https?:)?//}, css, name)
      assert_no_match(/@import/, css, name)
    end
  end
end
