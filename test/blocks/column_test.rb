require "test_helper"

class ColumnTest < Minitest::Test
  def test_to_markdown_flattens_children_via_renderer
    block = { "type" => "column", "children" => [{ "type" => "paragraph" }] }
    renderer = ->(_children, depth:) { "the column content" }
    assert_equal "the column content", NotionToObsidian::Blocks::Column.new(block, child_renderer: renderer).to_markdown
  end

  def test_to_markdown_returns_empty_when_no_children
    block = { "type" => "column", "children" => [] }
    assert_equal "", NotionToObsidian::Blocks::Column.new(block, child_renderer: ->(_, depth:) { "X" }).to_markdown
  end
end
