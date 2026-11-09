class AddCrypticTypeAndDifficultyChecksToCryptics < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :cryptics,
      "cryptic_type IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')",
      name: "cryptics_cryptic_type_values"
    add_check_constraint :cryptics,
      "difficulty IN ('facil', 'medio', 'avanzado')",
      name: "cryptics_difficulty_values"
  end
end
