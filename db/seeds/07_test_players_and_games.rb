required_cryptic_source_ids = (1..10).map { |n| format("seed-%03d", n) }
cryptics_by_source_id = Cryptic.where(source_id: required_cryptic_source_ids).index_by(&:source_id)
missing_source_ids = required_cryptic_source_ids - cryptics_by_source_id.keys

if missing_source_ids.any?
  raise "Missing test cryptics #{missing_source_ids.join(', ')}. Run db/seeds/06_test_cryptics.rb first."
end

players = [
  { name: "Demo Ana", blocked: false, current_streak: 10, best_streak: 10, last_played_on: Date.current },
  { name: "Demo Bruno", blocked: false, current_streak: 4, best_streak: 4, last_played_on: Date.current },
  { name: "Demo Carla", blocked: false, current_streak: 0, best_streak: 6, last_played_on: Date.current - 20 },
  { name: "Demo Diego", blocked: false, current_streak: 2, best_streak: 3, last_played_on: Date.current },
  { name: "Demo Elena", blocked: false, current_streak: 2, best_streak: 2, last_played_on: Date.current },
  { name: "Demo Fede", blocked: false, current_streak: 0, best_streak: 3, last_played_on: Date.current - 2 },
  { name: "Demo Oculto", blocked: true, current_streak: 10, best_streak: 10, last_played_on: Date.current }
]

games = [
  { player: "Demo Ana", cryptic: "seed-009", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 200, streak_days: 10, points: 450, finished_at: Time.current - 5.minutes },
  { player: "Demo Ana", cryptic: "seed-001", status: "solved", hints_used: 0, attempts_count: 2,
    solved_seconds: 100, streak_days: 10, points: 300, finished_at: Time.current - 3.days },
  { player: "Demo Ana", cryptic: "seed-002", status: "solved", hints_used: 0, attempts_count: 3,
    solved_seconds: 30, streak_days: 10, points: 150, finished_at: Time.current - 16.days },

  { player: "Demo Bruno", cryptic: "seed-005", status: "solved", hints_used: 1, attempts_count: 2,
    solved_seconds: 240, streak_days: 4, points: 144, finished_at: Time.current - 12.minutes },
  { player: "Demo Bruno", cryptic: "seed-003", status: "solved", hints_used: 2, attempts_count: 1,
    solved_seconds: 45, streak_days: 4, points: 72, finished_at: Time.current - 5.days },
  { player: "Demo Bruno", cryptic: "seed-010", status: "solved", hints_used: 3, attempts_count: 4,
    solved_seconds: 400, streak_days: 4, points: 108, finished_at: Time.current - 18.days },

  { player: "Demo Carla", cryptic: "seed-004", status: "solved", hints_used: 4, attempts_count: 5,
    solved_seconds: 1000, streak_days: 1, points: 10, finished_at: Time.current - 20.days },
  { player: "Demo Carla", cryptic: "seed-006", status: "surrendered", hints_used: 0, attempts_count: 3,
    solved_seconds: nil, streak_days: nil, points: 0, finished_at: Time.current - 21.days },

  { player: "Demo Diego", cryptic: "seed-002", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 55, streak_days: 2, points: 110, finished_at: Time.current - 8.minutes },
  { player: "Demo Diego", cryptic: "seed-001", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 150, streak_days: 2, points: 220, finished_at: Time.current - 4.days },
  { player: "Demo Diego", cryptic: "seed-007", status: "surrendered", hints_used: 0, attempts_count: 2,
    solved_seconds: nil, streak_days: nil, points: 0, finished_at: Time.current - 2.days },

  { player: "Demo Elena", cryptic: "seed-002", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 15, streak_days: 2, points: 110, finished_at: Time.current - 15.minutes },
  { player: "Demo Elena", cryptic: "seed-001", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 20, streak_days: 2, points: 220, finished_at: Time.current - 6.days },

  { player: "Demo Fede", cryptic: "seed-009", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 250, streak_days: 3, points: 345, finished_at: Time.current - 2.days },
  { player: "Demo Fede", cryptic: "seed-003", status: "solved", hints_used: 1, attempts_count: 2,
    solved_seconds: 40, streak_days: 3, points: 92, finished_at: Time.current - 25.days },

  { player: "Demo Oculto", cryptic: "seed-007", status: "solved", hints_used: 0, attempts_count: 1,
    solved_seconds: 100, streak_days: 10, points: 450, finished_at: Time.current - 10.minutes }
]

wrong_guess = "INCORRECTA"

players_by_name = players.each_with_object({}) do |attributes, memo|
  player = Player.find_or_initialize_by(name: attributes[:name])
  player.assign_attributes(attributes.except(:name))
  player.save!
  memo[attributes[:name]] = player
end

games.each do |attributes|
  player = players_by_name.fetch(attributes[:player])
  cryptic = cryptics_by_source_id.fetch(attributes[:cryptic])
  solved_seconds = attributes[:solved_seconds]
  finished_at = attributes[:finished_at]
  started_at = solved_seconds ? finished_at - solved_seconds.seconds : finished_at - 3.minutes

  game = Game.find_or_initialize_by(player: player, cryptic_id: cryptic.id)
  game.assign_attributes(
    status: attributes[:status],
    hints_used: attributes[:hints_used],
    points: attributes[:points],
    streak_days: attributes[:streak_days],
    started_at: started_at,
    finished_at: finished_at
  )
  game.save!

  next if game.attempts.exists?

  solved = attributes[:status] == "solved"
  wrong_attempts_count = attributes[:attempts_count] - (solved ? 1 : 0)
  wrong_attempts_count.times { game.attempts.create!(guess: wrong_guess, correct: false) }
  game.attempts.create!(guess: cryptic.answer, correct: true) if solved
end
