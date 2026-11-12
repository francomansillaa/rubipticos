require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "valid user with default role" do
    user = User.new(email_address: "new@example.com", password: "password123")
    assert user.valid?
    assert_equal "score_editor", user.role
  end

  test "requires email_address presence" do
    user = User.new(email_address: "", password: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email_address], "no puede estar en blanco"
  end

  test "requires unique email_address" do
    user = User.new(email_address: users(:one).email_address, password: "password123")
    assert_not user.valid?
    assert_includes user.errors.attribute_names, :email_address
  end

  test "allows changing role to admin" do
    user = User.new(email_address: "admin_new@example.com", password: "password123", role: :admin)
    assert user.valid?
    assert user.admin?
  end
end
