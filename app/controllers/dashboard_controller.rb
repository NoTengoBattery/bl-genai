# frozen_string_literal: true

class DashboardController < ApplicationController
  def manager
    require_manager!

    employees = User.employees.includes(:tasks)

    # Get employee stats
    employee_stats = employees.map do |employee|
      {
        user: UserBlueprint.render_as_hash(employee, view: :minimal),
        stats: employee.task_stats
      }
    end

    # Get all tasks with optional date filtering
    tasks = Task.includes(:user).eedf

    if params[:start_date].present? && params[:end_date].present?
      tasks = tasks.in_range(
        Time.zone.parse(params[:start_date]),
        Time.zone.parse(params[:end_date])
      )
    end

    if params[:user_id].present?
      tasks = tasks.where(user_id: params[:user_id])
    end

    render inertia: "Dashboard/Manager", props: {
      employees: UserBlueprint.render_as_hash(employees, view: :minimal),
      employee_stats: employee_stats,
      tasks: TaskBlueprint.render_as_hash(tasks, view: :with_user, current_user: current_user),
      filters: {
        start_date: params[:start_date],
        end_date: params[:end_date],
        user_id: params[:user_id]
      }
    }
  end

  def employee
    tasks = current_user.tasks.eedf

    render inertia: "Dashboard/Employee", props: {
      tasks: TaskBlueprint.render_as_hash(tasks, current_user: current_user),
      stats: current_user.task_stats
    }
  end

  def home
    if current_user.manager?
      redirect_to manager_dashboard_path
    else
      redirect_to employee_dashboard_path
    end
  end
end
