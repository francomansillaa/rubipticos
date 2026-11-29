module HowToPlayHelper
  def how_to_play_rule_groups
    {
      "hints" => %w[attempts steps double_def surrender],
      "scoring" => %w[formula modifiers minimum],
      "streaks" => %w[increment same_day reset]
    }
  end
end
