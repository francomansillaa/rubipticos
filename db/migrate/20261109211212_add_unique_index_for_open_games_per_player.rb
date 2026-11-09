class AddUniqueIndexForOpenGamesPerPlayer < ActiveRecord::Migration[8.1]
  def change
    add_index :games, :player_id,
      unique: true,
      where: "status IN ('pending', 'in_progress')",
      name: "index_games_on_player_id_open"
  end
end
