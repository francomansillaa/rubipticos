require "test_helper"

class AnswerNormalizerTest < ActiveSupport::TestCase
  test "removes accents and uppercases" do
    assert_equal "CAMION", AnswerNormalizer.call("Camión")
  end

  test "strips spaces" do
    assert_equal "LACASA", AnswerNormalizer.call("  la casa  ")
  end

  test "strips punctuation and hyphens" do
    assert_equal "PEÑASI", AnswerNormalizer.call("Pe-ña, ¿sí?")
  end

  test "keeps ñ distinct from n" do
    assert_equal "AÑO", AnswerNormalizer.call("año")
    assert_equal "ANO", AnswerNormalizer.call("ano")
  end

  test "removes diaeresis while keeping ñ" do
    assert_equal "ÑANDU", AnswerNormalizer.call("ÑANDÚ")
  end

  test "returns empty string for nil" do
    assert_equal "", AnswerNormalizer.call(nil)
  end

  test "returns empty string for blank string" do
    assert_equal "", AnswerNormalizer.call("")
    assert_equal "", AnswerNormalizer.call("   ")
  end

  test "returns empty string for a string made only of punctuation" do
    assert_equal "", AnswerNormalizer.call("¿-, .!?")
  end

  test "keeps letters mixed with numbers and discards the numbers" do
    assert_equal "ABC", AnswerNormalizer.call("a1b2c3")
  end

  test "normalizes already uppercase text with accents" do
    assert_equal "UNICORNIO", AnswerNormalizer.call("ÚNICÓRNIO")
  end

  test "keeps enye when written as n plus combining tilde" do
    assert_equal "AÑO", AnswerNormalizer.call("an\u0303o")
  end
end
