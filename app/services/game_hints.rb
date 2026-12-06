class GameHints
  Hint = Struct.new(:key, :number, :label, :body, keyword_init: true)

  def initialize(game)
    @game = game
    @cryptic = game.cryptic
  end

  def available
    @available ||= build_available
  end

  def available_count
    available.size
  end

  def revealed
    available.first(@game.hints_used)
  end

  def next_hint
    available[@game.hints_used]
  end

  def next_hint_number
    next_hint&.number
  end

  def can_request_more?
    @game.hints_used < available_count
  end

  def highlighted_statement
    StatementHighlighter.call(statement: @cryptic.statement, fragments: fragments_to_highlight)
  end

  private
    def build_available
      bodies.reject { |_key, body| body.blank? }.each_with_index.map do |(key, body), index|
        Hint.new(key: key, number: index + 1, label: I18n.t("games.hints.labels.#{key}"), body: body)
      end
    end

    def bodies
      {
        type: I18n.t("cryptics.types.#{@cryptic.cryptic_type}"),
        definition: joined(@cryptic.definitions),
        indicator_and_material: joined(@cryptic.indicators + @cryptic.material),
        help: @cryptic.hint
      }
    end

    def joined(values)
      values.join(" / ")
    end

    def fragments_to_highlight
      revealed_keys = revealed.map(&:key)
      fragments = []
      fragments += highlight_fragments(@cryptic.definitions, "definition") if revealed_keys.include?(:definition)

      if revealed_keys.include?(:indicator_and_material)
        fragments += highlight_fragments(@cryptic.indicators, "indicator")
        fragments += highlight_fragments(@cryptic.material, "material")
      end

      fragments
    end

    def highlight_fragments(texts, kind)
      texts.map { |text| StatementHighlighter::Fragment.new(text: text, css_class: "hint-highlight--#{kind}") }
    end
end
