# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  has_many :sessions, dependent: :destroy
  has_many :tasks, dependent: :destroy

  # Validations
  validates :email_address, presence: true,
                            uniqueness: { case_sensitive: false },
                            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :role, presence: true

  # Enums
  enum :role, { manager: "manager", employee: "employee" }, prefix: true

  # Normalizations
  normalizes :email_address, with: ->(e) { e.strip.downcase }

  # Scopes
  scope :employees, -> { where(role: :employee) }
  scope :managers, -> { where(role: :manager) }

  # Role helper methods
  def manager?
    role_manager?
  end

  def employee?
    role_employee?
  end

  # Stats for managers to view employee performance
  def task_stats
    {
      total_scheduled: tasks.count,
      completed: tasks.where(status: :completed).count,
      overdue: overdue_tasks.count,
      total_overdue_minutes: total_overdue_minutes,
      completion_rate: completion_rate
    }
  end

  def overdue_tasks
    tasks.where(status: :pending).where("end_time < ?", Time.current)
  end

  def total_overdue_minutes
    overdue_tasks.sum("EXTRACT(EPOCH FROM (end_time - start_time)) / 60").to_i
  end

  def completion_rate
    total = tasks.count
    return 0.0 if total.zero?

    (tasks.where(status: :completed).count.to_f / total * 100).round(2)
  end
end
