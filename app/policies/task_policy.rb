# frozen_string_literal: true

class TaskPolicy < ApplicationPolicy
  # Managers can view all tasks, Employees can only view their own
  def index?
    user.present?
  end

  # Managers can view any task, Employees can only view their own
  def show?
    return true if user.manager?

    record.user_id == user.id
  end

  # Only Managers can create tasks
  def create?
    user.manager?
  end

  # Managers can update any task (for rescheduling)
  # Employees can only update status (complete) on their own non-expired tasks
  def update?
    return true if user.manager?

    record.user_id == user.id
  end

  # Only Managers can delete tasks
  def destroy?
    user.manager?
  end

  # Custom action for completing tasks
  def complete?
    return true if user.manager?

    record.user_id == user.id && !record.expired?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.manager?
        scope.all
      else
        # Employees can only see their own tasks (Closed Platform rule)
        scope.where(user_id: user.id)
      end
    end
  end
end
