class PagesController < ApplicationController
  allow_unauthenticated_access

  def home
    resume_session
  end
end
