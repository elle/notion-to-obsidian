require "test_helper"

class SyncedBlockTest < Minitest::Test
  def test_to_markdown_passes_children_through_to_renderer
    block = synced("a" => "b", "children" => [{ "type" => "paragraph" }])
    captured = nil
    renderer = ->(children, depth:) {
      captured = { children: children, depth: depth }
      "inner"
    }
    result = NotionToObsidian::Blocks::SyncedBlock.new(block, child_renderer: renderer).to_markdown
    assert_equal "inner", result
    assert_equal [{ "type" => "paragraph" }], captured[:children]
    assert_equal 0, captured[:depth]
  end

  def test_to_markdown_returns_empty_when_no_children
    block = synced("children" => [])
    assert_equal "", NotionToObsidian::Blocks::SyncedBlock.new(block, child_renderer: ->(_, depth:) { "X" }).to_markdown
  end

  def test_to_markdown_returns_empty_without_child_renderer
    block = synced("children" => [{ "type" => "paragraph" }])
    assert_equal "", NotionToObsidian::Blocks::SyncedBlock.new(block).to_markdown
  end

  private

  def synced(extra = {})
    { "type" => "synced_block", "synced_block" => { "synced_from" => nil } }.merge(extra)
  end
end
