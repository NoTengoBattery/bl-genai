# frozen_string_literal: true

class Task < ApplicationRecord
  belongs_to :user

  # Enums
  enum :status, { pending: "pending", completed: "completed" }, prefix: true

  # Validations
  validates :title, presence: true
  validates :start_time, presence: true
  validates :end_time, presence: true
  validate :end_time_after_start_time
  validate :no_overlapping_tasks, on: :create
  validate :no_overlapping_tasks_on_update, on: :update

  # Scopes
  # EEDF (Earliest Eligible Deadline First) - tasks ending sooner appear first
  scope :eedf, -> { order(end_time: :asc) }
  scope :pending, -> { where(status: :pending) }
  scope :completed, -> { where(status: :completed) }
  scope :overdue, -> { pending.where("end_time < ?", Time.current) }
  scope :upcoming, -> { pending.where("end_time >= ?", Time.current) }
  scope :for_user, ->(user) { where(user: user) }

  # Date range filtering for managers
  scope :in_range, ->(start_date, end_date) {
    where("start_time >= ? AND end_time <= ?", start_date, end_date)
  }

  scope :overlapping, ->(start_time, end_time, user_id, exclude_id = nil) {
    query = where(user_id: user_id)
             .where("start_time < ? AND end_time > ?", end_time, start_time)
    query = query.where.not(id: exclude_id) if exclude_id
    query
  }

  # Helper methods
  def expired?
    Time.current > end_time
  end

  def duration_minutes
    ((end_time - start_time) / 60).to_i
  end

  def can_complete?(by_user)
    return false if expired? && by_user.employee?
    return false if status_completed?

    true
  end

  private

  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?

    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end

  # Exclusive Assignment Validation (No Overlap)
  # This validates that the new task's time range does not overlap with any existing task
  # for the specific user. Two time ranges overlap if:
  # - Range A (start_a, end_a) and Range B (start_b, end_b) overlap when:
  #   start_a < end_b AND end_a > start_b
  def no_overlapping_tasks
    return if user_id.blank? || start_time.blank? || end_time.blank?

    overlapping_tasks = Task.overlapping(start_time, end_time, user_id)

    if overlapping_tasks.exists?
      errors.add(:base, "Task time slot overlaps with an existing task for this employee")
    end
  end

  def no_overlapping_tasks_on_update
    return if user_id.blank? || start_time.blank? || end_time.blank?

    overlapping_tasks = Task.overlapping(start_time, end_time, user_id, id)

    if overlapping_tasks.exists?
      errors.add(:base, "Task time slot overlaps with an existing task for this employee")
    end
  end
end
