class GameHints
  Hint = Struct.new(:number, :label, :body, keyword_init: true)

  def initialize(game)
    @game = game
    @cryptic = game.cryptic
  end

  def revealed
    (1..@game.hints_used).map { |number| hint_for(number) }
  end

  def next_hint_number
    @game.hints_used + 1
  end

  def can_request_more?
    @game.hints_used < Game::MAX_HINTS
  end

  def highlighted_statement
    StatementHighlighter.call(statement: @cryptic.statement, fragments: fragments_to_highlight)
  end

  private
    def hint_for(number)
      case number
      when 1 then Hint.new(number: 1, label: I18n.t("games.hints.labels.type"), body: type_body)
      when 2 then Hint.new(number: 2, label: I18n.t("games.hints.labels.definition"), body: joined(@cryptic.definitions))
      when 3 then Hint.new(number: 3, label: I18n.t("games.hints.labels.indicator_and_material"), body: indicator_and_material_body)
      when 4 then Hint.new(number: 4, label: I18n.t("games.hints.labels.help"), body: @cryptic.hint)
      end
    end

    def type_body
      I18n.t("cryptics.types.#{@cryptic.cryptic_type}")
    end

    def indicator_and_material_body
      return I18n.t("games.hints.double_definition_notice") if @cryptic.doble_definicion?

      joined(@cryptic.indicators + @cryptic.material)
    end

    def joined(values)
      values.join(" / ")
    end

    def fragments_to_highlight
      fragments = []
      fragments += highlight_fragments(@cryptic.definitions, "definition") if @game.hints_used >= 2

      if @game.hints_used >= 3 && !@cryptic.doble_definicion?
        fragments += highlight_fragments(@cryptic.indicators, "indicator")
        fragments += highlight_fragments(@cryptic.material, "material")
      end

      fragments
    end

    def highlight_fragments(texts, kind)
      texts.map { |text| StatementHighlighter::Fragment.new(text: text, css_class: "hint-highlight--#{kind}") }
    end
end
