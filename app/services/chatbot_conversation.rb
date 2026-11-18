class ChatbotConversation
  SESSION_KEY = :chatbot_history
  MAX_HISTORY = 10

  Entry = Struct.new(:role, :node, :label, keyword_init: true)

  def initialize(session:, script: ChatbotScript.default)
    @session = session
    @script = script
  end

  def history
    effective_history_ids.map { |id| script.node(id) }
  end

  def current_node
    history.last
  end

  def go_to(node_id)
    option = options.find { |candidate| candidate.target == node_id.to_s }
    return nil unless option

    node = script.node(option.target)
    self.history_ids = (effective_history_ids + [ node.id ]).last(MAX_HISTORY)
    node
  end

  def options
    options_for(current_node)
  end

  def timeline
    nodes = history
    entries = [ Entry.new(role: :bot, node: nodes.first) ]

    nodes.each_cons(2) do |previous_node, node|
      label = label_for_transition(previous_node, node)
      entries << Entry.new(role: :player, label: label) if label
      entries << Entry.new(role: :bot, node: node)
    end

    entries
  end

  private
    attr_reader :session, :script

    def valid_history_ids
      (session[SESSION_KEY] || []).select { |id| script.node(id) }
    end

    def effective_history_ids
      ids = valid_history_ids
      ids.empty? ? [ script.start_id ] : ids
    end

    def history_ids=(ids)
      session[SESSION_KEY] = ids
    end

    def options_for(node)
      return node.options if node.id == script.start_id

      node.options + [ ChatbotScript::Option.new(label: I18n.t("chatbot.back_to_menu"), target: script.start_id) ]
    end

    def label_for_transition(from_node, to_node)
      options_for(from_node).find { |option| option.target == to_node.id }&.label
    end
end
