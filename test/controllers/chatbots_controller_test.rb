require "test_helper"

class ChatbotsControllerTest < ActionDispatch::IntegrationTest
  test "show renders the start node's message and a button per option" do
    script = ChatbotScript.default
    start_node = script.node(script.start_id)

    get chatbot_path

    assert_response :success
    assert_includes response.body, start_node.message
    assert_select "form[action^='#{chatbot_path}']", count: start_node.options.size
  end

  test "update moves to another node and show reflects it with a way back to the menu" do
    script = ChatbotScript.default
    target = script.node(script.start_id).options.first.target

    patch chatbot_path, params: { node: target }
    assert_redirected_to chatbot_path

    get chatbot_path
    assert_includes response.body, script.node(target).message
    assert_includes response.body, I18n.t("chatbot.back_to_menu")
  end

  test "an unknown node does not change anything nor raise an error" do
    patch chatbot_path, params: { node: "does-not-exist" }
    assert_redirected_to chatbot_path

    get chatbot_path
    start_node = ChatbotScript.default.node(ChatbotScript.default.start_id)
    assert_includes response.body, start_node.message
  end

  test "works for a visitor without a player and without an admin session" do
    get chatbot_path
    assert_response :success
  end

  test "an array shaped node parameter does not raise an error" do
    patch "/chatbot", params: { node: [ "x" ] }
    assert_redirected_to chatbot_path
  end

  test "a hash shaped node parameter does not raise an error" do
    patch "/chatbot", params: { node: { a: "b" } }
    assert_redirected_to chatbot_path
  end

  test "the current node is stored in the session and the player cookie is not touched" do
    post player_path, params: { player: { name: "Jugadora Cookie" } }
    token_cookie = cookies[PlayerIdentification::TOKEN_COOKIE_NAME]
    script = ChatbotScript.default
    target = script.node(script.start_id).options.first.target

    patch chatbot_path, params: { node: target }

    assert_equal [ script.start_id, target ], session[ChatbotConversation::SESSION_KEY]
    assert_predicate token_cookie, :present?
    assert_equal token_cookie, cookies[PlayerIdentification::TOKEN_COOKIE_NAME]
  end
end
