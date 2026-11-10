class CreateCrypticTypeScores < ActiveRecord::Migration[8.0]
  def change
    create_table :cryptic_type_scores do |t|
      t.integer :cryptic_type, null: false
      t.integer :points, null: false

      t.timestamps
    end

    add_index :cryptic_type_scores, :cryptic_type, unique: true
    add_check_constraint :cryptic_type_scores, "points >= 10 AND points <= 1000", name: "points_range_check"
  end
end
