class ChatbotConversation
  SESSION_KEY = :chatbot_node

  def initialize(session:, script: ChatbotScript.default)
    @session = session
    @script = script
  end

  def current_node
    script.node(session[SESSION_KEY]) || start_node
  end

  def go_to(node_id)
    node = script.node(node_id)
    return nil unless node

    session[SESSION_KEY] = node.id
    node
  end

  def options
    current_node.options
  end

  def back_option
    return nil if current_node.id == script.start_id

    ChatbotScript::Option.new(label: I18n.t("chatbot.back_to_menu"), target: script.start_id)
  end

  private
    attr_reader :session, :script

    def start_node
      script.node(script.start_id)
    end
end
