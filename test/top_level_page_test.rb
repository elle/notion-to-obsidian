require "test_helper"

class TopLevelPageTest < Minitest::Test
  def test_folder_name_prefixes_personal_pages_with_elle
    page = NotionToObsidian::TopLevelPage.new(page_data("Adventures", id: "personal-id"), config: stub_config(["personal-id"]))
    assert_equal "personal-Adventures", page.folder_name
  end

  def test_folder_name_returns_unprefixed_title_for_non_personal_page
    page = NotionToObsidian::TopLevelPage.new(page_data("Team", id: "team-id"), config: stub_config([]))
    assert_equal "Team", page.folder_name
  end

  def test_folder_name_sanitizes_path_separators
    page = NotionToObsidian::TopLevelPage.new(page_data("a/b:c"), config: stub_config([]))
    assert_equal "a_b_c", page.folder_name
  end

  def test_folder_name_strips_wikilink_breaking_brackets
    page = NotionToObsidian::TopLevelPage.new(page_data("Coaching with [name]"), config: stub_config([]))
    assert_equal "Coaching with _name_", page.folder_name
  end

  def test_folder_name_strips_trailing_whitespace
    page = NotionToObsidian::TopLevelPage.new(page_data("Recipes "), config: stub_config([]))
    assert_equal "Recipes", page.folder_name
  end

  def test_folder_name_defaults_to_Untitled_for_blank_title
    page = NotionToObsidian::TopLevelPage.new(page_data(""), config: stub_config([]))
    assert_equal "Untitled", page.folder_name
  end

  def test_personal_returns_false_when_config_is_missing
    page = NotionToObsidian::TopLevelPage.new(page_data("Solo"))
    refute page.personal?
  end

  def test_personal_returns_true_when_id_is_in_personal_set
    page = NotionToObsidian::TopLevelPage.new(page_data("Mine", id: "my-id"), config: stub_config(["my-id"]))
    assert page.personal?
  end

  private

  def page_data(title, id: "page-id")
    {
      "id" => id,
      "object" => "page",
      "parent" => { "type" => "workspace", "workspace" => true },
      "properties" => {
        "title" => { "type" => "title", "title" => [{ "plain_text" => title }] }
      }
    }
  end

  def stub_config(personal_ids)
    config = Object.new
    config.define_singleton_method(:personal_root?) { |id| personal_ids.include?(id) }
    config
  end
end
