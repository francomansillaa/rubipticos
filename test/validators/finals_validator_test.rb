require "test_helper"

class FinalsValidatorTest < ActiveSupport::TestCase
  def valid_cryptic_attributes(overrides = {})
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
    }.merge(overrides)
  end

  def build_cryptic(overrides = {})
    Cryptic.new(valid_cryptic_attributes(overrides))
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
    cryptic = build_cryptic(
      source_id: "val-finales-07",
      statement: "Mi metido en el hogar da una prenda",
      enumeration: "(6)",
      answer: "CAMISA",
      definitions: [ "una prenda" ],
      indicators: [ "metido en" ],
      material: [ "Mi", "el hogar" ],
      cryptic_type: "contenedor"
    )
    cryptic.valid?
    assert_not_includes cryptic.errors[:material], "las letras finales de sus palabras, en orden, tienen que formar la respuesta"
  end
end
