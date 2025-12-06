# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  # Managers can view all users (for task assignment)
  # Employees can only view themselves
  def index?
    user.manager?
  end

  def show?
    return true if user.manager?

    record.id == user.id
  end

  # Users can't be created through the API (registration handled separately)
  def create?
    false
  end

  def update?
    return true if user.manager?

    record.id == user.id
  end

  def destroy?
    user.manager?
  end

  # View employee stats (managers only)
  def stats?
    user.manager?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user.manager?
        scope.all
      else
        scope.where(id: user.id)
      end
    end
  end
end
