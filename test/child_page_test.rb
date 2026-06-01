require "test_helper"

class ChildPageTest < Minitest::Test
  def test_folder_name_does_not_apply_personal_prefix
    page = NotionToObsidian::ChildPage.new(child_page_data("Nested"))
    assert_equal "Nested", page.folder_name
  end

  def test_folder_name_returns_sanitized_title
    page = NotionToObsidian::ChildPage.new(child_page_data("a/b"))
    assert_equal "a_b", page.folder_name
  end

  def test_parent_id_returns_parent_page_id
    page = NotionToObsidian::ChildPage.new(child_page_data("Nested", parent_page_id: "parent-123"))
    assert_equal "parent-123", page.parent_id
  end

  private

  def child_page_data(title, parent_page_id: "parent-id")
    {
      "id" => "child-id",
      "object" => "page",
      "parent" => { "type" => "page_id", "page_id" => parent_page_id },
      "properties" => {
        "title" => { "type" => "title", "title" => [{ "plain_text" => title }] }
      }
    }
  end
end
