require "test_helper"

class BlocksChildPageTest < Minitest::Test
  def test_to_markdown_falls_back_to_block_title_when_path_map_misses
    block = { "id" => "p1", "type" => "child_page", "child_page" => { "title" => "Sub note" } }
    assert_equal "Sub note", NotionToObsidian::Blocks::ChildPage.new(block).to_markdown
  end

  def test_to_markdown_returns_wikilink_when_path_map_resolves
    block = { "id" => "p1", "type" => "child_page", "child_page" => { "title" => "Sub" } }
    map = stub_path_map("p1" => "Notes/Sub")
    assert_equal "[[Notes/Sub]]", NotionToObsidian::Blocks::ChildPage.new(block, path_map: map).to_markdown
  end

  private

  def stub_path_map(map)
    path_map = Object.new
    path_map.define_singleton_method(:lookup) { |id| map[id] }
    path_map
  end
end
