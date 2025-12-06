class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_enum :user_role, %w[manager employee]

    create_table :users, id: :uuid do |t|
      t.string :email_address, null: false
      t.string :password_digest, null: false
      t.string :name, null: false
      t.enum :role, enum_type: :user_role, default: "employee", null: false

      t.timestamps
    end

    add_index :users, :email_address, unique: true
    add_index :users, :role
  end
end
