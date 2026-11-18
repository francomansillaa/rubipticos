require "test_helper"

class DailyEligibleSeedTest < ActiveSupport::TestCase
  include CrypticBuilderTestHelper

  SEED_FILE = Rails.root.join("db/seeds/03_daily_eligible.rb")

  test "marks up to 3 active cryptics per difficulty as eligible, ordered by source_id" do
    extra_facil = create_cryptic!(source_id: "cr-004", answer: "LORO", difficulty: "facil")

    load_seed

    assert_equal %w[cr-001 cr-002 cr-003], Cryptic.where(daily_eligible: true, difficulty: "facil").order(:source_id).pluck(:source_id)
    assert_equal %w[cr-014], Cryptic.where(daily_eligible: true, difficulty: "medio").pluck(:source_id)
    assert_equal %w[cr-030], Cryptic.where(daily_eligible: true, difficulty: "avanzado").pluck(:source_id)
    assert_not extra_facil.reload.daily_eligible?
  end

  test "ignores inactive cryptics" do
    load_seed

    assert_not cryptics(:medio_inactivo).reload.daily_eligible?
  end

  test "does not fail when a difficulty has no active cryptics" do
    Cryptic.where(difficulty: "avanzado").destroy_all

    assert_nothing_raised { load_seed }

    assert_equal %w[cr-001 cr-002 cr-003], Cryptic.where(daily_eligible: true, difficulty: "facil").order(:source_id).pluck(:source_id)
    assert_equal %w[cr-014], Cryptic.where(daily_eligible: true, difficulty: "medio").pluck(:source_id)
    assert_empty Cryptic.where(daily_eligible: true, difficulty: "avanzado")
  end

  test "is idempotent when some cryptics are already marked as eligible" do
    cryptics(:facil).update!(daily_eligible: true)

    load_seed

    assert_equal [ cryptics(:facil) ], Cryptic.where(daily_eligible: true).to_a
  end

  private
    def load_seed
      capture_io { load SEED_FILE }
    end
end
