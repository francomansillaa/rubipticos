require "test_helper"

class AnagramValidatorTest < ActiveSupport::TestCase
  include CrypticValidatorTestHelper

  def valid_cryptic_attributes
    {
      source_id: "val-anagrama-01",
      statement: "Amor loco da una fruta del bosque",
      enumeration: "(4)",
      answer: "MORA",
      definitions: [ "una fruta del bosque" ],
      indicators: [ "loco" ],
      material: [ "Amor" ],
      cryptic_type: "anagrama",
      difficulty: "facil",
      hint: "hint",
      explanation: "explanation",
      author: "Cátedra"
    }
  end

  test "a material with the same letters as the answer is valid" do
    assert build_cryptic.valid?
  end

  test "a material with different letters than the answer is invalid" do
    cryptic = build_cryptic(source_id: "val-anagrama-02", answer: "MORO")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "tiene que tener exactamente las mismas letras que la respuesta"
  end

  test "an accented answer is normalized before comparing letters" do
    cryptic = build_cryptic(source_id: "val-anagrama-03", answer: "RAMÓ")
    assert cryptic.valid?
  end

  test "ñ in the answer is not confused with n in the material" do
    valid = build_cryptic(
      source_id: "val-anagrama-04",
      statement: "Moña trae un objeto inventado",
      answer: "ÑAMO",
      definitions: [],
      indicators: [],
      material: [ "Moña" ]
    )
    assert valid.valid?

    invalid = build_cryptic(
      source_id: "val-anagrama-05",
      statement: "Moña trae un objeto inventado",
      answer: "NAMO",
      definitions: [],
      indicators: [],
      material: [ "Moña" ]
    )
    assert_not invalid.valid?
    assert_includes invalid.errors[:material], "tiene que tener exactamente las mismas letras que la respuesta"
  end

  test "empty material is invalid" do
    cryptic = build_cryptic(source_id: "val-anagrama-06", material: [])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "tiene que tener exactamente las mismas letras que la respuesta"
  end

  test "a cryptic of another type does not trigger this validation" do
    assert_other_type_skips_validation(
      source_id: "val-anagrama-07",
      message: "tiene que tener exactamente las mismas letras que la respuesta"
    )
  end
end
