if Cryptic.where(daily_eligible: true).exists?
  puts "Crípticos elegibles para el críptico del día: ya hay crípticos marcados, no se tocó nada."
else
  cryptic_ids = Cryptic::DIFFICULTIES.flat_map do |difficulty|
    Cryptic.active.where(difficulty: difficulty).order(:source_id).limit(3).pluck(:id)
  end
  Cryptic.where(id: cryptic_ids).update_all(daily_eligible: true) if cryptic_ids.any?
  puts "Crípticos marcados como elegibles para el críptico del día: #{cryptic_ids.size}"
end
