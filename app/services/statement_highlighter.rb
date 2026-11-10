class StatementHighlighter
  include ActionView::Helpers::TagHelper
  include ActionView::Helpers::OutputSafetyHelper

  Fragment = Struct.new(:text, :css_class, keyword_init: true)

  def self.call(statement:, fragments:)
    new(statement: statement, fragments: fragments).call
  end

  def initialize(statement:, fragments:)
    @statement = statement.to_s
    @fragments = fragments
  end

  def call
    safe_join(segments_for(accepted_ranges))
  end

  private
    def accepted_ranges
      ranges = []

      @fragments.each do |fragment|
        range = find_range(fragment.text, ranges)
        ranges << [ range, fragment ] if range
      end

      ranges.sort_by { |range, _| range.first }
    end

    def find_range(text, existing_ranges)
      return nil if text.blank?

      range = word_bounded_range(text) || simple_range(text)
      return nil if range.nil? || overlaps?(range, existing_ranges)

      range
    end

    def word_bounded_range(text)
      match = @statement.match(/(?<![[:alnum:]_])#{Regexp.escape(text)}(?![[:alnum:]_])/)
      match && (match.begin(0)...match.end(0))
    end

    def simple_range(text)
      index = @statement.index(text)
      index && (index...(index + text.length))
    end

    def overlaps?(range, existing_ranges)
      existing_ranges.any? { |other_range, _| range.first < other_range.last && other_range.first < range.last }
    end

    def segments_for(ranges)
      segments = []
      cursor = 0

      ranges.each do |range, fragment|
        segments << @statement[cursor...range.first]
        segments << content_tag(:mark, @statement[range], class: fragment.css_class)
        cursor = range.last
      end

      segments << @statement[cursor..]
      segments
    end
end
