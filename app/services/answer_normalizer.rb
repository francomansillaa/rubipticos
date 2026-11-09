class AnswerNormalizer
  ENYE_PLACEHOLDER = "\u0001"
  COMBINING_MARKS = /[\u0300-\u036f]/
  NON_LETTER = /[^A-Z#{ENYE_PLACEHOLDER}]/

  def self.call(text)
    new(text).call
  end

  def initialize(text)
    @text = text.to_s
  end

  def call
    return "" if text.blank?

    text
      .unicode_normalize(:nfc)
      .upcase
      .gsub("Ñ", ENYE_PLACEHOLDER)
      .unicode_normalize(:nfd)
      .gsub(COMBINING_MARKS, "")
      .gsub(NON_LETTER, "")
      .gsub(ENYE_PLACEHOLDER, "Ñ")
  end

  private

  attr_reader :text
end
