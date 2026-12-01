require "test_helper"

class ChatbotScriptTest < ActiveSupport::TestCase
  test "builds nodes and options from a hash" do
    script = ChatbotScript.new(
      "start" => "welcome",
      "nodes" => {
        "welcome" => {
          "message" => "Hola",
          "options" => [ { "label" => "Más info", "next" => "info" } ]
        },
        "info" => { "title" => "Tema", "message" => "Info" }
      }
    )

    assert_equal "welcome", script.start_id

    welcome = script.node("welcome")
    assert_nil welcome.title
    assert_equal "Hola", welcome.message
    assert_equal 1, welcome.options.size
    assert_equal "Más info", welcome.options.first.label
    assert_equal "info", welcome.options.first.target

    info = script.node("info")
    assert_equal "Tema", info.title
    assert_equal "Info", info.message
    assert_equal [], info.options
  end

  test "returns nil for an unknown node" do
    script = ChatbotScript.new("start" => "welcome", "nodes" => { "welcome" => { "message" => "Hola" } })

    assert_nil script.node("nope")
  end

  test "returns nil when asked for a nil node" do
    script = ChatbotScript.new("start" => "welcome", "nodes" => { "welcome" => { "message" => "Hola" } })

    assert_nil script.node(nil)
  end

  test "the real script has a start node" do
    script = ChatbotScript.default

    assert script.node(script.start_id)
  end

  test "all options in the real script point to existing nodes" do
    script = ChatbotScript.default

    script.nodes.each_value do |node|
      node.options.each do |option|
        assert script.node(option.target), "#{node.id} has an option pointing to missing node #{option.target}"
      end
    end
  end

  test "all nodes in the real script are reachable from the start node" do
    script = ChatbotScript.default

    visited = []
    queue = [ script.start_id ]

    until queue.empty?
      id = queue.shift
      next if visited.include?(id)

      visited << id
      node = script.node(id)
      queue.concat(node.options.map(&:target))
    end

    assert_equal script.nodes.keys.sort, visited.sort
  end

  test "every node of the real script has a title except the start node" do
    script = ChatbotScript.default

    assert_nil script.node(script.start_id).title

    script.nodes.each do |id, node|
      next if id == script.start_id

      assert_predicate node.title, :present?, "Expected node #{id} to have a title"
    end
  end

  test "the real script covers all rule topics and every cryptic type" do
    script = ChatbotScript.default

    %w[ what_is_cryptic statement_parts cryptic_types scoring hints streaks ].each do |topic_id|
      assert script.node(topic_id), "Expected topic node #{topic_id} to exist"
    end

    Cryptic::CRYPTIC_TYPES.each do |cryptic_type|
      node = script.node("type_#{cryptic_type}")
      assert node, "Expected node type_#{cryptic_type} to exist"
      assert_includes node.message, "Ejemplo:"
    end
  end

  test "no node of the real script repeats its title at the start of the message" do
    script = ChatbotScript.default

    script.nodes.each_value do |node|
      next if node.title.blank?

      assert_not node.message.start_with?(node.title), "Expected node #{node.id} not to repeat its title in the message"
    end
  end
end
