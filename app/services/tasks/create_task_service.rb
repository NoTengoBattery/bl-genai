# frozen_string_literal: true

module Tasks
  # Custom error for task overlap violations
  class TaskOverlapError < StandardError
    def initialize(msg = "Task time slot overlaps with an existing task for this employee")
      super
    end
  end

  # Service object for creating tasks with overlap validation
  # Implements Clean Architecture by encapsulating task creation business logic
  class CreateTaskService < ::ApplicationService
    attr_reader :user, :params, :assigned_to

    def initialize(user:, assigned_to:, params:)
      @user = user
      @assigned_to = assigned_to
      @params = params
    end

    def call
      validate_manager_role!
      validate_assigned_user!

      task = build_task
      validate_no_overlap!(task)

      task.save!
      task
    end

    private

    def validate_manager_role!
      unless user.manager?
        raise Pundit::NotAuthorizedError, "Only managers can create tasks"
      end
    end

    def validate_assigned_user!
      unless assigned_to.is_a?(User) && assigned_to.employee?
        raise ArgumentError, "Tasks can only be assigned to employees"
      end
    end

    def build_task
      assigned_to.tasks.build(
        title: params[:title],
        description: params[:description],
        start_time: params[:start_time],
        end_time: params[:end_time],
        status: :pending
      )
    end

    def validate_no_overlap!(task)
      overlapping = Task.overlapping(
        task.start_time,
        task.end_time,
        task.user_id
      )

      if overlapping.exists?
        raise TaskOverlapError
      end
    end
  end
end
