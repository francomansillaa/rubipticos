require "test_helper"

class CrypticsQueryTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  test "returns every cryptic ordered by source id when no filter is given" do
    result = CrypticsQuery.call

    assert_equal Cryptic.count, result.count
    assert_equal result.map(&:source_id).sort, result.map(&:source_id)
  end

  test "filters by difficulty" do
    advanced = create_cryptic!(source_id: "cq-difficulty", difficulty: "avanzado")

    result = CrypticsQuery.call(difficulty: "avanzado")

    assert_includes result, advanced
    assert result.all? { |cryptic| cryptic.difficulty == "avanzado" }
  end

  test "filters by cryptic type" do
    homophone = create_cryptic!(source_id: "cq-type", cryptic_type: "homofono")

    result = CrypticsQuery.call(cryptic_type: "homofono")

    assert_includes result, homophone
    assert result.all? { |cryptic| cryptic.cryptic_type == "homofono" }
  end

  test "filters active and inactive cryptics" do
    inactive = create_cryptic!(source_id: "cq-inactive")
    inactive.update!(active: false)

    assert_includes CrypticsQuery.call(status: "inactive"), inactive
    assert_not_includes CrypticsQuery.call(status: "active"), inactive
    assert CrypticsQuery.call(status: "active").all?(&:active?)
  end

  test "filters by author" do
    custom = create_cryptic!(source_id: "cq-author")
    custom.update!(author: "Autor de prueba")

    result = CrypticsQuery.call(author: "Autor de prueba")

    assert_equal [ custom ], result.to_a
  end

  test "lists the distinct authors present in the catalog" do
    custom = create_cryptic!(source_id: "cq-authors-list")
    custom.update!(author: "Autor de prueba")

    assert_includes CrypticsQuery.authors, "Autor de prueba"
    assert_equal CrypticsQuery.authors.uniq, CrypticsQuery.authors
  end

  test "combines several filters" do
    match = create_cryptic!(source_id: "cq-combined-1", difficulty: "avanzado", cryptic_type: "homofono")
    other = create_cryptic!(source_id: "cq-combined-2", difficulty: "facil", cryptic_type: "homofono")

    result = CrypticsQuery.call(difficulty: "avanzado", cryptic_type: "homofono")

    assert_includes result, match
    assert_not_includes result, other
  end

  test "ignores values that are not allowed and values that are not strings" do
    assert_equal Cryptic.count, CrypticsQuery.call(difficulty: "xxx", cryptic_type: "yyy", status: "zzz").count
    assert_equal Cryptic.count, CrypticsQuery.call(difficulty: [ "facil" ]).count
  end
end
