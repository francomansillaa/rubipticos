class AddPlayerStatusFinishedAtIndexToGames < ActiveRecord::Migration[8.1]
  def change
    add_index :games, [ :player_id, :status, :finished_at ]
  end
end
