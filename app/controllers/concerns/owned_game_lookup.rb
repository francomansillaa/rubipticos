module OwnedGameLookup
  extend ActiveSupport::Concern

  private
    def find_owned_game(id)
      current_player.games.find(id)
    end
end
