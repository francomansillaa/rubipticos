require "test_helper"

class ChatbotConversationTest < ActiveSupport::TestCase
  setup do
    @script = ChatbotScript.new(
      "start" => "welcome",
      "nodes" => {
        "welcome" => {
          "message" => "Hola",
          "options" => [ { "label" => "Ir a hints", "next" => "hints" } ]
        },
        "hints" => { "message" => "Pistas" }
      }
    )
  end

  test "starts at the start node" do
    conversation = ChatbotConversation.new(session: {}, script: @script)

    assert_equal "welcome", conversation.current_node.id
  end

  test "go_to changes node and stores it in the session" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)

    conversation.go_to("hints")

    other_conversation = ChatbotConversation.new(session: session, script: @script)
    assert_equal "hints", other_conversation.current_node.id
  end

  test "go_to ignores an unknown node and keeps the current one" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)
    conversation.go_to("hints")

    assert_nil conversation.go_to("nope")
    assert_equal "hints", conversation.current_node.id
  end

  test "returns to the start node when the stored node no longer exists" do
    session = { ChatbotConversation::SESSION_KEY => "missing" }
    conversation = ChatbotConversation.new(session: session, script: @script)

    assert_equal "welcome", conversation.current_node.id
  end

  test "the options of a node are the ones declared in the script" do
    conversation = ChatbotConversation.new(session: {}, script: @script)

    assert_equal [ "Ir a hints" ], conversation.options.map(&:label)
  end

  test "the start node does not offer to go back to the menu" do
    conversation = ChatbotConversation.new(session: {}, script: @script)

    assert_nil conversation.back_option
  end

  test "any other node offers to go back to the menu pointing at the start node" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)
    conversation.go_to("hints")

    back_option = conversation.back_option
    assert_equal I18n.t("chatbot.back_to_menu"), back_option.label
    assert_equal "welcome", back_option.target
    assert_not_includes conversation.options.map(&:label), back_option.label
  end
end
