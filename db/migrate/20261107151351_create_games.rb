class CreateGames < ActiveRecord::Migration[8.1]
  def change
    create_table :games do |t|
      t.references :player, null: false, foreign_key: true
      t.bigint :cryptic_id, null: false
      t.string :status, null: false, default: "pending"
      t.datetime :started_at
      t.datetime :finished_at
      t.integer :hints_used, null: false, default: 0
      t.integer :attempts_count, null: false, default: 0
      t.integer :points
      t.integer :streak_days
      t.timestamps
      t.check_constraint "status IN ('pending', 'in_progress', 'solved', 'surrendered')", name: "games_status_values"
      t.check_constraint "hints_used BETWEEN 0 AND 4", name: "games_hints_used_range"
      t.check_constraint "attempts_count BETWEEN 0 AND 5", name: "games_attempts_count_range"
      t.check_constraint "points IS NULL OR points >= 0", name: "games_points_non_negative"
      t.check_constraint "streak_days IS NULL OR streak_days >= 0", name: "games_streak_days_non_negative"
    end
    add_index :games, :cryptic_id
    add_index :games, [ :player_id, :cryptic_id ], unique: true
  end
end
