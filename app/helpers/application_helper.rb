module ApplicationHelper
  # Password reset needs outgoing email. Hide the link where none is set up.
  def password_reset_available?
    !Rails.env.production? || ENV["SMTP_ADDRESS"].present?
  end
end
