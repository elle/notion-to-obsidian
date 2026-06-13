require "test_helper"

class PropertyExtractorTest < Minitest::Test
  def test_blank_arrays_and_strings_are_omitted
    props = {
      "Notes" => { "type" => "rich_text", "rich_text" => [] },
      "Tags" => { "type" => "multi_select", "multi_select" => [] }
    }
    assert_empty NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
  end

  def test_date_range_uses_iso_interval_format
    props = {
      "Range" => { "type" => "date", "date" => { "start" => "2026-05-01", "end" => "2026-05-05" } }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal "2026-05-01/2026-05-05", result["Range"]
  end

  def test_date_single_value_uses_iso_string
    props = {
      "Created" => { "type" => "date", "date" => { "start" => "2026-05-01", "end" => nil } }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal "2026-05-01", result["Created"]
  end

  def test_files_property_extracts_name_or_url
    props = {
      "Attachments" => {
        "type" => "files",
        "files" => [
          { "name" => "report.pdf" },
          { "external" => { "url" => "https://example.com/x.png" } }
        ]
      }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal ["report.pdf", "https://example.com/x.png"], result["Attachments"]
  end

  def test_formula_extracts_underlying_typed_value
    props = {
      "Result" => { "type" => "formula", "formula" => { "type" => "number", "number" => 42 } }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal 42, result["Result"]
  end

  def test_multi_select_returns_list_of_names
    props = {
      "Tags" => { "type" => "multi_select", "multi_select" => [{ "name" => "Notes" }, { "name" => "Important" }] }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal ["Notes", "Important"], result["Tags"]
  end

  def test_nil_values_are_omitted
    props = {
      "URL" => { "type" => "url", "url" => nil },
      "Number" => { "type" => "number", "number" => nil }
    }
    assert_empty NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
  end

  def test_people_returns_list_of_names
    props = {
      "Owner" => { "type" => "people", "people" => [{ "name" => "Alice" }, { "name" => "Bob" }] }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal ["Alice", "Bob"], result["Owner"]
  end

  def test_relation_renders_as_wikilink_when_path_map_resolves
    props = {
      "Related" => { "type" => "relation", "relation" => [{ "id" => "row-1" }, { "id" => "row-2" }] }
    }
    path_map = stub_path_map("row-1" => "Db/A", "row-2" => "Db/B")
    result = NotionToObsidian::PropertyExtractor.new(props, path_map: path_map).to_frontmatter_hash
    assert_equal ["[[Db/A]]", "[[Db/B]]"], result["Related"]
  end

  def test_relation_falls_back_to_id_when_path_map_misses
    props = {
      "Related" => { "type" => "relation", "relation" => [{ "id" => "missing-row" }] }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal ["missing-row"], result["Related"]
  end

  def test_select_returns_string_name
    props = { "Status" => { "type" => "select", "select" => { "name" => "Active" } } }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal "Active", result["Status"]
  end

  def test_simple_types_pass_through
    props = {
      "Number" => { "type" => "number", "number" => 5 },
      "Done" => { "type" => "checkbox", "checkbox" => true },
      "Site" => { "type" => "url", "url" => "https://example.com" },
      "Email" => { "type" => "email", "email" => "a@b.com" },
      "Phone" => { "type" => "phone_number", "phone_number" => "+1234" }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal 5, result["Number"]
    assert_equal true, result["Done"]
    assert_equal "https://example.com", result["Site"]
    assert_equal "a@b.com", result["Email"]
    assert_equal "+1234", result["Phone"]
  end

  def test_title_property_is_skipped_to_avoid_duplicating_filename
    props = { "Name" => { "type" => "title", "title" => [{ "plain_text" => "Hello" }] } }
    assert_empty NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
  end

  def test_unique_id_includes_prefix_when_present
    props = {
      "ID" => { "type" => "unique_id", "unique_id" => { "prefix" => "REC", "number" => 42 } }
    }
    result = NotionToObsidian::PropertyExtractor.new(props).to_frontmatter_hash
    assert_equal "REC-42", result["ID"]
  end

  private

  def stub_path_map(map)
    path_map = Object.new
    path_map.define_singleton_method(:lookup) { |id| map[id] }
    path_map
  end
end
