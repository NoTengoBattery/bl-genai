# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  describe "validations" do
    subject { build(:user) }

    it { should validate_presence_of(:email_address) }
    it { should validate_uniqueness_of(:email_address).case_insensitive }
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:role) }
  end

  describe "associations" do
    it { should have_many(:sessions).dependent(:destroy) }
    it { should have_many(:tasks).dependent(:destroy) }
  end

  describe "enums" do
    it "defines role enum with manager and employee values" do
      expect(User.roles).to eq({ "manager" => "manager", "employee" => "employee" })
    end

    it "responds to role prefix methods" do
      user = build(:user)
      expect(user).to respond_to(:role_manager?)
      expect(user).to respond_to(:role_employee?)
    end
  end

  describe "normalizations" do
    it "normalizes email_address to lowercase and strips whitespace" do
      user = create(:user, email_address: "  TEST@EXAMPLE.COM  ")
      expect(user.email_address).to eq("test@example.com")
    end
  end

  describe "#manager?" do
    it "returns true for managers" do
      user = build(:user, :manager)
      expect(user.manager?).to be true
    end

    it "returns false for employees" do
      user = build(:user, :employee)
      expect(user.manager?).to be false
    end
  end

  describe "#employee?" do
    it "returns true for employees" do
      user = build(:user, :employee)
      expect(user.employee?).to be true
    end

    it "returns false for managers" do
      user = build(:user, :manager)
      expect(user.employee?).to be false
    end
  end

  describe "#task_stats" do
    let(:employee) { create(:user, :employee) }
    let(:base_time) { Time.current.change(usec: 0) }

    before do
      # Create non-overlapping tasks with distinct time slots
      create(:task, :completed, user: employee, start_time: base_time + 1.hour, end_time: base_time + 2.hours)
      create(:task, :completed, user: employee, start_time: base_time + 3.hours, end_time: base_time + 4.hours)
      create(:task, :pending, user: employee, start_time: base_time + 5.hours, end_time: base_time + 6.hours)
      create(:task, :expired, user: employee, start_time: base_time - 3.hours, end_time: base_time - 2.hours)
    end

    it "returns correct task statistics" do
      stats = employee.task_stats

      expect(stats[:total_scheduled]).to eq(4)
      expect(stats[:completed]).to eq(2)
      expect(stats[:overdue]).to eq(1)
      expect(stats[:completion_rate]).to eq(50.0)
    end
  end

  describe "#overdue_tasks" do
    let(:employee) { create(:user, :employee) }
    let(:base_time) { Time.current.change(usec: 0) }

    before do
      # Create non-overlapping tasks with distinct time slots
      create(:task, :pending, user: employee, start_time: base_time + 1.hour, end_time: base_time + 2.hours)
      create(:task, :expired, user: employee, start_time: base_time - 3.hours, end_time: base_time - 2.hours)
      create(:task, :completed, user: employee, start_time: base_time + 3.hours, end_time: base_time + 4.hours)
    end

    it "returns only pending tasks that have passed their end_time" do
      expect(employee.overdue_tasks.count).to eq(1)
    end
  end

  describe "scopes" do
    before do
      create(:user, :manager)
      create(:user, :manager)
      create(:user, :employee)
    end

    describe ".employees" do
      it "returns only employees" do
        expect(User.employees.count).to eq(1)
        expect(User.employees.first.role).to eq("employee")
      end
    end

    describe ".managers" do
      it "returns only managers" do
        expect(User.managers.count).to eq(2)
        User.managers.each { |u| expect(u.role).to eq("manager") }
      end
    end
  end
end
