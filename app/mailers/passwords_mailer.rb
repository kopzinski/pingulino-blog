class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: "Troque sua senha do painel do Pingulino", to: user.email_address
  end
end
