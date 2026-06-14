require "test_helper"

class DatabaseTest < Minitest::Test
  def test_folder_name_prefixes_personal_databases
    db = NotionToObsidian::Database.new(database_data("Recipes", id: "my-db"), config: stub_config(["my-db"]))
    assert_equal "personal-Recipes", db.folder_name
  end

  def test_folder_name_returns_unprefixed_title_for_non_personal_database
    db = NotionToObsidian::Database.new(database_data("Clients"), config: stub_config([]))
    assert_equal "Clients", db.folder_name
  end

  def test_folder_name_strips_trailing_whitespace_from_title
    db = NotionToObsidian::Database.new(database_data("Recipes "), config: stub_config([]))
    assert_equal "Recipes", db.folder_name
  end

  def test_title_concatenates_rich_text_segments
    data = database_data("")
    data["title"] = [
      { "plain_text" => "Foo " },
      { "plain_text" => "Bar" }
    ]
    db = NotionToObsidian::Database.new(data)
    assert_equal "Foo Bar", db.title
  end

  private

  def database_data(title, id: "db-id")
    {
      "id" => id,
      "object" => "database",
      "parent" => { "type" => "workspace", "workspace" => true },
      "title" => [{ "plain_text" => title }]
    }
  end

  def stub_config(personal_ids)
    config = Object.new
    config.define_singleton_method(:personal_root?) { |id| personal_ids.include?(id) }
    config
  end
end
