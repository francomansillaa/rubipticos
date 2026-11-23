require "test_helper"

class LikeSearchableTest < ActiveSupport::TestCase
  test "returns everything when the term is blank" do
    assert_equal User.count, User.where_like(:email_address, "").count
    assert_equal User.count, User.where_like(:email_address, nil).count
  end

  test "matches a plain substring case-insensitively" do
    user = User.create!(email_address: "plain_term@example.com", password: "password123", role: :admin)

    assert_includes User.where_like(:email_address, "PLAIN_TERM"), user
  end

  test "escapes percent signs so they are not treated as wildcards" do
    user = User.create!(email_address: "literal%percent@example.com", password: "password123", role: :admin)
    other = User.create!(email_address: "literalxpercent@example.com", password: "password123", role: :admin)

    matches = User.where_like(:email_address, "literal%percent")

    assert_includes matches, user
    assert_not_includes matches, other
  end

  test "escapes underscores so they are not treated as single-character wildcards" do
    user = User.create!(email_address: "literal_underscore@example.com", password: "password123", role: :admin)
    other = User.create!(email_address: "literalxunderscore@example.com", password: "password123", role: :admin)

    matches = User.where_like(:email_address, "literal_underscore")

    assert_includes matches, user
    assert_not_includes matches, other
  end

  test "escapes backslashes in the search term" do
    user = User.create!(email_address: "literal\\backslash@example.com", password: "password123", role: :admin)

    matches = User.where_like(:email_address, "literal\\backslash")

    assert_includes matches, user
  end
end
