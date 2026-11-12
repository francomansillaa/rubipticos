require "test_helper"

class BlockedNameTest < ActiveSupport::TestCase
  test "valid with name present" do
    blocked = BlockedName.new(name: "Forbidden")
    assert blocked.valid?
  end

  test "requires name presence" do
    blocked = BlockedName.new(name: "")
    assert_not blocked.valid?
    assert_includes blocked.errors.attribute_names, :name
  end

  test "validates case-insensitive uniqueness" do
    BlockedName.create!(name: "Inappropriate")
    duplicate = BlockedName.new(name: "INAPPROPRIATE")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "ya está en uso"
  end

  test "rejects renaming a blocked name to one already taken by another blocked name" do
    BlockedName.create!(name: "Inappropriate")
    blocked = BlockedName.create!(name: "Other")

    assert_not blocked.update(name: "INAPPROPRIATE")
    assert_includes blocked.errors[:name], "ya está en uso"
  end
end
