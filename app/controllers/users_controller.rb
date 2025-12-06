# frozen_string_literal: true

class UsersController < ApplicationController
  before_action :require_manager!, except: [:show]
  before_action :set_user, only: [:show, :stats]

  def index
    authorize User

    users = policy_scope(User)
    employees = users.employees.includes(:tasks)

    render inertia: "Users/Index", props: {
      employees: UserBlueprint.render_as_hash(employees, view: :with_stats)
    }
  end

  def show
    authorize @user

    render inertia: "Users/Show", props: {
      user: UserBlueprint.render_as_hash(@user, view: :with_stats),
      tasks: TaskBlueprint.render_as_hash(@user.tasks.eedf, current_user: current_user)
    }
  end

  def stats
    authorize @user, :stats?

    render json: {
      user: UserBlueprint.render_as_hash(@user, view: :minimal),
      stats: @user.task_stats
    }
  end

  private

  def set_user
    @user = User.find(params[:id])
  end
end
