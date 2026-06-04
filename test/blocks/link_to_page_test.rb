require "test_helper"

class LinkToPageTest < Minitest::Test
  def test_to_markdown_renders_database_target_as_wikilink
    block = link_block(database_id: "db-9")
    map = stub_path_map("db-9" => "Recipes")
    assert_equal "[[Recipes]]", NotionToObsidian::Blocks::LinkToPage.new(block, path_map: map).to_markdown
  end

  def test_to_markdown_renders_page_target_as_wikilink
    block = link_block(page_id: "page-42")
    map = stub_path_map("page-42" => "Notes/Sub")
    assert_equal "[[Notes/Sub]]", NotionToObsidian::Blocks::LinkToPage.new(block, path_map: map).to_markdown
  end

  def test_to_markdown_returns_empty_string_when_path_map_misses
    block = link_block(page_id: "missing")
    map = stub_path_map({})
    assert_equal "", NotionToObsidian::Blocks::LinkToPage.new(block, path_map: map).to_markdown
  end

  private

  def link_block(page_id: nil, database_id: nil)
    payload = { "type" => page_id ? "page_id" : "database_id" }
    payload["page_id"] = page_id if page_id
    payload["database_id"] = database_id if database_id
    { "type" => "link_to_page", "link_to_page" => payload }
  end

  def stub_path_map(map)
    path_map = Object.new
    path_map.define_singleton_method(:lookup) { |id| map[id] }
    path_map
  end
end
