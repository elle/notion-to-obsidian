require "test_helper"

class DatabaseRowTest < Minitest::Test
  def test_database_id_reads_from_parent
    row = NotionToObsidian::DatabaseRow.new(row_data("R", parent_database_id: "db-42"))
    assert_equal "db-42", row.database_id
  end

  def test_file_name_returns_sanitized_title
    row = NotionToObsidian::DatabaseRow.new(row_data("Risotto/Mushroom"))
    assert_equal "Risotto_Mushroom", row.file_name
  end

  def test_properties_returns_all_property_keys
    row = NotionToObsidian::DatabaseRow.new(row_data("R", extra_props: { "Tags" => { "type" => "multi_select" } }))
    assert_equal %w[Name Tags], row.properties.keys
  end

  private

  def row_data(title, parent_database_id: "db-id", extra_props: {})
    {
      "id" => "row-id",
      "object" => "page",
      "parent" => { "type" => "database_id", "database_id" => parent_database_id },
      "properties" => {
        "Name" => { "type" => "title", "title" => [{ "plain_text" => title }] }
      }.merge(extra_props)
    }
  end
end
