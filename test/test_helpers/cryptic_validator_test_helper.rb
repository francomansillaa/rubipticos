module CrypticValidatorTestHelper
  OTHER_TYPE_ATTRIBUTES = {
    statement: "Mi metido en el hogar da una prenda",
    enumeration: "(6)",
    answer: "CAMISA",
    definitions: [ "una prenda" ],
    indicators: [ "metido en" ],
    material: [ "Mi", "el hogar" ],
    cryptic_type: "contenedor"
  }.freeze

  def build_cryptic(overrides = {})
    Cryptic.new(valid_cryptic_attributes.merge(overrides))
  end

  def assert_other_type_skips_validation(source_id:, message:)
    cryptic = build_cryptic(OTHER_TYPE_ATTRIBUTES.merge(source_id: source_id))
    cryptic.valid?
    assert_not_includes cryptic.errors[:material], message
  end
end
