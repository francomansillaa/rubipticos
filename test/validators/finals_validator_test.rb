require "test_helper"

class FinalsValidatorTest < ActiveSupport::TestCase
  include CrypticValidatorTestHelper

  def valid_cryptic_attributes
    {
      source_id: "val-finales-01",
      statement: "Colas de álbum, casa y amor dan agua salada",
      enumeration: "(3)",
      answer: "MAR",
      definitions: [ "agua salada" ],
      indicators: [ "Colas de" ],
      material: [ "álbum", "casa", "amor" ],
      cryptic_type: "finales",
      difficulty: "medio",
      hint: "hint",
      explanation: "explanation",
      author: "Cátedra"
    }
  end

  test "final letters of the material words forming the answer is valid" do
    assert build_cryptic.valid?
  end

  test "final letters of the material words not forming the answer is invalid" do
    cryptic = build_cryptic(source_id: "val-finales-02", answer: "MAS")
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las letras finales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "an accented answer is normalized before comparing final letters" do
    cryptic = build_cryptic(
      source_id: "val-finales-03",
      statement: "Es un sofá",
      enumeration: "(3)",
      answer: "SNÁ",
      definitions: [],
      indicators: [],
      material: [ "Es un sofá" ]
    )
    assert cryptic.valid?
  end

  test "ñ in the answer is not confused with n in the material" do
    valid = build_cryptic(
      source_id: "val-finales-04",
      statement: "Es un añ cualquiera",
      enumeration: "(1)",
      answer: "Ñ",
      definitions: [],
      indicators: [],
      material: [ "añ" ]
    )
    assert valid.valid?

    invalid = build_cryptic(
      source_id: "val-finales-05",
      statement: "Es un añ cualquiera",
      enumeration: "(1)",
      answer: "N",
      definitions: [],
      indicators: [],
      material: [ "añ" ]
    )
    assert_not invalid.valid?
    assert_includes invalid.errors[:material], "las letras finales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "empty material is invalid" do
    cryptic = build_cryptic(source_id: "val-finales-06", material: [])
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las letras finales de sus palabras, en orden, tienen que formar la respuesta"
  end

  test "a cryptic of another type does not trigger this validation" do
    assert_other_type_skips_validation(
      source_id: "val-finales-07",
      message: "las letras finales de sus palabras, en orden, tienen que formar la respuesta"
    )
  end

  test "a single material element with commas and the y connector is valid" do
    cryptic = build_cryptic(
      source_id: "val-finales-08",
      material: [ "álbum, casa y amor" ]
    )
    assert cryptic.valid?
  end

  test "a single material element with commas and the y connector still rejects a wrong answer" do
    cryptic = build_cryptic(
      source_id: "val-finales-09",
      material: [ "álbum, casa y amor" ],
      answer: "MAS"
    )
    assert_not cryptic.valid?
    assert_includes cryptic.errors[:material], "las letras finales de sus palabras, en orden, tienen que formar la respuesta"
  end
end
