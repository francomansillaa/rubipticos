class CreateSynchronizations < ActiveRecord::Migration[8.1]
  def change
    create_table :synchronizations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :version
      t.integer :created_count, null: false, default: 0
      t.integer :updated_count, null: false, default: 0
      t.integer :deactivated_count, null: false, default: 0
      t.integer :rejected_count, null: false, default: 0
      t.json :report, null: false, default: {}

      t.timestamps
    end
  end
end
