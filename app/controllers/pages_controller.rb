class PagesController < ApplicationController
  skip_after_action :verify_authorized
  skip_after_action :verify_policy_scoped

  def home
    if current_user.admin?
      redirect_to employees_path
    else
      redirect_to bills_path
    end
  end
end
