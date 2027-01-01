require "test_helper"

class ContactControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  FIELDS = { name: "Anna Rossi", email: "anna@example.com", phone: "123", company: "Centro", city: "Roma", message: "Ciao" }.freeze

  # Makes the chosen ContactMailer emails fail as if the mail server refused them
  class RefuseMail
    def self.delivering_email(mail)
      raise Net::SMTPFatalError, "550 refused" if mail.to.include?(@address)
    end

    def self.to(address)
      @address = address
      ActionMailer::Base.register_interceptor(self)
      yield
    ensure
      ActionMailer::Base.unregister_interceptor(self)
    end
  end

  test "sends both emails and shows the notice with the spam hint once" do
    assert_emails(2) { post send_email_contact_index_path, params: FIELDS }
    follow_redirect!
    assert_select ".site-notice[role=status]", /Messaggio inviato!.*anna@example\.com.*spam/m

    get macchinario_laser_808_1064_path
    assert_select ".site-notice", 0
  end

  test "missing field keeps what the visitor typed" do
    assert_no_emails { post send_email_contact_index_path, params: FIELDS.merge(city: " ") }
    assert_response :unprocessable_content
    assert_select ".site-notice-error[role=alert]", /città/
    assert_select "input[name=name][value='Anna Rossi']"
    assert_select "textarea[name=message]", "Ciao"
  end

  test "rejects an invalid email address" do
    ["anna@", "anna@example", "anna example.com"].each do |email|
      assert_no_emails { post send_email_contact_index_path, params: FIELDS.merge(email: email) }
      assert_response :unprocessable_content
    end
  end

  test "shows an error when the enquiry cannot be sent" do
    RefuseMail.to("ob.group22@icloud.com") { post send_email_contact_index_path, params: FIELDS }
    assert_response :service_unavailable
    assert_select ".site-notice-error", /WhatsApp/
    assert_select "textarea[name=message]", "Ciao"
  end

  test "does not promise a confirmation that was not sent" do
    RefuseMail.to("anna@example.com") { post send_email_contact_index_path, params: FIELDS }
    follow_redirect!
    assert_select ".site-notice", /Messaggio inviato!/
    assert_select ".site-notice-hint", 0
  end

  test "ignores bots that fill in the hidden field" do
    assert_no_emails { post send_email_contact_index_path, params: FIELDS.merge(contact_ref: "x") }
    follow_redirect!
    assert_select ".site-notice", 0
  end
end
