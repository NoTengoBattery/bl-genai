# frozen_string_literal: true

# Executive Flow - Seed Data
# This creates demo users and tasks for testing

puts "🌱 Seeding Executive Flow database..."

# Clear existing data
puts "  Clearing existing data..."
Task.destroy_all
Session.destroy_all
User.destroy_all

# Create Manager
puts "  Creating manager..."
manager = User.create!(
  email_address: "manager@example.com",
  password: "password123",
  name: "Sarah Johnson",
  role: :manager
)

# Create Employees
puts "  Creating employees..."
employees = [
  User.create!(
    email_address: "employee@example.com",
    password: "password123",
    name: "John Smith",
    role: :employee
  ),
  User.create!(
    email_address: "alice@example.com",
    password: "password123",
    name: "Alice Williams",
    role: :employee
  ),
  User.create!(
    email_address: "bob@example.com",
    password: "password123",
    name: "Bob Martinez",
    role: :employee
  )
]

# Create Tasks for each employee
puts "  Creating tasks..."

# Helper to create non-overlapping tasks
def create_task(user, title, description, start_offset, duration_hours, status: :pending)
  task = Task.new(
    user: user,
    title: title,
    description: description,
    start_time: Time.current + start_offset,
    end_time: Time.current + start_offset + duration_hours.hours,
    status: status
  )
  task.save!(validate: status == :pending)
  task
end

def create_past_task(user, title, description, start_offset_ago, duration_hours, status:)
  task = Task.new(
    user: user,
    title: title,
    description: description,
    start_time: start_offset_ago.ago,
    end_time: start_offset_ago.ago + duration_hours.hours,
    status: status
  )
  # Skip overlap validation for past tasks
  task.save!(validate: false)
  task
end

# Tasks for John Smith
john = employees[0]

# Upcoming tasks
create_task(john, "Code Review: Authentication Module", "Review PR #145 for the new authentication flow", 1.hour, 1)
create_task(john, "Sprint Planning Meeting", "Prepare and participate in sprint planning", 3.hours, 2)
create_task(john, "API Documentation Update", "Update API docs for new endpoints", 1.day, 3)

# Past completed task
create_past_task(john, "Deploy v2.1.0 to staging", "Deploy the latest release to staging environment", 5.hours, 1, status: :completed)

# Overdue task (expired)
create_past_task(john, "Bug fix: Login redirect issue", "Fix the redirect loop on login page", 3.hours, 1, status: :pending)

# Tasks for Alice Williams
alice = employees[1]

create_task(alice, "Design System Review", "Review and update design system components", 2.hours, 2)
create_task(alice, "Client Presentation Prep", "Prepare slides for Q4 client presentation", 5.hours, 3)
create_task(alice, "UX Research Analysis", "Analyze user feedback from latest survey", 1.day + 2.hours, 4)

create_past_task(alice, "Wireframe approval", "Get wireframes approved by stakeholders", 6.hours, 1, status: :completed)
create_past_task(alice, "Update brand guidelines", "Update brand guidelines document", 8.hours, 1, status: :completed)

# Tasks for Bob Martinez
bob = employees[2]

create_task(bob, "Database Optimization", "Optimize slow queries in reports module", 30.minutes, 2)
create_task(bob, "Security Audit Review", "Review results from security audit", 4.hours, 1)
create_task(bob, "Infrastructure Cost Analysis", "Analyze cloud infrastructure costs for Q4", 1.day + 4.hours, 2)

create_past_task(bob, "Server migration planning", "Plan the server migration strategy", 6.hours, 2, status: :pending)
create_past_task(bob, "Setup monitoring alerts", "Configure monitoring alerts for production", 10.hours, 1, status: :completed)

puts "✅ Seeding completed!"
puts ""
puts "📊 Summary:"
puts "   - Users: #{User.count} (#{User.managers.count} manager, #{User.employees.count} employees)"
puts "   - Tasks: #{Task.count} (#{Task.pending.count} pending, #{Task.completed.count} completed)"
puts "   - Overdue: #{Task.overdue.count}"
puts ""
puts "🔑 Login Credentials:"
puts "   Manager: manager@example.com / password123"
puts "   Employee: employee@example.com / password123"
puts ""
