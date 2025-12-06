# Executive Flow

A **Time-Blocking Task Management System** built with Rails 8, React, and Inertia.js. This application implements a strict time-blocking policy for managing employee workloads, preventing burnout and ensuring delivery.

## 🎯 Features

### For Managers
- **Full CRUD Access**: Create, view, update, and delete tasks for any employee
- **Employee Performance Dashboard**: View completion rates, overdue tasks, and total overdue time
- **Date Range Filtering**: Filter tasks by specific time ranges (e.g., "Next Week's Workload")
- **Task Rescheduling**: Reschedule even past-due tasks into the future

### For Employees
- **Personal Task View**: View only their own assigned tasks (Closed Platform)
- **EEDF Sorting**: Tasks sorted by Earliest Eligible Deadline First algorithm
- **Task Completion**: Mark tasks as completed (before deadline only)
- **Visual Feedback**: Clear indication of expired/locked tasks

### Business Rules Implemented
1. **Exclusive Assignment (No Overlap)**: Employees cannot have overlapping task time slots
2. **Automatic Prioritization (EEDF)**: Tasks sorted by end time (earliest deadline first)
3. **Expiration Immutability**: Employees cannot complete tasks after their deadline
4. **Closed Platform**: Employees can only see their own tasks, no guest access

## 🛠 Tech Stack

- **Backend**: Ruby 3.4, Rails 8.1, PostgreSQL
- **Authentication**: Rails 8 Native Authentication (bcrypt)
- **Authorization**: Pundit
- **Serialization**: Blueprinter
- **Frontend**: React 19, TypeScript, Vite, TailwindCSS 4
- **Integration**: Inertia.js (Server-side routing with React SPA experience)
- **Testing**: RSpec, FactoryBot, Shoulda Matchers

## 📁 Project Structure

```
app/
├── blueprints/           # Blueprinter serializers
│   ├── task_blueprint.rb
│   └── user_blueprint.rb
├── controllers/
│   ├── application_controller.rb
│   ├── dashboard_controller.rb
│   ├── sessions_controller.rb
│   ├── tasks_controller.rb
│   └── users_controller.rb
├── frontend/             # React frontend (Vite)
│   ├── components/
│   │   ├── Layout.tsx
│   │   ├── TaskCard.tsx
│   │   ├── TaskForm.tsx
│   │   └── StatsTable.tsx
│   ├── pages/
│   │   ├── Auth/Login.tsx
│   │   ├── Dashboard/Manager.tsx
│   │   ├── Dashboard/Employee.tsx
│   │   └── ...
│   ├── styles/
│   │   └── application.css
│   └── types/
│       └── index.ts
├── models/
│   ├── current.rb
│   ├── session.rb
│   ├── task.rb
│   └── user.rb
├── policies/             # Pundit authorization
│   ├── application_policy.rb
│   ├── task_policy.rb
│   └── user_policy.rb
└── services/             # Clean Architecture service objects
    ├── base.rb
    └── tasks/
        ├── create_task_service.rb
        └── complete_task_service.rb
```

## 🚀 Getting Started

### Prerequisites

- Ruby 3.4.x
- Node.js 24.x
- PostgreSQL 14+
- pnpm (recommended) or npm

### Installation

1. **Clone the repository**
   ```bash
   cd executive_flow
   ```

2. **Install Ruby dependencies**
   ```bash
   bundle install
   ```

3. **Install JavaScript dependencies**
   ```bash
   pnpm install
   ```

4. **Setup database**
   ```bash
   bin/rails db:create db:migrate db:seed
   ```

5. **Start the development servers**
   ```bash
   bin/dev
   ```
   This starts both Rails and Vite servers using Foreman.

6. **Open the application**
   Visit http://localhost:3000

### Demo Credentials

| Role     | Email                  | Password    |
|----------|------------------------|-------------|
| Manager  | manager@example.com    | password123 |
| Employee | employee@example.com   | password123 |
| Employee | alice@example.com      | password123 |
| Employee | bob@example.com        | password123 |

## 🧪 Testing

Run the test suite:

```bash
bundle exec rspec
```

Run specific tests:

```bash
# Model specs
bundle exec rspec spec/models/

# Service specs
bundle exec rspec spec/services/

# Overlap validation tests
bundle exec rspec spec/models/task_spec.rb -e "Overlap Validation"
```

## 🏗 Architecture

### Overlap Validation (Exclusive Assignment)

The overlap validation is implemented efficiently using a database query that checks for conflicting time ranges:

```ruby
# Two time ranges (A and B) overlap when:
# A.start < B.end AND A.end > B.start

scope :overlapping, ->(start_time, end_time, user_id, exclude_id = nil) {
  query = where(user_id: user_id)
           .where("start_time < ? AND end_time > ?", end_time, start_time)
  query = query.where.not(id: exclude_id) if exclude_id
  query
}
```

This query is indexed for performance:
```ruby
add_index :tasks, [:user_id, :start_time, :end_time], name: "index_tasks_on_user_time_range"
```

### EEDF (Earliest Eligible Deadline First)

Tasks are sorted using a simple scope:
```ruby
scope :eedf, -> { order(end_time: :asc) }
```

This is indexed for efficient retrieval:
```ruby
add_index :tasks, [:user_id, :end_time], name: "index_tasks_on_user_eedf"
```

### Service Objects (Clean Architecture)

Business logic is encapsulated in service objects:

- **CreateTaskService**: Validates manager role, employee assignment, and overlap before creation
- **CompleteTaskService**: Enforces expiration immutability rule for employees

## 📝 API Endpoints

| Method | Path                       | Description                    | Access    |
|--------|----------------------------|--------------------------------|-----------|
| GET    | /login                     | Login page                     | Public    |
| POST   | /login                     | Authenticate user              | Public    |
| DELETE | /logout                    | Logout                         | Auth      |
| GET    | /dashboard/manager         | Manager dashboard              | Manager   |
| GET    | /dashboard/employee        | Employee dashboard             | Employee  |
| GET    | /tasks                     | List tasks                     | Auth      |
| POST   | /tasks                     | Create task                    | Manager   |
| GET    | /tasks/:id                 | View task                      | Auth*     |
| PATCH  | /tasks/:id                 | Update task                    | Auth*     |
| DELETE | /tasks/:id                 | Delete task                    | Manager   |
| PATCH  | /tasks/:id/complete        | Mark task complete             | Auth*     |
| GET    | /users                     | List employees                 | Manager   |
| GET    | /users/:id                 | View employee details          | Manager   |

*Auth with ownership check for employees

## 📄 License

This project is proprietary software developed for Ballast Lane Applications.

---

Built with ❤️ using Rails 8, React, and Inertia.js
