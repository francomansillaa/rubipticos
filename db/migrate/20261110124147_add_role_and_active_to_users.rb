class AddRoleAndActiveToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :role, :integer, null: false, default: 1
    add_column :users, :active, :boolean, null: false, default: true
  end
end
