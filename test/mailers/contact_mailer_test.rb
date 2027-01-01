require "test_helper"

class ContactMailerTest < ActionMailer::TestCase
  test "replying to an enquiry goes to the customer" do
    mail = ContactMailer.contact_email("Anna", "anna@example.com", "123", "Centro", "Roma", "Ciao")
    assert_equal ["anna@example.com"], mail.reply_to
  end

  test "both emails show the brand name as sender" do
    [
      ContactMailer.contact_email("Anna", "anna@example.com", "123", "Centro", "Roma", "Ciao"),
      ContactMailer.confirmation_email("Anna", "anna@example.com")
    ].each { |mail| assert_equal "OB Laser <no-reply@oblaser.it>", mail[:from].to_s }
  end

  test "confirmation goes only to the customer" do
    mail = ContactMailer.confirmation_email("Anna", "anna@example.com")
    assert_equal [["anna@example.com"], nil, nil], [mail.to, mail.cc, mail.bcc]
  end
end
