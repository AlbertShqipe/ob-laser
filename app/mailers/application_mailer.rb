class ApplicationMailer < ActionMailer::Base
  default from: email_address_with_name("no-reply@oblaser.it", "OB Laser")
  layout "mailer"
end
