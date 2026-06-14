require "test_helper"

class PathMapTest < Minitest::Test
  def test_lookup_applies_personal_prefix_at_workspace_root
    top = NotionToObsidian::TopLevelPage.new(page_data("Adventures", id: "top"), config: personal_config(["top"]))
    map = NotionToObsidian::PathMap.new([top])
    assert_equal "personal-Adventures", map.lookup("top")
  end

  def test_lookup_chains_child_pages_through_top_level_path
    top = NotionToObsidian::TopLevelPage.new(page_data("Notes", id: "top"))
    middle = NotionToObsidian::ChildPage.new(child_page_data("Section", id: "mid", parent: "top"))
    leaf = NotionToObsidian::ChildPage.new(child_page_data("Detail", id: "leaf", parent: "mid"))
    map = NotionToObsidian::PathMap.new([top, middle, leaf])
    assert_equal "Notes/Section/Detail", map.lookup("leaf")
  end

  def test_lookup_chains_database_row_through_database
    db = NotionToObsidian::Database.new(database_data("Recipes", id: "db"))
    row = NotionToObsidian::DatabaseRow.new(row_data("Risotto", id: "row", parent: "db"))
    map = NotionToObsidian::PathMap.new([db, row])
    assert_equal "Recipes/Risotto", map.lookup("row")
  end

  def test_lookup_returns_nil_for_unknown_id
    map = NotionToObsidian::PathMap.new([])
    assert_nil map.lookup("missing")
  end

  def test_lookup_returns_path_segment_for_top_level_page
    top = NotionToObsidian::TopLevelPage.new(page_data("Notes", id: "top"))
    map = NotionToObsidian::PathMap.new([top])
    assert_equal "Notes", map.lookup("top")
  end

  def test_lookup_terminates_on_cyclic_parent_chain
    a = stub_object("a", "A", parent_id: "b")
    b = stub_object("b", "B", parent_id: "a")
    map = NotionToObsidian::PathMap.new([a, b])
    refute_nil map.lookup("a")
  end

  def test_lookup_disambiguates_colliding_siblings_with_id_suffix
    first = NotionToObsidian::TopLevelPage.new(page_data("Chats", id: "aaaaaaaaaaaaaaaaaaaaaaaa11111111"))
    second = NotionToObsidian::TopLevelPage.new(page_data("Chats", id: "bbbbbbbbbbbbbbbbbbbbbbbb22222222"))
    map = NotionToObsidian::PathMap.new([first, second])
    assert_equal "Chats", map.lookup(first.id)
    assert_equal "Chats-22222222", map.lookup(second.id)
  end

  def test_lookup_propagates_disambiguation_to_children
    first = NotionToObsidian::TopLevelPage.new(page_data("Chats", id: "aaaaaaaaaaaaaaaaaaaaaaaa11111111"))
    second = NotionToObsidian::TopLevelPage.new(page_data("Chats", id: "bbbbbbbbbbbbbbbbbbbbbbbb22222222"))
    child_of_second = NotionToObsidian::ChildPage.new(child_page_data("Note", id: "child-id", parent: second.id))
    map = NotionToObsidian::PathMap.new([first, second, child_of_second])
    assert_equal "Chats-22222222/Note", map.lookup("child-id")
  end

  def test_lookup_disambiguates_using_random_tail_not_shared_workspace_prefix
    # Notion ids share a workspace prefix; first-8-chars would collide where these
    # last-8-chars do not.
    first = NotionToObsidian::TopLevelPage.new(page_data("Form", id: "1c12b691-602d-81da-a723-ccfef21f8d9d"))
    second = NotionToObsidian::TopLevelPage.new(page_data("Form", id: "1c12b691-602d-81bb-9e80-c44111d19dca"))
    map = NotionToObsidian::PathMap.new([first, second])
    refute_equal map.lookup(first.id), map.lookup(second.id)
  end

  private

  def child_page_data(title, id:, parent:)
    {
      "id" => id,
      "object" => "page",
      "parent" => { "type" => "page_id", "page_id" => parent },
      "properties" => { "title" => { "type" => "title", "title" => [{ "plain_text" => title }] } }
    }
  end

  def database_data(title, id:)
    {
      "id" => id,
      "object" => "database",
      "parent" => { "type" => "workspace", "workspace" => true },
      "title" => [{ "plain_text" => title }]
    }
  end

  def page_data(title, id:)
    {
      "id" => id,
      "object" => "page",
      "parent" => { "type" => "workspace", "workspace" => true },
      "properties" => { "title" => { "type" => "title", "title" => [{ "plain_text" => title }] } }
    }
  end

  def personal_config(personal_ids)
    config = Object.new
    config.define_singleton_method(:personal_root?) { |id| personal_ids.include?(id) }
    config
  end

  def row_data(title, id:, parent:)
    {
      "id" => id,
      "object" => "page",
      "parent" => { "type" => "database_id", "database_id" => parent },
      "properties" => { "Name" => { "type" => "title", "title" => [{ "plain_text" => title }] } }
    }
  end

  def stub_object(id, segment, parent_id: nil)
    obj = Object.new
    obj.define_singleton_method(:id) { id }
    obj.define_singleton_method(:path_segment) { segment }
    obj.define_singleton_method(:parent_id) { parent_id }
    obj
  end
end
