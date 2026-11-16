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

  test "rejects a name in NFD when the same name already exists in NFC" do
    BlockedName.create!(name: "\u00d1and\u00fa")
    duplicate = BlockedName.new(name: "N\u0303andu\u0301")

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "ya está en uso"
  end

  test "stores the name and the name key in NFC when the name is given in NFD" do
    blocked = BlockedName.create!(name: "N\u0303andu\u0301")

    assert_equal "\u00d1and\u00fa", blocked.name
    assert_equal "\u00f1and\u00fa", blocked.name_key
  end

  test "strips the name and keeps it in NFC when the name is given in NFD with edge spaces" do
    blocked = BlockedName.create!(name: "  N\u0303andu\u0301  ")

    assert_equal "\u00d1and\u00fa", blocked.name
  end

  test "treats an accented name as taken only when it differs in case" do
    BlockedName.create!(name: "\u00c1ngel")

    assert_not BlockedName.new(name: "\u00c1NGEL").valid?
    assert BlockedName.new(name: "Angel").valid?
  end
end
