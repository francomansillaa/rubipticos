User.find_or_create_by!(email_address: "admin@rubipticos.com") do |user|
  user.password = "admin123456"
  user.password_confirmation = "admin123456"
  user.role = :admin
  user.active = true
end

User.find_or_create_by!(email_address: "editor@rubipticos.com") do |user|
  user.password = "editor123456"
  user.password_confirmation = "editor123456"
  user.role = :score_editor
  user.active = true
end

Setting.find_or_create_by!(source_url: "https://ecorrons.github.io/cryptics-api") do |setting|
  setting.welcome_text = "Bienvenido a Rubípticos"
end

cryptic_type_scores = {
  anagrama: 100,
  oculta: 100,
  charada: 120,
  contenedor: 120,
  inversion: 110,
  supresion: 110,
  homofono: 130,
  doble_definicion: 90,
  iniciales: 80,
  finales: 80,
  sustitucion: 120,
  simbolos: 130,
  combinada: 150
}

cryptic_type_scores.each do |cryptic_type, points|
  CrypticTypeScore.find_or_create_by!(cryptic_type: cryptic_type) do |record|
    record.points = points
  end
end

difficulty_settings = [
  { difficulty: :facil, multiplier: 1.0, reference_seconds: 180 },
  { difficulty: :medio, multiplier: 1.5, reference_seconds: 300 },
  { difficulty: :avanzado, multiplier: 2.0, reference_seconds: 480 }
]

difficulty_settings.each do |attrs|
  DifficultySetting.find_or_create_by!(difficulty: attrs[:difficulty]) do |record|
    record.multiplier = attrs[:multiplier]
    record.reference_seconds = attrs[:reference_seconds]
  end
end
