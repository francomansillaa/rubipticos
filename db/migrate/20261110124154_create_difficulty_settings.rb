class CreateDifficultySettings < ActiveRecord::Migration[8.0]
  def change
    create_table :difficulty_settings do |t|
      t.integer :difficulty, null: false
      t.decimal :multiplier, precision: 5, scale: 2, null: false
      t.integer :reference_seconds, null: false

      t.timestamps
    end

    add_index :difficulty_settings, :difficulty, unique: true
    add_check_constraint :difficulty_settings, "multiplier > 0 AND multiplier <= 5", name: "multiplier_range_check"
  end
end
