# frozen_string_literal: true

module Tasks
  # Custom error for expired tasks
  class TaskExpiredError < StandardError
    def initialize(msg = "Cannot complete an expired task. Please contact your manager to reschedule.")
      super
    end
  end

  # Service object for completing tasks with expiration validation
  # Implements the Expiration Immutability business rule
  class CompleteTaskService < ::ApplicationService
    attr_reader :task, :user

    def initialize(task:, user:)
      @task = task
      @user = user
    end

    def call
      validate_ownership!
      validate_not_already_completed!
      validate_not_expired!

      task.update!(status: :completed)
      task
    end

    private

    def validate_ownership!
      unless task.user_id == user.id || user.manager?
        raise Pundit::NotAuthorizedError, "You can only complete your own tasks"
      end
    end

    def validate_not_already_completed!
      if task.status_completed?
        raise ArgumentError, "Task is already completed"
      end
    end

    def validate_not_expired!
      # Managers can complete expired tasks (reschedule or mark complete)
      # Employees cannot complete expired tasks (Expiration Immutability rule)
      if task.expired? && user.employee?
        raise TaskExpiredError
      end
    end
  end
end
