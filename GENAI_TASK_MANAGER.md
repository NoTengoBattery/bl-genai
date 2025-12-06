# Generative AI Exercise: "Executive Flow" Task Manager

This document outlines the process, prompt, and critical analysis of the AI-generated solution for the Task Management System requirement.

## 1. The Context (User Story)

To ensure the AI generated a robust, non-trivial solution, I created a User Story based on strict **Time-Blocking** principles rather than a simple CRUD list.

**User Story:** “The Executive Flow System”  
**Core Constraint:** The system must enforce an **Exclusive Assignment** policy (no overlapping assignments per employee) and implement an **Earliest Eligible Deadline First (EEDF)** sorting algorithm. Tasks become read-only once their execution slot expires.

## 2. The Prompt Engineering

I used a “Role-Based” prompt structure with explicit constraints on architecture (Clean Architecture) and database schema.

**Tool Used:** GitHub Copilot / ChatGPT 4o  
**Prompt Summary:**

Act as a Senior Full Stack Engineer. Generate a **Task Management API and Frontend** called “Executive Flow”.

- **Tech Stack**
    - **Backend:** Rails 8 (Native Authentication), Ruby 3.4, PostgreSQL 18  
    - **Frontend:** Vite, Inertia.js, React, TailwindCSS  
    - **Architecture:** Clean Architecture (Service Objects for business logic), Blueprinter for serialization, Pundit for authorization

- **Key Constraints:** Exclusive Assignment, EEDF sorting, immutability of past tasks  
- **Additional Rules:** [full prompt details regarding Exclusive Assignment, EEDF, and immutability…]

## 3. Critical Analysis & Validation

After reviewing the AI-generated code, I performed a forensic analysis based on Security, Performance, and Architecture standards.

### ✅ What the AI did well (Validated)

- **Database Integrity:** Implemented a composite index (`[:user_id, :start_time, :end_time]`) and added a check constraint (`end_time > start_time`), optimizing range queries and enforcing valid time ranges.
- **Scope Implementation:** Correctly interpreted EEDF as a database-level sort (`order(end_time: :asc)`)—the idiomatic Rails solution.
- **Security Scopes:** The Pundit Scope class ensures strict separation of data visibility between Managers and Employees.

### ⚠️ Issues Detected & Corrected

1. **Violation of Separation of Concerns (Architecture)**  
     - *Issue:* `CreateTaskService` raised `Pundit::NotAuthorizedError` on business validation failure.  
     - *Why:* Coupled the service layer with the authorization layer.  
     - *Correction:* Refactored to raise `TaskDomain::OverlapError` or `TaskDomain::ExpiredError`, letting the controller map them to `422 Unprocessable Entity` and keeping authorization errors within Pundit.

2. **Concurrency & Race Conditions**  
     - *Issue:* Overlap rule enforced via validation (`validate :no_overlapping_tasks`).  
     - *Why:* Two concurrent requests could bypass validation before persisting.  
     - *Correction:* Enforced constraints at the database level using transactions/pessimistic locking or PostgreSQL `EXCLUDE` constraints to guarantee non-overlapping ranges.

3. **Frontend Error Handling**  
     - *Issue:* React frontend handled errors generically.  
     - *Correction:* Mapped overlap errors to the “Time Range” inputs so Inertia displays contextual feedback beneath the specific fields.

## 4. Conclusion

The AI provided a solid 85% foundation—especially strong on boilerplate and standard Rails patterns. However, Senior-level intervention was required to ensure architectural purity (decouple authorization from business logic) and address concurrency guarantees critical to a reliable scheduling system.

