# frozen_string_literal: true

class TasksController < ApplicationController
  before_action :set_task, only: %i[show update destroy complete]

  def index
    authorize Task

    tasks = policy_scope(Task)

    # Date range filtering for managers
    if current_user.manager? && params[:start_date].present? && params[:end_date].present?
      tasks = tasks.in_range(
        Time.zone.parse(params[:start_date]),
        Time.zone.parse(params[:end_date])
      )
    end

    # Filter by employee for managers
    if current_user.manager? && params[:user_id].present?
      tasks = tasks.where(user_id: params[:user_id])
    end

    # Apply EEDF sorting (Earliest Eligible Deadline First)
    tasks = tasks.eedf

    render inertia: "Tasks/Index", props: {
      tasks: TaskBlueprint.render_as_hash(tasks, view: current_user.manager? ? :with_user : :default, current_user: current_user),
      filters: {
        start_date: params[:start_date],
        end_date: params[:end_date],
        user_id: params[:user_id]
      }
    }
  end

  def show
    authorize @task

    render inertia: "Tasks/Show", props: {
      task: TaskBlueprint.render_as_hash(@task, view: :with_user, current_user: current_user)
    }
  end

  def create
    authorize Task

    assigned_user = User.find(task_params[:user_id])

    task = Tasks::CreateTaskService.call(
      user: current_user,
      assigned_to: assigned_user,
      params: task_params.except(:user_id)
    )

    redirect_to manager_dashboard_path, notice: "Task created successfully."
  rescue Tasks::TaskOverlapError => e
    redirect_back fallback_location: manager_dashboard_path, alert: e.message
  rescue ActiveRecord::RecordInvalid => e
    redirect_back fallback_location: manager_dashboard_path, alert: e.message
  end

  def update
    authorize @task

    # Check if this is a status update (completion) or full update
    if params[:task][:status] == "completed"
      complete
      return
    end

    Tasks::UpdateTaskService.call(
      task: @task,
      user: current_user,
      params: task_params
    )

    redirect_back fallback_location: manager_dashboard_path, notice: "Task updated successfully."
  rescue Tasks::TaskOverlapError => e
    redirect_back fallback_location: manager_dashboard_path, alert: e.message
  rescue Pundit::NotAuthorizedError => e
    redirect_back fallback_location: root_path, alert: e.message
  end

  def destroy
    authorize @task

    @task.destroy!
    redirect_to manager_dashboard_path, notice: "Task deleted successfully."
  end

  def complete
    authorize @task, :complete?

    Tasks::CompleteTaskService.call(task: @task, user: current_user)
    redirect_back fallback_location: root_path, notice: "Task marked as completed."
  rescue Tasks::TaskExpiredError => e
    redirect_back fallback_location: root_path, alert: e.message
  end

  private

  def set_task
    @task = Task.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :start_time, :end_time, :user_id, :status)
  end
end
