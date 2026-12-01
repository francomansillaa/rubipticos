require "test_helper"

class ChatbotScreensTest < ActionDispatch::IntegrationTest
  setup do
    post player_path, params: { player: { name: "Jugadora Asistente" } }
    @script = ChatbotScript.default
    @start_node = @script.node(@script.start_id)
  end

  test "the panel is a region with the assistant name and a labelled close button" do
    get root_url

    assert_response :success
    assert_select "#chatbot-widget section#chatbot-panel.chatbot-panel[role='region'][aria-label=?]", "Asistente de reglas" do
      assert_select ".chatbot-header h2.chatbot-header-title", text: "Asistente de reglas"
      assert_select ".chatbot-header button.chatbot-close[aria-label=?]", "Cerrar el asistente", count: 1
      assert_select "turbo-frame#chatbot.chatbot-frame[src=?]", chatbot_path
    end
    assert_select "#chatbot-panel [style]", count: 0
  end

  test "the panel keeps the open and close behaviour of the assistant controller" do
    get root_url

    assert_response :success
    assert_select "body[data-controller='chatbot'][data-action=?]", "keydown.esc@document->chatbot#close"
    assert_select "#chatbot-panel[data-chatbot-target='panel'].d-none"
    assert_select "#chatbot-panel button.chatbot-close[data-action='chatbot#close']"
  end

  test "the body shows the message and one option button per option with a hidden chevron" do
    get chatbot_path

    assert_response :success
    assert_select ".chatbot-body p.chatbot-message", text: @start_node.message
    assert_select ".chatbot-body p.chatbot-prompt", text: "¿Qué querés ver ahora?"
    assert_select ".chatbot-options form.button_to", count: @start_node.options.size
    assert_select ".chatbot-options button.chatbot-option", count: @start_node.options.size do
      assert_select "span.chatbot-option-arrow[aria-hidden='true']", text: "›"
    end
    assert_select ".chatbot-options button.chatbot-option", text: /¿Qué es un críptico\?/
  end

  test "the start node has no title of its own nor a footer" do
    get chatbot_path

    assert_response :success
    assert_select ".chatbot-node-title", count: 0
    assert_select ".chatbot-footer", count: 0
  end

  test "another node shows its title and a footer to go back to the menu" do
    patch chatbot_path, params: { node: "statement_parts" }

    get chatbot_path

    assert_response :success
    assert_select ".chatbot-body h3.chatbot-node-title", text: "Partes del enunciado"
    assert_select ".chatbot-footer button.chatbot-back", text: /Volver al menú/ do
      assert_select "span[aria-hidden='true']", text: "←"
    end
    assert_select ".chatbot-options button.chatbot-option", count: @script.node("statement_parts").options.size
    assert_select ".chatbot-options button.chatbot-option", text: /Volver al menú/, count: 0
  end

  test "the footer button returns to the start node and the menu is kept in the session" do
    patch chatbot_path, params: { node: "statement_parts" }
    assert_equal "statement_parts", session[ChatbotConversation::SESSION_KEY]

    patch chatbot_path, params: { node: @script.start_id }
    assert_redirected_to chatbot_path
    assert_equal @script.start_id, session[ChatbotConversation::SESSION_KEY]

    get chatbot_path
    assert_select ".chatbot-footer", count: 0
    assert_select ".chatbot-body p.chatbot-message", text: @start_node.message
  end

  test "navigating between nodes keeps the body and the options of the visited node" do
    @script.node("cryptic_types").options.each do |option|
      patch chatbot_path, params: { node: option.target }

      get chatbot_path

      assert_response :success
      node = @script.node(option.target)
      assert_select ".chatbot-body h3.chatbot-node-title", text: node.title
      assert_select ".chatbot-body p.chatbot-message", text: /#{Regexp.escape(node.message.lines.first.strip)}/
      assert_select ".chatbot-options button.chatbot-option", count: node.options.size
      assert_select ".chatbot-footer button.chatbot-back", count: 1
    end
  end
end
