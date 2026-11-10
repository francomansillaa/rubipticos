require "test_helper"

class InitialsValidatorTest < ActiveSupport::TestCase
  include CrypticValidatorTestHelper

  def valid_cryptic_attributes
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
    }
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
    assert_other_type_skips_validation(
      source_id: "val-iniciales-07",
      message: "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
    )
  end

  test "a single material element with commas and the y connector is valid" do
    cryptic = build_cryptic(
      source_id: "val-iniciales-08",
      statement: "Al principio, pedro, juan y luis construyen una casa",
      answer: "PJL",
      definitions: [ "una casa" ],
      material: [ "pedro, juan y luis" ]
    )
    assert cryptic.valid?
  end

  test "a single material element with commas and the y connector still rejects a wrong answer" do
    cryptic = build_cryptic(
      source_id: "val-iniciales-09",
      statement: "Al principio, pedro, juan y luis construyen una casa",
      answer: "PJM",
      definitions: [ "una casa" ],
      material: [ "pedro, juan y luis" ]
    )
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "a single material element with commas and the e connector is valid" do
    cryptic = build_cryptic(
      source_id: "val-iniciales-10",
      statement: "Al principio, pedro, david e inés arman un equipo",
      answer: "PDI",
      definitions: [ "un equipo" ],
      material: [ "pedro, david e inés" ]
    )
    assert cryptic.valid?
  end

  test "a single material element with commas and the e connector still rejects a wrong answer" do
    cryptic = build_cryptic(
      source_id: "val-iniciales-11",
      statement: "Al principio, pedro, david e inés arman un equipo",
      answer: "PDA",
      definitions: [ "un equipo" ],
      material: [ "pedro, david e inés" ]
    )
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las iniciales de sus palabras, en orden, tienen que formar la respuesta"
  end
end
