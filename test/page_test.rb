require "test_helper"

class PageTest < Minitest::Test
  def test_from_api_returns_child_page_for_page_id_parent
    page = NotionToObsidian::Page.from_api(child_page_data("Sub", parent_page_id: "parent-id"))
    assert_kind_of NotionToObsidian::ChildPage, page
    assert_equal "parent-id", page.parent_id
  end

  def test_from_api_returns_database_row_for_database_id_parent
    page = NotionToObsidian::Page.from_api(database_row_data("Row", parent_database_id: "db-id"))
    assert_kind_of NotionToObsidian::DatabaseRow, page
    assert_equal "db-id", page.database_id
  end

  def test_from_api_returns_top_level_page_for_workspace_parent
    page = NotionToObsidian::Page.from_api(top_level_data("Roots"))
    assert_kind_of NotionToObsidian::TopLevelPage, page
  end

  def test_id_reads_from_data
    page = NotionToObsidian::Page.new("id" => "the-id")
    assert_equal "the-id", page.id
  end

  def test_title_falls_back_to_any_title_property
    page = NotionToObsidian::Page.new(
      "properties" => {
        "Recipe name" => {
          "type" => "title",
          "title" => [{ "plain_text" => "Sourdough" }]
        }
      }
    )
    assert_equal "Sourdough", page.title
  end

  def test_title_returns_empty_string_when_no_title_property_exists
    page = NotionToObsidian::Page.new("properties" => {})
    assert_equal "", page.title
  end

  def test_title_uses_name_property_when_title_missing
    page = NotionToObsidian::Page.new(
      "properties" => {
        "Name" => { "type" => "title", "title" => [{ "plain_text" => "Named" }] }
      }
    )
    assert_equal "Named", page.title
  end

  def test_title_uses_standard_title_property
    page = NotionToObsidian::Page.new(
      "properties" => {
        "title" => { "type" => "title", "title" => [{ "plain_text" => "Hello" }] }
      }
    )
    assert_equal "Hello", page.title
  end

  private

  def child_page_data(name, parent_page_id:)
    {
      "id" => "child-#{name}",
      "object" => "page",
      "parent" => { "type" => "page_id", "page_id" => parent_page_id },
      "properties" => {
        "title" => { "type" => "title", "title" => [{ "plain_text" => name }] }
      }
    }
  end

  def database_row_data(name, parent_database_id:)
    {
      "id" => "row-#{name}",
      "object" => "page",
      "parent" => { "type" => "database_id", "database_id" => parent_database_id },
      "properties" => {
        "Name" => { "type" => "title", "title" => [{ "plain_text" => name }] }
      }
    }
  end

  def top_level_data(name)
    {
      "id" => "top-#{name}",
      "object" => "page",
      "parent" => { "type" => "workspace", "workspace" => true },
      "properties" => {
        "title" => { "type" => "title", "title" => [{ "plain_text" => name }] }
      }
    }
  end
end
