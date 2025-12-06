class CreateTasks < ActiveRecord::Migration[8.1]
  def change
    create_enum :task_status, %w[pending completed]

    create_table :tasks, id: :uuid do |t|
      t.string :title, null: false
      t.text :description
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.enum :status, enum_type: :task_status, default: "pending", null: false
      t.references :user, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end

    # Indices for performant range queries (EEDF algorithm and date filtering)
    add_index :tasks, :end_time
    add_index :tasks, :start_time
    add_index :tasks, [:user_id, :start_time, :end_time], name: "index_tasks_on_user_time_range"
    add_index :tasks, [:user_id, :end_time], name: "index_tasks_on_user_eedf"
    add_index :tasks, :status

    # Database constraint to ensure end_time > start_time
    add_check_constraint :tasks, "end_time > start_time", name: "tasks_end_after_start"
  end
end
