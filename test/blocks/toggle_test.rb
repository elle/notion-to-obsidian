require "test_helper"

class ToggleTest < Minitest::Test
  def test_to_markdown_renders_collapsed_callout_with_title
    block = toggle_block("Click to expand")
    toggle = NotionToObsidian::Blocks::Toggle.new(block)
    assert_equal "> [!note]- Click to expand", toggle.to_markdown
  end

  def test_to_markdown_renders_empty_title_when_rich_text_is_empty
    block = toggle_block("")
    toggle = NotionToObsidian::Blocks::Toggle.new(block)
    assert_equal "> [!note]-", toggle.to_markdown
  end

  def test_to_markdown_renders_title_with_children_via_renderer
    block = toggle_block("Secrets", children: [{ "type" => "paragraph" }])
    renderer = ->(_blocks, depth:) { "Hidden line\nAnother hidden line" }
    toggle = NotionToObsidian::Blocks::Toggle.new(block, child_renderer: renderer)
    expected = "> [!note]- Secrets\n> Hidden line\n> Another hidden line"
    assert_equal expected, toggle.to_markdown
  end

  private

  def toggle_block(text, children: [])
    rich_text =
      if text.empty?
        []
      else
        [segment(text)]
      end
    {
      "type" => "toggle",
      "toggle" => { "rich_text" => rich_text },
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
