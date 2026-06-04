require "test_helper"

class CalloutTest < Minitest::Test
  def test_to_markdown_includes_children_via_renderer
    block = callout_block("Heads up", children: [{ "type" => "paragraph" }])
    renderer = ->(_blocks, depth:) { "More context" }
    callout = NotionToObsidian::Blocks::Callout.new(block, child_renderer: renderer)
    expected = "> [!note]\n> Heads up\n> More context"
    assert_equal expected, callout.to_markdown
  end

  def test_to_markdown_includes_emoji_icon_when_present
    block = callout_block("Tip", emoji: "💡")
    callout = NotionToObsidian::Blocks::Callout.new(block)
    expected = "> [!note] 💡\n> Tip"
    assert_equal expected, callout.to_markdown
  end

  def test_to_markdown_renders_callout_without_icon
    block = callout_block("Important note")
    callout = NotionToObsidian::Blocks::Callout.new(block)
    expected = "> [!note]\n> Important note"
    assert_equal expected, callout.to_markdown
  end

  def test_to_markdown_renders_just_the_type_line_when_empty
    block = callout_block("")
    callout = NotionToObsidian::Blocks::Callout.new(block)
    assert_equal "> [!note]", callout.to_markdown
  end

  private

  def callout_block(text, emoji: nil, children: [])
    icon =
      if emoji.nil?
        nil
      else
        { "type" => "emoji", "emoji" => emoji }
      end
    rich_text =
      if text.empty?
        []
      else
        [segment(text)]
      end
    {
      "type" => "callout",
      "callout" => { "rich_text" => rich_text, "icon" => icon },
      "children" => children
    }
  end

  def segment(text)
    {
      "type" => "text",
      "text" => { "content" => text, "link" => nil },
      "annotations" => {
        "bold" => false, "italic" => false, "strikethrough" => false,
        "underline" => false, "code" => false, "color" => "default"
      },
      "plain_text" => text,
      "href" => nil
    }
  end
end
