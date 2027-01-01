require "net/smtp"

class ContactController < ApplicationController
  REQUIRED_FIELDS = {
    name: "nome e cognome",
    email: "email",
    phone: "telefono",
    company: "nome dell'azienda",
    city: "città",
    message: "messaggio"
  }.freeze

  MAIL_ERRORS = [
    Net::SMTPError, Net::OpenTimeout, Net::ReadTimeout,
    SocketError, SystemCallError, IOError, OpenSSL::SSL::SSLError
  ].freeze

  rate_limit to: 10, within: 10.minutes, only: :send_email, with: -> {
    show_error("Hai inviato troppi messaggi in poco tempo. Riprova tra qualche minuto.", :too_many_requests)
  }

  def send_email
    # Hidden field that people never see: only bots fill it in.
    if params[:contact_ref].present?
      logger.warn "Contact form: submission dropped by the anti-spam field"
      return redirect_to macchinario_laser_808_1064_path
    end

    fields = contact_params
    missing = REQUIRED_FIELDS.select { |key, _| fields[key].blank? }.values

    if missing.any?
      return show_error("Compila tutti i campi richiesti: #{missing.join(', ')}.", :unprocessable_content)
    end

    unless fields[:email].match?(URI::MailTo::EMAIL_REGEXP) && fields[:email].match?(/\.[a-z0-9-]{2,}\z/i)
      return show_error("L'indirizzo email non sembra corretto. Controllalo e riprova.", :unprocessable_content)
    end

    begin
      ContactMailer.contact_email(*fields.values_at(*REQUIRED_FIELDS.keys)).deliver_now
    rescue *MAIL_ERRORS => e
      logger.error "Contact form: enquiry not sent (#{e.class}: #{e.message})"
      return show_error("Non siamo riusciti a inviare il messaggio. Riprova tra qualche minuto o scrivici su WhatsApp.", :service_unavailable)
    end

    flash[:contact_sent] = { "confirmation_to" => (fields[:email] if send_confirmation(fields)) }
    redirect_to macchinario_laser_808_1064_path, status: :see_other
  end

  private

  # The enquiry has already been sent, so a failure here must not look like one.
  def send_confirmation(fields)
    ContactMailer.confirmation_email(fields[:name], fields[:email]).deliver_now
    true
  rescue *MAIL_ERRORS => e
    logger.error "Contact form: confirmation not sent (#{e.class}: #{e.message})"
    false
  end

  # Renders the page again so that visitors keep what they typed.
  def show_error(text, status)
    @contact = contact_params
    flash.now[:alert] = text
    render "pages/macchinario_laser_808_1064", status: status
  end

  def contact_params
    REQUIRED_FIELDS.keys.index_with { |key| params[key].is_a?(String) ? params[key].strip : "" }
  end
end
