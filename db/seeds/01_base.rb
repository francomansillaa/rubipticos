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

Setting.first_or_create!(source_url: "https://ecorrons.github.io/cryptics-api", welcome_text: "Bienvenido a Rubípticos")

%i[anagrama oculta charada contenedor inversion supresion homofono doble_definicion iniciales finales sustitucion simbolos combinada].each do |cryptic_type|
  CrypticTypeScore.find_or_create_by!(cryptic_type: cryptic_type) do |record|
    record.points = 100
  end
end

difficulty_settings = [
  { difficulty: :facil, multiplier: 1, reference_seconds: 60 },
  { difficulty: :medio, multiplier: 2, reference_seconds: 180 },
  { difficulty: :avanzado, multiplier: 3, reference_seconds: 300 }
]

difficulty_settings.each do |attrs|
  DifficultySetting.find_or_create_by!(difficulty: attrs[:difficulty]) do |record|
    record.multiplier = attrs[:multiplier]
    record.reference_seconds = attrs[:reference_seconds]
  end
end
