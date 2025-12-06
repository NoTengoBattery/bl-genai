# frozen_string_literal: true

class UserBlueprint < Blueprinter::Base
  identifier :id

  fields :email_address, :name, :role

  field :created_at do |user|
    user.created_at.iso8601
  end

  # Minimal view (for task associations)
  view :minimal do
    fields :name, :email_address
  end

  # Extended view with stats (for manager dashboard)
  view :with_stats do
    field :stats do |user|
      {
        total_scheduled: user.tasks.count,
        completed: user.tasks.where(status: :completed).count,
        overdue: user.overdue_tasks.count,
        total_overdue_minutes: user.total_overdue_minutes,
        completion_rate: user.completion_rate
      }
    end
  end

  # Full view for current user
  view :current_user do
    fields :email_address, :name, :role

    field :created_at do |user|
      user.created_at.iso8601
    end
  end
end
