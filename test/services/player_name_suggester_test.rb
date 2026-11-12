require "test_helper"

class PlayerNameSuggesterTest < ActiveSupport::TestCase
  test "suggests the first available numbered variant" do
    assert_equal "Ana Fixture_2", PlayerNameSuggester.call(players(:ana).name)
  end

  test "skips variants that are already taken" do
    Player.create!(name: "Ana Fixture_2")

    assert_equal "Ana Fixture_3", PlayerNameSuggester.call(players(:ana).name)
  end

  test "skips variants that are blocked" do
    BlockedName.create!(name: "Ana Fixture_2")

    assert_equal "Ana Fixture_3", PlayerNameSuggester.call(players(:ana).name)
  end

  test "truncates the base name so the suggestion never exceeds 20 characters" do
    suggestion = PlayerNameSuggester.call("A" * 20)

    assert_equal "#{"A" * 18}_2", suggestion
    assert_equal 20, suggestion.length
  end

  test "keeps truncating as the numbered suffix grows past a single digit" do
    Player.create!(name: "#{"A" * 18}_2")
    (3..9).each { |n| Player.create!(name: "#{"A" * 18}_#{n}") }

    suggestion = PlayerNameSuggester.call("A" * 20)

    assert_equal "#{"A" * 17}_10", suggestion
    assert_equal 20, suggestion.length
  end

  test "skips a variant that only differs in case, even with accented characters" do
    Player.create!(name: "Ñandú_2")

    assert_equal "ÑANDÚ_3", PlayerNameSuggester.call("ÑANDÚ")
  end
end
