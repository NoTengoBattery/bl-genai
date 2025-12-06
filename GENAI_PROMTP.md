Act as a Senior Full Stack Engineer. I need you to generate a **Task Management API and Frontend** called "Executive Flow".

**Tech Stack:**
- **Backend:** Rails 8 (Native Authentication), Ruby 3.4, PostgreSQL 18.
- **Frontend:** Vite, Inertia.js, React, TailwindCSS.
- **Architecture:** Clean Architecture (Service Objects for business logic), Blueprinter for serialization, Pundit for authorization.
- **Testing:** RSpec, FactoryBot.

---

### CONTEXT: THE USER STORY
Implement the solution based strictly on the following requirements:

**Title:** The "Executive Flow" Time-Blocking System

**Narrative:**
"As the **Management** of a high-performance team, I need a centralized API to assign and monitor **Employee** workloads using strict time-blocking principles. Unlike standard to-do lists, this system must enforce execution slots to prevent burnout and ensure delivery.

**Actors & Roles:**
1.  **Manager:** The architect of the schedule. Has full CRUD access. Creates tasks, assigns them to specific time slots, and can reschedule them (even past due ones) into the future.
2.  **Employee:** The executor. Can only view their *own* assigned tasks and mark them as 'Completed'. They cannot create, delete, or reassign tasks.

**Critical Business Rules:**
1.  **Exclusive Assignment (No Overlap):** The system must enforce a strict *Time-Blocking* policy. An employee cannot be assigned two tasks that overlap in time (e.g., Task A: 10:00-11:00 and Task B: 10:30-11:30 is forbidden).
2.  **Automatic Prioritization (EEDF):** When an employee requests their task list, the system must sort them using the **Earliest Eligible Deadline First** algorithm (tasks ending sooner appear first) to ensure the most critical slots are addressed first.
3.  **Expiration Immutability:** A task's deadline is the *end* of its scheduled slot. Once this time has passed, the task becomes **Read-Only** for the Employee. They cannot mark it as complete retroactively; they must ask Management to reschedule it.
4.  **Closed Platform:** A strict privacy wall exists. Employees can never access other employees' calendars or stats. Guest access is prohibited.

**Manager Dashboard Requirements:**
* Management needs a high-level view of an employee's performance, including:
    * Tasks Completed vs. Scheduled.
    * Current Overdue Tasks.
    * **Total Overdue Time:** Sum of the duration of all missed tasks.
* Capability to filter tasks by specific time ranges (e.g., 'Next Week's Workload')."

---

### STEP 1: Database Schema (Migrations)
1.  **Users:** UUID, `email_address`, `password_digest`, `role` (enum: manager, employee).
2.  **Tasks:** UUID, `title`, `description`, `start_time` (datetime), `end_time` (datetime), `status` (enum: pending, completed), `user_id` (FK).
    -   *Constraint:* Ensure database-level indices for performant range queries.

### STEP 2: Models & Validation Logic
-   **Task Model:**
    -   Implement the **Exclusive Assignment** validation. You must validate that the new task's time range does not overlap with any existing task for that specific user.
    -   Implement the **Expiration Immutability** validation: Prevent updates to `status` by Employees if `Time.current > end_time`.
    -   Scope `eedf`: Order tasks by `end_time` ascending.

### STEP 3: Business Logic (Service Objects)
Create `CreateTaskService` and `CompleteTaskService`.
-   **CreateTaskService:** Handles the overlap check logic and creation.
-   **CompleteTaskService:** Validates if the task is expired before marking complete. If expired, raises a specific error (`TaskExpiredError`).

### STEP 4: Controllers & Serializers
-   **TasksController:**
    -   `index`: For Managers, list all (filterable by date range). For Employees, list strictly *own* tasks using the `eedf` scope.
    -   `create`: Managers only. Use Service.
    -   `update`: Handle status changes via Service.
-   **Blueprinter:** Create `TaskBlueprint` to format dates (ISO 8601) and expose calculated fields if necessary.

### STEP 5: Frontend (React + Tailwind)
-   **Manager Dashboard:** A view displaying the Employee Stats table (Total Overdue Time, Completion Rate) and a form to create/assign tasks.
-   **Employee Dashboard:** A list of cards sorted by EEDF.
    -   **Visual Feedback:** If a task is expired, the "Complete" button must be disabled and the card style should indicate "Missed/Locked".

### STEP 6: Testing (RSpec)
-   **Model Spec:** Specifically test the **Overlap Validation** (create two tasks that collide and ensure the second is invalid).
-   **Service Spec:** Test `CompleteTaskService` fails when trying to complete an expired task.

---

**Output Requirements:**
Provide the code for the Migrations, Models, Services, Policies (Pundit), and the React Dashboards. Explain how the "Overlap Validation" is implemented efficiently.