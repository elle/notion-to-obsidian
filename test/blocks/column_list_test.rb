require "test_helper"

class ColumnListTest < Minitest::Test
  def test_to_markdown_flattens_children_via_renderer
    block = { "type" => "column_list", "children" => [{ "type" => "column" }] }
    captured = nil
    renderer = ->(children, depth:) {
      captured = { children: children, depth: depth }
      "left col content\n\nright col content"
    }
    result = NotionToObsidian::Blocks::ColumnList.new(block, child_renderer: renderer).to_markdown
    assert_equal "left col content\n\nright col content", result
    assert_equal 0, captured[:depth]
  end

  def test_to_markdown_returns_empty_when_no_children
    block = { "type" => "column_list", "children" => [] }
    assert_equal "", NotionToObsidian::Blocks::ColumnList.new(block, child_renderer: ->(_, depth:) { "X" }).to_markdown
  end
end
