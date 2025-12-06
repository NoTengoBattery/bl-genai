# frozen_string_literal: true

module Services
  module Tasks
    # Service object for updating tasks (managers only for rescheduling)
    class UpdateTaskService < Services::Base
      attr_reader :task, :user, :params

      def initialize(task:, user:, params:)
        @task = task
        @user = user
        @params = params
      end

      def call
        validate_manager_role!
        validate_no_overlap!

        task.update!(permitted_params)
        task
      end

      private

      def validate_manager_role!
        unless user.manager?
          raise Pundit::NotAuthorizedError, "Only managers can update task details"
        end
      end

      def validate_no_overlap!
        new_start = params[:start_time] || task.start_time
        new_end = params[:end_time] || task.end_time

        overlapping = Task.overlapping(new_start, new_end, task.user_id, task.id)

        if overlapping.exists?
          raise TaskOverlapError
        end
      end

      def permitted_params
        {
          title: params[:title] || task.title,
          description: params[:description] || task.description,
          start_time: params[:start_time] || task.start_time,
          end_time: params[:end_time] || task.end_time
        }.compact
      end
    end
  end
end
