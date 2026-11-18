require "test_helper"

class ChatbotScriptTest < ActiveSupport::TestCase
  teardown do
    ChatbotScript.reset_default!
  end

  test "memoizes the default script while the YAML file's mtime does not change" do
    first = ChatbotScript.default
    second = ChatbotScript.default

    assert_same first, second
  end

  test "reloads the default script when the YAML file's mtime changes" do
    first = ChatbotScript.default
    original_mtime = File.mtime(ChatbotScript::PATH)
    touched_mtime = original_mtime + 1

    File.utime(touched_mtime, touched_mtime, ChatbotScript::PATH)
    second = ChatbotScript.default

    assert_not_same first, second
  ensure
    File.utime(original_mtime, original_mtime, ChatbotScript::PATH)
  end

  test "reset_default! clears the memoized script" do
    first = ChatbotScript.default

    ChatbotScript.reset_default!

    assert_not_same first, ChatbotScript.default
  end

  test "builds nodes and options from a hash" do
    script = ChatbotScript.new(
      "start" => "welcome",
      "nodes" => {
        "welcome" => {
          "message" => "Hola",
          "options" => [ { "label" => "Más info", "next" => "info" } ]
        },
        "info" => { "message" => "Info" }
      }
    )

    assert_equal "welcome", script.start_id

    welcome = script.node("welcome")
    assert_equal "Hola", welcome.message
    assert_equal 1, welcome.options.size
    assert_equal "Más info", welcome.options.first.label
    assert_equal "info", welcome.options.first.target

    info = script.node("info")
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
end
