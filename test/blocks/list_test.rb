require "test_helper"

class ListTest < Minitest::Test
  def test_item_predicate_returns_false_for_paragraph
    refute NotionToObsidian::Blocks::List.item?("type" => "paragraph")
  end

  def test_item_predicate_returns_true_for_each_list_type
    %w[bulleted_list_item numbered_list_item to_do].each do |type|
      assert NotionToObsidian::Blocks::List.item?("type" => type)
    end
  end

  def test_to_markdown_handles_mixed_types_in_one_block
    items = [
      bulleted("a"),
      numbered("b"),
      todo("c", checked: true)
    ]
    expected = <<~MD.chomp
      - a
      1. b
      - [x] c
    MD
    assert_equal expected, NotionToObsidian::Blocks::List.new(items).to_markdown
  end

  def test_to_markdown_invokes_child_renderer_for_non_list_descendants
    bullet = bulleted("top", children: [{ "type" => "paragraph" }])
    captured = nil
    renderer = ->(blocks, depth:) {
      captured = { blocks: blocks, depth: depth }
      "  para"
    }
    list = NotionToObsidian::Blocks::List.new([bullet], child_renderer: renderer)
    expected = "- top\n  para"
    assert_equal expected, list.to_markdown
    assert_equal [{ "type" => "paragraph" }], captured[:blocks]
    assert_equal 1, captured[:depth]
  end

  def test_to_markdown_renders_bulleted_items
    items = [bulleted("first"), bulleted("second")]
    expected = "- first\n- second"
    assert_equal expected, NotionToObsidian::Blocks::List.new(items).to_markdown
  end

  def test_to_markdown_renders_checked_todo
    items = [todo("done", checked: true)]
    assert_equal "- [x] done", NotionToObsidian::Blocks::List.new(items).to_markdown
  end

  def test_to_markdown_renders_nested_list_items
    items = [
      bulleted("top", children: [
        bulleted("nested", children: [
          bulleted("deeper")
        ])
      ])
    ]
    expected = <<~MD.chomp
      - top
        - nested
          - deeper
    MD
    assert_equal expected, NotionToObsidian::Blocks::List.new(items).to_markdown
  end

  def test_to_markdown_renders_numbered_items_using_repeated_1
    items = [numbered("first"), numbered("second"), numbered("third")]
    expected = "1. first\n1. second\n1. third"
    assert_equal expected, NotionToObsidian::Blocks::List.new(items).to_markdown
  end

  def test_to_markdown_renders_unchecked_todo
    items = [todo("pending")]
    assert_equal "- [ ] pending", NotionToObsidian::Blocks::List.new(items).to_markdown
  end

  def test_to_markdown_respects_starting_depth
    items = [bulleted("top")]
    assert_equal "    - top", NotionToObsidian::Blocks::List.new(items).to_markdown(depth: 2)
  end

  def test_to_markdown_skips_non_list_children_when_no_renderer_given
    bullet = bulleted("top", children: [{ "type" => "paragraph" }])
    assert_equal "- top", NotionToObsidian::Blocks::List.new([bullet]).to_markdown
  end

  private

  def bulleted(text, children: [])
    list_block("bulleted_list_item", text, children: children)
  end

  def list_block(type, text, children: [], extra: {})
    {
      "type" => type,
      type => { "rich_text" => [text_segment(text)] }.merge(extra),
      "children" => children
    }
  end

  def numbered(text, children: [])
    list_block("numbered_list_item", text, children: children)
  end

  def text_segment(text)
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

  def todo(text, children: [], checked: false)
    list_block("to_do", text, children: children, extra: { "checked" => checked })
  end
end
