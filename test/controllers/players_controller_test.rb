require "test_helper"

class PlayersControllerTest < ActionDispatch::IntegrationTest
  test "a first-time visitor sees the name form" do
    get new_player_path
    assert_response :success
  end

  test "submitting a taken name re-renders the form with a suggestion to apply" do
    post player_path, params: { player: { name: players(:ana).name } }

    assert_response :unprocessable_content
    assert_select "button", text: "Usar «Ana Fixture_2»"
  end

  test "submitting a blocked name re-renders the form without a suggestion" do
    post player_path, params: { player: { name: blocked_names(:offensive_one).name } }

    assert_response :unprocessable_content
    assert_select "button", text: /Usar/, count: 0
  end

  test "a visitor without a player cannot reach the edit form" do
    get edit_player_path
    assert_redirected_to new_player_path
  end

  test "changing the name keeps the token, history, streak and points" do
    post player_path, params: { player: { name: "Jugadora Original" } }
    player = Player.find_by!(name: "Jugadora Original")
    token = cookies[:player_token]
    player.update!(current_streak: 4, best_streak: 6, last_played_on: Date.current)
    game = player.games.create!(cryptic: cryptics(:facil), status: :solved, started_at: 1.day.ago, finished_at: 1.day.ago, points: 100)

    patch player_path, params: { player: { name: "Jugadora Renombrada" } }
    assert_redirected_to root_path

    player.reload
    assert_equal "Jugadora Renombrada", player.name
    assert_equal token, cookies[:player_token]
    assert_equal 4, player.current_streak
    assert_equal 6, player.best_streak
    assert_includes player.games, game
  end

  test "changing the name to one already taken re-renders the edit form with a suggestion" do
    post player_path, params: { player: { name: "Jugadora Editando" } }

    patch player_path, params: { player: { name: players(:ana).name } }

    assert_response :unprocessable_content
    assert_select "button", text: "Usar «Ana Fixture_2»"
  end

  test "applying the suggested name after a taken name creates the player and sets the cookie" do
    post player_path, params: { player: { name: players(:ana).name } }

    post player_path, params: { player: { name: "Ana Fixture_2" } }

    assert_redirected_to root_path
    assert_not_nil cookies[:player_token]
    assert Player.exists?(name: "Ana Fixture_2")
  end

  test "a race between two players taking the same name is handled like a taken name" do
    original_save = Player.instance_method(:save)
    Player.define_method(:save) { |*| raise ActiveRecord::RecordNotUnique, "duplicate key value violates unique constraint" }

    begin
      post player_path, params: { player: { name: "Jugadora Carrera" } }
    ensure
      Player.define_method(:save, original_save)
    end

    assert_response :unprocessable_content
    assert_select "button", text: "Usar «Jugadora Carrera_2»"
  end

  test "a player param that is not a hash is rejected with bad request and creates no player" do
    assert_no_difference "Player.count" do
      post player_path, params: { player: "texto" }
    end

    assert_response :bad_request
  end

  test "a player param that is not a hash on update is rejected with bad request and keeps the name" do
    post player_path, params: { player: { name: "Jugadora Intacta" } }
    player = Player.find_by!(name: "Jugadora Intacta")

    assert_no_difference "Player.count" do
      patch player_path, params: { player: "texto" }
    end

    assert_response :bad_request
    assert_equal "Jugadora Intacta", player.reload.name
  end
end
