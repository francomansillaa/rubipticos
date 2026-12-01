require "test_helper"

class GamesHelperTest < ActionView::TestCase
  test "the scoring note spells out the hint penalty with a decimal comma" do
    assert_equal "Cada pista te resta 0,20 del factor de pistas. Si te rendís, la partida suma 0 puntos.",
      scoring_note
  end

  test "the time factor note spells out the maximum time factor" do
    assert_equal "Si resolvés dentro de la referencia de tiempo de tu dificultad, el factor de tiempo es 1.",
      time_factor_note
  end
end
