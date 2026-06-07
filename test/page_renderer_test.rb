require "test_helper"

class PageRendererTest < Minitest::Test
  def test_render_emits_unsupported_placeholder_for_unknown_block_type
    blocks = [{ "type" => "totally_made_up_type" }]
    assert_equal "<!-- unsupported block: totally_made_up_type -->", NotionToObsidian::PageRenderer.new.render(blocks)
  end

  def test_render_groups_consecutive_list_items_into_one_list
    blocks = [
      paragraph("intro"),
      bulleted("first"),
      bulleted("second"),
      paragraph("outro")
    ]
    expected = "intro\n\n- first\n- second\n\noutro"
    assert_equal expected, NotionToObsidian::PageRenderer.new.render(blocks)
  end

  def test_render_handles_nested_lists_under_a_callout
    blocks = [callout("Heading", children: [bulleted("a"), bulleted("b")])]
    expected = "> [!note]\n> Heading\n> - a\n> - b"
    assert_equal expected, NotionToObsidian::PageRenderer.new.render(blocks)
  end

  def test_render_renders_single_paragraph
    blocks = [paragraph("hello")]
    assert_equal "hello", NotionToObsidian::PageRenderer.new.render(blocks)
  end

  def test_render_renders_synced_block_content_inline
    synced = { "type" => "synced_block", "synced_block" => { "synced_from" => nil }, "children" => [paragraph("shared")] }
    blocks = [paragraph("before"), synced, paragraph("after")]
    expected = "before\n\nshared\n\nafter"
    assert_equal expected, NotionToObsidian::PageRenderer.new.render(blocks)
  end

  def test_render_separates_distinct_blocks_with_blank_line
    blocks = [paragraph("first"), paragraph("second")]
    assert_equal "first\n\nsecond", NotionToObsidian::PageRenderer.new.render(blocks)
  end

  def test_render_treats_mixed_list_types_as_one_run
    blocks = [bulleted("a"), numbered("b"), todo("c", checked: true)]
    expected = "- a\n1. b\n- [x] c"
    assert_equal expected, NotionToObsidian::PageRenderer.new.render(blocks)
  end

  private

  def bulleted(text)
    list_block("bulleted_list_item", text)
  end

  def callout(text, children: [])
    {
      "type" => "callout",
      "callout" => { "rich_text" => [segment(text)], "icon" => nil },
      "children" => children
    }
  end

  def list_block(type, text, extra: {})
    {
      "type" => type,
      type => { "rich_text" => [segment(text)] }.merge(extra)
    }
  end

  def numbered(text)
    list_block("numbered_list_item", text)
  end

  def paragraph(text)
    { "type" => "paragraph", "paragraph" => { "rich_text" => [segment(text)] } }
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

  def todo(text, checked: false)
    list_block("to_do", text, extra: { "checked" => checked })
  end
end
