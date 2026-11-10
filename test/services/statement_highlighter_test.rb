require "test_helper"

class StatementHighlighterTest < ActiveSupport::TestCase
  test "wraps the first word-bounded occurrence of a fragment in mark" do
    result = StatementHighlighter.call(
      statement: "Amor loco da una fruta del bosque",
      fragments: [ fragment("una fruta del bosque", "definition") ]
    )

    assert_equal(
      "Amor loco da <mark class=\"hint-highlight--definition\">una fruta del bosque</mark>",
      result
    )
  end

  test "a short fragment is matched only at a word boundary, not inside another word" do
    result = StatementHighlighter.call(
      statement: "colabora con la receta",
      fragments: [ fragment("la", "indicator") ]
    )

    assert_equal(
      "colabora con <mark class=\"hint-highlight--indicator\">la</mark> receta",
      result
    )
  end

  test "a short fragment is not matched inside a word followed by an accented letter" do
    result = StatementHighlighter.call(
      statement: "miércoles y mi casa",
      fragments: [ fragment("mi", "indicator") ]
    )

    assert_equal(
      "miércoles y <mark class=\"hint-highlight--indicator\">mi</mark> casa",
      result
    )
  end

  test "a short fragment is not matched inside a word followed by an ñ" do
    result = StatementHighlighter.call(
      statement: "niño y ni casa",
      fragments: [ fragment("ni", "indicator") ]
    )

    assert_equal(
      "niño y <mark class=\"hint-highlight--indicator\">ni</mark> casa",
      result
    )
  end

  test "a fragment ending in an accented letter is still matched at a word boundary" do
    result = StatementHighlighter.call(
      statement: "Él dijo sí.",
      fragments: [ fragment("sí", "indicator") ]
    )

    assert_equal(
      "Él dijo <mark class=\"hint-highlight--indicator\">sí</mark>.",
      result
    )
  end

  test "falls back to a plain match when there is no word-bounded occurrence" do
    result = StatementHighlighter.call(
      statement: "colabora con la propuesta",
      fragments: [ fragment("labora", "indicator") ]
    )

    assert_equal(
      "co<mark class=\"hint-highlight--indicator\">labora</mark> con la propuesta",
      result
    )
  end

  test "a fragment that overlaps an already accepted one is skipped" do
    result = StatementHighlighter.call(
      statement: "una fruta del bosque",
      fragments: [ fragment("una fruta", "definition"), fragment("fruta del bosque", "indicator") ]
    )

    assert_equal(
      "<mark class=\"hint-highlight--definition\">una fruta</mark> del bosque",
      result
    )
  end

  test "a missing fragment is simply not highlighted" do
    result = StatementHighlighter.call(
      statement: "una fruta del bosque",
      fragments: [ fragment("no está en el enunciado", "definition") ]
    )

    assert_equal "una fruta del bosque", result
  end

  test "statement text is always escaped and never interpreted as HTML" do
    result = StatementHighlighter.call(
      statement: "<b>una</b> fruta del bosque",
      fragments: [ fragment("fruta del bosque", "definition") ]
    )

    assert_equal(
      "&lt;b&gt;una&lt;/b&gt; <mark class=\"hint-highlight--definition\">fruta del bosque</mark>",
      result
    )
    assert_not_includes result, "<b>"
  end

  test "escapes fragment text that contains HTML" do
    result = StatementHighlighter.call(
      statement: "una <script>alert(1)</script> fruta",
      fragments: [ fragment("<script>alert(1)</script>", "indicator") ]
    )

    assert_not_includes result, "<script>alert(1)</script>"
    assert result.html_safe?
  end

  private
    def fragment(text, kind)
      StatementHighlighter::Fragment.new(text: text, css_class: "hint-highlight--#{kind}")
    end
end
