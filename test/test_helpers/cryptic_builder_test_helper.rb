module CrypticBuilderTestHelper
  def create_cryptic!(
    source_id: "cryptic-#{SecureRandom.hex(4)}",
    statement: "Norte metido en el toro: máquina de taller",
    answer: "TORNO",
    definitions: [ "máquina de taller" ],
    indicators: [ "metido en" ],
    material: [ "Norte", "el toro" ],
    cryptic_type: "contenedor",
    difficulty: "medio",
    explanation: "N (norte) dentro de TORO: TOR + N + O = TORNO.",
    hint: nil,
    active: true,
    daily_eligible: false
  )
    Cryptic.create!(
      source_id: source_id,
      statement: statement,
      enumeration: "(#{AnswerNormalizer.call(answer).length})",
      answer: answer,
      definitions: definitions,
      indicators: indicators,
      material: material,
      cryptic_type: cryptic_type,
      difficulty: difficulty,
      explanation: explanation,
      hint: hint,
      active: active,
      daily_eligible: daily_eligible
    )
  end

  def create_double_definition_cryptic!(**attributes)
    create_cryptic!(
      statement: "Golpe fuerte o bebida de malta",
      answer: "PUNCH",
      definitions: [ "Golpe fuerte", "bebida de malta" ],
      indicators: [],
      material: [],
      cryptic_type: "doble_definicion",
      difficulty: "facil",
      hint: "Pensá en inglés.",
      explanation: "PUNCH significa golpe y también es una bebida de malta.",
      **attributes
    )
  end
end
