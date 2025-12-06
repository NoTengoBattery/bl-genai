# frozen_string_literal: true

require "rails_helper"

RSpec.describe Tasks::CreateTaskService do
  let(:manager) { create(:user, :manager) }
  let(:employee) { create(:user, :employee) }

  let(:valid_params) do
    {
      title: "Review quarterly report",
      description: "Review and approve Q4 financial report",
      start_time: Time.current + 1.hour,
      end_time: Time.current + 2.hours
    }
  end

  describe ".call" do
    context "when called by a manager with valid params" do
      it "creates a new task" do
        expect {
          described_class.call(user: manager, assigned_to: employee, params: valid_params)
        }.to change(Task, :count).by(1)
      end

      it "returns the created task" do
        task = described_class.call(user: manager, assigned_to: employee, params: valid_params)

        expect(task).to be_a(Task)
        expect(task.title).to eq("Review quarterly report")
        expect(task.user).to eq(employee)
        expect(task.status).to eq("pending")
      end
    end

    context "when called by an employee" do
      it "raises Pundit::NotAuthorizedError" do
        expect {
          described_class.call(user: employee, assigned_to: employee, params: valid_params)
        }.to raise_error(Pundit::NotAuthorizedError, "Only managers can create tasks")
      end
    end

    context "when trying to assign task to a manager" do
      let(:other_manager) { create(:user, :manager) }

      it "raises ArgumentError" do
        expect {
          described_class.call(user: manager, assigned_to: other_manager, params: valid_params)
        }.to raise_error(ArgumentError, "Tasks can only be assigned to employees")
      end
    end

    context "when task overlaps with existing task" do
      before do
        create(:task, user: employee,
               start_time: Time.current + 1.5.hours,
               end_time: Time.current + 2.5.hours)
      end

      it "raises TaskOverlapError" do
        expect {
          described_class.call(user: manager, assigned_to: employee, params: valid_params)
        }.to raise_error(Tasks::TaskOverlapError)
      end
    end

    context "when task has invalid params" do
      let(:invalid_params) { valid_params.merge(title: nil) }

      it "raises ActiveRecord::RecordInvalid" do
        expect {
          described_class.call(user: manager, assigned_to: employee, params: invalid_params)
        }.to raise_error(ActiveRecord::RecordInvalid)
      end
    end
  end
end
