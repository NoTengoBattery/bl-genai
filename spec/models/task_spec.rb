# frozen_string_literal: true

require "rails_helper"

RSpec.describe Task, type: :model do
  describe "validations" do
    subject { build(:task) }

    it { should validate_presence_of(:title) }
    it { should validate_presence_of(:start_time) }
    it { should validate_presence_of(:end_time) }
    it { should belong_to(:user) }
  end

  describe "enums" do
    it "defines status enum with pending and completed values" do
      expect(Task.statuses).to eq({ "pending" => "pending", "completed" => "completed" })
    end

    it "responds to status prefix methods" do
      task = build(:task)
      expect(task).to respond_to(:status_pending?)
      expect(task).to respond_to(:status_completed?)
    end
  end

  describe "end_time_after_start_time validation" do
    it "is invalid when end_time is before start_time" do
      task = build(:task, start_time: 2.hours.from_now, end_time: 1.hour.from_now)
      expect(task).not_to be_valid
      expect(task.errors[:end_time]).to include("must be after start time")
    end

    it "is invalid when end_time equals start_time" do
      time = 1.hour.from_now
      task = build(:task, start_time: time, end_time: time)
      expect(task).not_to be_valid
      expect(task.errors[:end_time]).to include("must be after start time")
    end

    it "is valid when end_time is after start_time" do
      task = build(:task, start_time: 1.hour.from_now, end_time: 2.hours.from_now)
      expect(task).to be_valid
    end
  end

  describe "Overlap Validation (Exclusive Assignment)" do
    let(:employee) { create(:user, :employee) }
    let(:base_time) { Time.current.change(usec: 0) }
    let!(:existing_task) do
      create(:task, user: employee, start_time: base_time + 2.hours, end_time: base_time + 4.hours)
    end

    context "when creating a new task" do
      it "is invalid when new task completely overlaps existing task" do
        # New task: 1:00-5:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time + 1.hour,
                         end_time: base_time + 5.hours)
        expect(new_task).not_to be_valid
        expect(new_task.errors[:base]).to include("Task time slot overlaps with an existing task for this employee")
      end

      it "is invalid when new task starts during existing task" do
        # New task: 3:00-5:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time + 3.hours,
                         end_time: base_time + 5.hours)
        expect(new_task).not_to be_valid
        expect(new_task.errors[:base]).to include("Task time slot overlaps with an existing task for this employee")
      end

      it "is invalid when new task ends during existing task" do
        # New task: 1:00-3:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time + 1.hour,
                         end_time: base_time + 3.hours)
        expect(new_task).not_to be_valid
        expect(new_task.errors[:base]).to include("Task time slot overlaps with an existing task for this employee")
      end

      it "is invalid when new task is completely inside existing task" do
        # New task: 2:30-3:30, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time + 2.5.hours,
                         end_time: base_time + 3.5.hours)
        expect(new_task).not_to be_valid
        expect(new_task.errors[:base]).to include("Task time slot overlaps with an existing task for this employee")
      end

      it "is valid when new task is completely before existing task" do
        # New task: 0:00-1:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time,
                         end_time: base_time + 1.hour)
        expect(new_task).to be_valid
      end

      it "is valid when new task is completely after existing task" do
        # New task: 5:00-6:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time + 5.hours,
                         end_time: base_time + 6.hours)
        expect(new_task).to be_valid
      end

      it "is valid when new task ends exactly when existing task starts (adjacent)" do
        # New task: 0:00-2:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time,
                         end_time: base_time + 2.hours)
        expect(new_task).to be_valid
      end

      it "is valid when new task starts exactly when existing task ends (adjacent)" do
        # New task: 4:00-6:00, Existing: 2:00-4:00
        new_task = build(:task, user: employee,
                         start_time: base_time + 4.hours,
                         end_time: base_time + 6.hours)
        expect(new_task).to be_valid
      end

      it "allows overlapping tasks for different employees" do
        other_employee = create(:user, :employee)
        new_task = build(:task, user: other_employee,
                         start_time: Time.current + 2.hours,
                         end_time: Time.current + 4.hours)
        expect(new_task).to be_valid
      end
    end

    context "when updating a task" do
      it "allows updating a task without triggering self-overlap" do
        existing_task.title = "Updated Title"
        expect(existing_task).to be_valid
      end

      it "is invalid when updating creates overlap with another task" do
        another_task = create(:task, user: employee,
                              start_time: Time.current + 6.hours,
                              end_time: Time.current + 8.hours)

        # Try to move another_task to overlap with existing_task
        another_task.start_time = Time.current + 3.hours
        another_task.end_time = Time.current + 5.hours

        expect(another_task).not_to be_valid
        expect(another_task.errors[:base]).to include("Task time slot overlaps with an existing task for this employee")
      end
    end
  end

  describe "scopes" do
    let(:employee) { create(:user, :employee) }

    before do
      # Create tasks with specific end times for EEDF testing
      create(:task, user: employee, start_time: Time.current + 3.hours, end_time: Time.current + 4.hours)
      create(:task, user: employee, start_time: Time.current + 1.hour, end_time: Time.current + 2.hours)
      create(:task, user: employee, start_time: Time.current + 5.hours, end_time: Time.current + 6.hours)
    end

    describe ".eedf (Earliest Eligible Deadline First)" do
      it "orders tasks by end_time ascending" do
        tasks = employee.tasks.eedf

        expect(tasks.first.end_time).to be < tasks.second.end_time
        expect(tasks.second.end_time).to be < tasks.third.end_time
      end
    end

    describe ".for_user" do
      let(:other_employee) { create(:user, :employee) }

      before do
        create(:task, user: other_employee)
      end

      it "returns only tasks for the specified user" do
        expect(Task.for_user(employee).count).to eq(3)
        expect(Task.for_user(other_employee).count).to eq(1)
      end
    end

    describe ".pending" do
      before do
        employee.tasks.first.update!(status: :completed)
      end

      it "returns only pending tasks" do
        expect(Task.pending.count).to eq(2)
      end
    end

    describe ".completed" do
      before do
        employee.tasks.first.update!(status: :completed)
      end

      it "returns only completed tasks" do
        expect(Task.completed.count).to eq(1)
      end
    end

    describe ".overdue" do
      let!(:overdue_task) { create(:task, :expired, user: employee) }

      it "returns only pending tasks past their end_time" do
        expect(Task.overdue.count).to eq(1)
        expect(Task.overdue.first).to eq(overdue_task)
      end
    end

    describe ".in_range" do
      it "returns tasks within the specified range" do
        start_range = Time.current + 30.minutes
        end_range = Time.current + 2.5.hours

        tasks_in_range = Task.in_range(start_range, end_range)
        expect(tasks_in_range.count).to eq(1)
      end
    end
  end

  describe "#expired?" do
    it "returns true when current time is past end_time" do
      task = build(:task, :expired)
      expect(task.expired?).to be true
    end

    it "returns false when current time is before end_time" do
      task = build(:task, :upcoming)
      expect(task.expired?).to be false
    end
  end

  describe "#duration_minutes" do
    it "calculates duration correctly" do
      task = build(:task, start_time: Time.current, end_time: Time.current + 90.minutes)
      expect(task.duration_minutes).to eq(90)
    end
  end

  describe "#can_complete?" do
    let(:employee) { create(:user, :employee) }
    let(:manager) { create(:user, :manager) }

    context "when task is not expired and pending" do
      let(:task) { build(:task, :upcoming, user: employee) }

      it "returns true for employee" do
        expect(task.can_complete?(employee)).to be true
      end

      it "returns true for manager" do
        expect(task.can_complete?(manager)).to be true
      end
    end

    context "when task is expired" do
      let(:task) { build(:task, :expired, user: employee) }

      it "returns false for employee (Expiration Immutability)" do
        expect(task.can_complete?(employee)).to be false
      end

      it "returns true for manager (can override)" do
        expect(task.can_complete?(manager)).to be true
      end
    end

    context "when task is already completed" do
      let(:task) { build(:task, :completed, user: employee) }

      it "returns false" do
        expect(task.can_complete?(employee)).to be false
      end
    end
  end
end
