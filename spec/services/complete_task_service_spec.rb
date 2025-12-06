# frozen_string_literal: true

require "rails_helper"

RSpec.describe Tasks::CompleteTaskService do
  let(:manager) { create(:user, :manager) }
  let(:employee) { create(:user, :employee) }
  let(:other_employee) { create(:user, :employee) }

  describe ".call" do
    context "with a non-expired task" do
      let(:task) { create(:task, :upcoming, user: employee) }

      it "marks the task as completed when called by the task owner" do
        result = described_class.call(task: task, user: employee)

        expect(result.status).to eq("completed")
        expect(task.reload.status).to eq("completed")
      end

      it "marks the task as completed when called by a manager" do
        result = described_class.call(task: task, user: manager)

        expect(result.status).to eq("completed")
      end

      it "raises error when called by a different employee" do
        expect {
          described_class.call(task: task, user: other_employee)
        }.to raise_error(Pundit::NotAuthorizedError, "You can only complete your own tasks")
      end
    end

    context "with an expired task (Expiration Immutability)" do
      let(:expired_task) { create(:task, :expired, user: employee) }

      it "raises TaskExpiredError when employee tries to complete" do
        expect {
          described_class.call(task: expired_task, user: employee)
        }.to raise_error(Tasks::TaskExpiredError, "Cannot complete an expired task. Please contact your manager to reschedule.")
      end

      it "allows manager to complete expired task" do
        result = described_class.call(task: expired_task, user: manager)

        expect(result.status).to eq("completed")
      end
    end

    context "with an already completed task" do
      let(:completed_task) { create(:task, :completed, user: employee) }

      it "raises ArgumentError" do
        expect {
          described_class.call(task: completed_task, user: employee)
        }.to raise_error(ArgumentError, "Task is already completed")
      end
    end

    context "with a task in progress (not yet expired)" do
      let(:in_progress_task) { create(:task, :in_progress, user: employee) }

      it "allows completion by the owner" do
        result = described_class.call(task: in_progress_task, user: employee)

        expect(result.status).to eq("completed")
      end
    end
  end
end
