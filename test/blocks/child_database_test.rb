require "test_helper"

class BlocksChildDatabaseTest < Minitest::Test
  def test_to_markdown_falls_back_to_block_title_when_path_map_misses
    block = { "id" => "db1", "type" => "child_database", "child_database" => { "title" => "Things" } }
    assert_equal "Things", NotionToObsidian::Blocks::ChildDatabase.new(block).to_markdown
  end

  def test_to_markdown_returns_empty_string_for_unnamed_linked_database
    block = { "id" => "db1", "type" => "child_database", "child_database" => { "title" => "Untitled" } }
    assert_equal "", NotionToObsidian::Blocks::ChildDatabase.new(block).to_markdown
  end

  def test_to_markdown_returns_empty_string_for_missing_title
    block = { "id" => "db1", "type" => "child_database", "child_database" => { "title" => "" } }
    assert_equal "", NotionToObsidian::Blocks::ChildDatabase.new(block).to_markdown
  end

  def test_to_markdown_returns_wikilink_when_path_map_resolves
    block = { "id" => "db1", "type" => "child_database", "child_database" => { "title" => "Things" } }
    map = stub_path_map("db1" => "Resources/Things")
    assert_equal "[[Resources/Things]]", NotionToObsidian::Blocks::ChildDatabase.new(block, path_map: map).to_markdown
  end

  private

  def stub_path_map(map)
    path_map = Object.new
    path_map.define_singleton_method(:lookup) { |id| map[id] }
    path_map
  end
end
