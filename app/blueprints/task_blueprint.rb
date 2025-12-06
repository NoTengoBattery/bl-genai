# frozen_string_literal: true

class TaskBlueprint < Blueprinter::Base
  identifier :id

  fields :title, :description, :status

  # Format dates as ISO 8601
  field :start_time do |task|
    task.start_time.iso8601
  end

  field :end_time do |task|
    task.end_time.iso8601
  end

  field :created_at do |task|
    task.created_at.iso8601
  end

  field :updated_at do |task|
    task.updated_at.iso8601
  end

  # Calculated fields
  field :expired do |task|
    task.expired?
  end

  field :duration_minutes do |task|
    task.duration_minutes
  end

  field :can_complete do |task, options|
    user = options[:current_user]
    user ? task.can_complete?(user) : false
  end

  # Extended view with user info (for managers)
  view :with_user do
    association :user, blueprint: UserBlueprint, view: :minimal
  end

  # Minimal view for lists
  view :minimal do
    fields :title, :status

    field :start_time do |task|
      task.start_time.iso8601
    end

    field :end_time do |task|
      task.end_time.iso8601
    end

    field :expired do |task|
      task.expired?
    end
  end
end
