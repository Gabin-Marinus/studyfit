class RegistrationsController < ApplicationController
  allow_unauthenticated_access
  rate_limit to: 5, within: 1.hour, only: :create,
             with: -> { redirect_to new_registration_path, alert: "Too many sign-ups from here. Try again in an hour." }

  def new
    redirect_to chats_path if authenticated?
    @user = User.new
  end

  def create
    @user = User.new(params.expect(user: [ :email_address, :password, :password_confirmation ]))
    if @user.save
      start_new_session_for @user
      redirect_to chats_path, notice: "Welcome to StudyFit. Start your interview whenever you're ready."
    else
      render :new, status: :unprocessable_content
    end
  end
end
