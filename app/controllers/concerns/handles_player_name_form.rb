module HandlesPlayerNameForm
  extend ActiveSupport::Concern

  private
    def persist_player_name(player)
      if player.save
        yield player
      else
        add_name_suggestion(player)
        render_player_name_form
      end
    rescue ActiveRecord::RecordNotUnique
      player.errors.add(:name, :taken)
      add_name_suggestion(player)
      render_player_name_form
    end

    def add_name_suggestion(player)
      @suggested_name = PlayerNameSuggester.call(player.name) if player.errors.of_kind?(:name, :taken)
    end

    def render_player_name_form
      render action_name == "update" ? :edit : :new, status: :unprocessable_content
    end
end
