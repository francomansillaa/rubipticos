class AddDailyToGames < ActiveRecord::Migration[8.1]
  def change
    add_column :games, :daily, :boolean, default: false, null: false
  end
end
