require "test_helper"

class HiddenAnswerValidatorTest < ActiveSupport::TestCase
  include CrypticValidatorTestHelper

  def valid_cryptic_attributes
    {
      source_id: "val-oculta-01",
      statement: "Pato rosado esconde un animal de las corridas",
      enumeration: "(4)",
      answer: "TORO",
      definitions: [ "un animal de las corridas" ],
      indicators: [ "esconde" ],
      material: [ "Pato rosado" ],
      cryptic_type: "oculta",
      difficulty: "facil",
      hint: "hint",
      explanation: "explanation",
      author: "Cátedra"
    }
  end

  test "an answer hidden in the material is valid" do
    assert build_cryptic.valid?
  end

  test "an answer not hidden in the material is invalid" do
    cryptic = build_cryptic(source_id: "val-oculta-02", answer: "GATO")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "tiene que contener la respuesta completa y sin espacios"
  end

  test "an accented answer is normalized before checking the material" do
    cryptic = build_cryptic(
      source_id: "val-oculta-03",
      statement: "Un cajón dorado",
      answer: "CAJÓN",
      enumeration: "(5)",
      definitions: [],
      indicators: [],
      material: [ "Un cajón dorado" ]
    )
    assert cryptic.valid?
  end

  test "ñ in the answer is not confused with n in the material" do
    valid = build_cryptic(
      source_id: "val-oculta-04",
      statement: "Un viñedo",
      answer: "VIÑ",
      enumeration: "(3)",
      definitions: [],
      indicators: [],
      material: [ "Un viñedo" ]
    )
    assert valid.valid?

    invalid = build_cryptic(
      source_id: "val-oculta-05",
      statement: "Un viñedo",
      answer: "VIN",
      enumeration: "(3)",
      definitions: [],
      indicators: [],
      material: [ "Un viñedo" ]
    )
    assert_not invalid.valid?
    assert_includes invalid.errors[:material], "tiene que contener la respuesta completa y sin espacios"
  end

  test "empty material is invalid" do
    cryptic = build_cryptic(source_id: "val-oculta-06", material: [])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "tiene que contener la respuesta completa y sin espacios"
  end

  test "a cryptic of another type does not trigger this validation" do
    assert_other_type_skips_validation(
      source_id: "val-oculta-07",
      message: "tiene que contener la respuesta completa y sin espacios"
    )
  end
end
