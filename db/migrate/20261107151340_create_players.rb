class CreatePlayers < ActiveRecord::Migration[8.1]
  def change
    create_table :players do |t|
      t.string :token, null: false
      t.string :name, null: false
      t.boolean :blocked, null: false, default: false
      t.integer :current_streak, null: false, default: 0
      t.integer :best_streak, null: false, default: 0
      t.date :last_played_on
      t.timestamps
      t.check_constraint "length(name) BETWEEN 3 AND 20", name: "players_name_length"
      t.check_constraint "name = trim(name)", name: "players_name_trimmed"
      t.check_constraint "current_streak >= 0 AND best_streak >= 0", name: "players_streaks_non_negative"
    end
    add_index :players, :token, unique: true
    add_index :players, "lower(name)", unique: true, name: "index_players_on_lower_name"
  end
end
