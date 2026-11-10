class CreateBlockedNames < ActiveRecord::Migration[8.0]
  def change
    create_table :blocked_names do |t|
      t.string :name, null: false

      t.timestamps
    end

    add_index :blocked_names, "lower(name)", unique: true, name: "index_blocked_names_on_lower_name"
  end
end
