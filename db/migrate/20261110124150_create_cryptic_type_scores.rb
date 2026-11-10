class CreateCrypticTypeScores < ActiveRecord::Migration[8.1]
  def change
    create_table :cryptic_type_scores do |t|
      t.string :cryptic_type, null: false
      t.integer :points, null: false

      t.timestamps
    end

    add_index :cryptic_type_scores, :cryptic_type, unique: true
    add_check_constraint :cryptic_type_scores, "points >= 10 AND points <= 1000", name: "cryptic_type_scores_points_range"
  end
end
