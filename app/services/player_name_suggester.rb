class PlayerNameSuggester
  MAX_NAME_LENGTH = 20

  def self.call(name)
    new(name).call
  end

  def initialize(name)
    @name = name
  end

  def call
    counter = 2

    loop do
      candidate = build_candidate(counter)
      return candidate unless taken?(candidate)
      counter += 1
    end
  end

  private
    attr_reader :name

    def build_candidate(counter)
      suffix = "_#{counter}"
      base = name[0, MAX_NAME_LENGTH - suffix.length]
      "#{base}#{suffix}"
    end

    def taken?(candidate)
      Player.taken?(candidate) || BlockedName.taken?(candidate)
    end
end
