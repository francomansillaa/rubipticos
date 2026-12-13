require "test_helper"

class LikeSearchableTest < ActiveSupport::TestCase
  test "returns everything when the term is blank" do
    assert_equal Player.count, Player.where_like(:name_key, "").count
    assert_equal Player.count, Player.where_like(:name_key, nil).count
  end

  test "matches a plain substring case-insensitively" do
    player = Player.create!(name: "Termino Simple")

    assert_includes Player.where_like(:name_key, "TERMINO SIMPLE"), player
  end

  test "escapes percent signs so they are not treated as wildcards" do
    player = Player.create!(name: "literal%porciento")
    other = Player.create!(name: "literalxporciento")

    matches = Player.where_like(:name_key, "literal%porciento")

    assert_includes matches, player
    assert_not_includes matches, other
  end

  test "escapes underscores so they are not treated as single-character wildcards" do
    player = Player.create!(name: "literal_guion")
    other = Player.create!(name: "literalxguion")

    matches = Player.where_like(:name_key, "literal_guion")

    assert_includes matches, player
    assert_not_includes matches, other
  end

  test "escapes backslashes in the search term" do
    player = Player.create!(name: "literal\\barra")

    matches = Player.where_like(:name_key, "literal\\barra")

    assert_includes matches, player
  end
end
