require "test_helper"

class InitialsValidatorTest < ActiveSupport::TestCase
  def valid_cryptic_attributes(overrides = {})
    {
      source_id: "val-iniciales-01",
      statement: "Al principio, ocho sapos observan un animal peludo",
      enumeration: "(3)",
      answer: "OSO",
      definitions: [ "un animal peludo" ],
      indicators: [ "Al principio" ],
      material: [ "ocho sapos observan" ],
      cryptic_type: "iniciales",
      difficulty: "medio",
      hint: "hint",
      explanation: "explanation",
      author: "Cátedra"
    }.merge(overrides)
  end

  def build_cryptic(overrides = {})
    Cryptic.new(valid_cryptic_attributes(overrides))
  end

  test "initials of the material words forming the answer is valid" do
    assert build_cryptic.valid?
  end

  test "initials of the material words not forming the answer is invalid" do
    cryptic = build_cryptic(source_id: "val-iniciales-02", answer: "OSA")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "an accented answer is normalized before comparing initials" do
    cryptic = build_cryptic(source_id: "val-iniciales-03", answer: "ÓSO")
    assert cryptic.valid?
  end

  test "ñ in the answer is not confused with n in the material" do
    valid = build_cryptic(
      source_id: "val-iniciales-04",
      statement: "Ñandú corre rápido por el campo",
      answer: "ÑCR",
      definitions: [],
      indicators: [],
      material: [ "Ñandú corre rápido" ]
    )
    assert valid.valid?

    invalid = build_cryptic(
      source_id: "val-iniciales-05",
      statement: "Ñandú corre rápido por el campo",
      answer: "NCR",
      definitions: [],
      indicators: [],
      material: [ "Ñandú corre rápido" ]
    )
    assert_not invalid.valid?
    assert_includes invalid.errors[:material], "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "empty material is invalid" do
    cryptic = build_cryptic(source_id: "val-iniciales-06", material: [])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "a cryptic of another type does not trigger this validation" do
    cryptic = build_cryptic(
      source_id: "val-iniciales-07",
      statement: "Mi metido en el hogar da una prenda",
      enumeration: "(6)",
      answer: "CAMISA",
      definitions: [ "una prenda" ],
      indicators: [ "metido en" ],
      material: [ "Mi", "el hogar" ],
      cryptic_type: "contenedor"
    )
    cryptic.valid?
    assert_not_includes cryptic.errors[:material], "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
  end
end
