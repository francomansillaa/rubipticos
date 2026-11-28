class ChatbotScript
  Node = Struct.new(:id, :title, :message, :options, keyword_init: true)
  Option = Struct.new(:label, :target, keyword_init: true)

  PATH = Rails.root.join("config/chatbot.yml")

  def self.default
    new(YAML.safe_load_file(PATH))
  end

  def initialize(data)
    @start_id = data.fetch("start")
    @nodes = data.fetch("nodes").to_h { |id, node_data| [ id, build_node(id, node_data) ] }
  end

  attr_reader :start_id, :nodes

  def node(id)
    nodes[id.to_s]
  end

  private
    def build_node(id, node_data)
      options = (node_data["options"] || []).map do |option_data|
        Option.new(label: option_data.fetch("label"), target: option_data.fetch("next"))
      end

      Node.new(id: id, title: node_data["title"], message: node_data.fetch("message"), options: options)
    end
end
