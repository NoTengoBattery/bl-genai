# frozen_string_literal: true

class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[new create]

  def new
    render inertia: "Auth/Login"
  end

  def create
    if user = User.find_by(email_address: params[:email_address])&.authenticate(params[:password])
      start_new_session_for(user)
      redirect_to after_login_path(user), notice: "Welcome back, #{user.name}!"
    else
      flash.now[:error] = "Invalid email or password."
      render inertia: "Auth/Login", props: { errors: { base: "Invalid email or password" } }
    end
  end

  def destroy
    terminate_session
    redirect_to login_path, notice: "You have been logged out."
  end

  private

  def after_login_path(user)
    user.manager? ? manager_dashboard_path : employee_dashboard_path
  end
end
