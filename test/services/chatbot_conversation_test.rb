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
        "hints" => { "message" => "Pistas" },
        "other" => { "message" => "Otro nodo" }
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

  test "go_to ignores a node that exists but is not an option of the current node" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)

    assert_nil conversation.go_to("other")
    assert_equal "welcome", conversation.current_node.id
    assert_equal [ "welcome" ], conversation.history.map(&:id)
  end

  test "the start node does not offer to go back to the menu" do
    conversation = ChatbotConversation.new(session: {}, script: @script)

    labels = conversation.options.map(&:label)
    assert_not_includes labels, I18n.t("chatbot.back_to_menu")
  end

  test "any other node offers to go back to the menu pointing at the start node" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)
    conversation.go_to("hints")

    back_option = conversation.options.last
    assert_equal I18n.t("chatbot.back_to_menu"), back_option.label
    assert_equal "welcome", back_option.target
  end

  test "volver al menu is reachable and appends the start node to the history" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)
    conversation.go_to("hints")

    conversation.go_to("welcome")

    assert_equal %w[welcome hints welcome], conversation.history.map(&:id)
  end

  test "history is trimmed to the last MAX_HISTORY nodes" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)

    12.times do
      conversation.go_to(conversation.current_node.id == "welcome" ? "hints" : "welcome")
    end

    assert_equal ChatbotConversation::MAX_HISTORY, conversation.history.size
  end

  test "ignores history ids that no longer exist in the script and falls back to the start node" do
    session = { ChatbotConversation::SESSION_KEY => %w[missing] }
    conversation = ChatbotConversation.new(session: session, script: @script)

    assert_equal "welcome", conversation.current_node.id
    assert_equal [ "welcome" ], conversation.history.map(&:id)
  end

  test "an empty history falls back to a single start node" do
    conversation = ChatbotConversation.new(session: {}, script: @script)

    assert_equal [ "welcome" ], conversation.history.map(&:id)
  end

  test "resumes in the middle of a long conversation after the history was trimmed to the last 10 nodes" do
    session = { ChatbotConversation::SESSION_KEY => %w[hints welcome hints welcome hints welcome hints welcome hints welcome] }
    conversation = ChatbotConversation.new(session: session, script: @script)

    assert_equal 10, conversation.history.size
    assert_equal "hints", conversation.history.first.id
    assert_equal "welcome", conversation.current_node.id
  end

  test "timeline alternates bot messages with the player's chosen label" do
    session = {}
    conversation = ChatbotConversation.new(session: session, script: @script)
    conversation.go_to("hints")

    timeline = conversation.timeline

    assert_equal [ :bot, :player, :bot ], timeline.map(&:role)
    assert_equal "Hola", timeline[0].node.message
    assert_equal "Ir a hints", timeline[1].label
    assert_equal "Pistas", timeline[2].node.message
  end

  test "timeline keeps the label of the first option when two options point to the same node" do
    script = ChatbotScript.new(
      "start" => "welcome",
      "nodes" => {
        "welcome" => {
          "message" => "Hola",
          "options" => [
            { "label" => "Primera", "next" => "hints" },
            { "label" => "Segunda", "next" => "hints" }
          ]
        },
        "hints" => { "message" => "Pistas" }
      }
    )
    session = {}
    conversation = ChatbotConversation.new(session: session, script: script)
    conversation.go_to("hints")

    player_entry = conversation.timeline.find { |entry| entry.role == :player }
    assert_equal "Primera", player_entry.label
  end

  test "timeline skips the player bubble when the stored history has no valid transition between two nodes" do
    session = { ChatbotConversation::SESSION_KEY => %w[other hints] }
    conversation = ChatbotConversation.new(session: session, script: @script)

    timeline = conversation.timeline

    assert_equal [ :bot, :bot ], timeline.map(&:role)
  end
end
