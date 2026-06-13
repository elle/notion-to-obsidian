require "test_helper"
require "tmpdir"

class VaultTest < Minitest::Test
  def test_export_all_collects_errors_for_failing_pages
    Dir.mktmpdir do |root|
      pages = [stub_page("ok", title: "OK"), stub_page("bad", title: "Bad")]
      client = stub_client("ok" => [paragraph("hi")], "bad" => :raise)
      path_map = stub_path_map("ok" => "OK", "bad" => "Bad")
      vault = build_vault(root: root, client: client, path_map: path_map)
      errors = vault.export_all(pages: pages)
      assert_equal 1, errors.size
      assert_equal "bad", errors.first[:id]
    end
  end

  def test_export_all_exports_databases_before_pages
    Dir.mktmpdir do |root|
      db = stub_database("db", title: "Recipes")
      page = stub_page("p", title: "P")
      client = stub_client("p" => [paragraph("hi")])
      path_map = stub_path_map("db" => "Recipes", "p" => "P")
      build_vault(root: root, client: client, path_map: path_map).export_all(pages: [page], databases: [db])
      assert File.exist?(File.join(root, "Recipes.md"))
      assert File.exist?(File.join(root, "P.md"))
    end
  end

  def test_export_all_writes_frontmatter_with_notion_id_and_url
    Dir.mktmpdir do |root|
      pages = [stub_page("abcdef", title: "P")]
      client = stub_client("abcdef" => [paragraph("hi")])
      path_map = stub_path_map("abcdef" => "P")
      build_vault(root: root, client: client, path_map: path_map).export_all(pages: pages)
      content = File.read(File.join(root, "P.md"))
      assert_includes content, "notion_id: abcdef"
      assert_includes content, "notion_url: https://www.notion.so/abcdef"
    end
  end

  def test_export_page_writes_database_row_properties_as_frontmatter
    Dir.mktmpdir do |root|
      row = NotionToObsidian::DatabaseRow.new(
        "id" => "row1",
        "parent" => { "type" => "database_id", "database_id" => "db1" },
        "properties" => {
          "Name" => { "type" => "title", "title" => [{ "plain_text" => "Risotto" }] },
          "Tags" => { "type" => "multi_select", "multi_select" => [{ "name" => "Dinner" }, { "name" => "Easy" }] },
          "Time (hours)" => { "type" => "number", "number" => 0.5 }
        }
      )
      client = stub_client("row1" => [])
      path_map = stub_path_map("row1" => "Recipes/Risotto")
      build_vault(root: root, client: client, path_map: path_map).export_page(row)
      content = File.read(File.join(root, "Recipes/Risotto.md"))
      assert_includes content, "Tags:\n- Dinner\n- Easy"
      assert_includes content, "Time (hours): 0.5"
    end
  end

  def test_export_page_omits_property_frontmatter_for_non_row_pages
    Dir.mktmpdir do |root|
      page = stub_page("page1", title: "P")
      client = stub_client("page1" => [])
      path_map = stub_path_map("page1" => "P")
      build_vault(root: root, client: client, path_map: path_map).export_page(page)
      content = File.read(File.join(root, "P.md"))
      frontmatter = content.split(/^---$/)[1]
      keys = frontmatter.lines.map { |l| l.split(":", 2).first&.strip }.compact.reject(&:empty?)
      assert_equal %w[notion_id notion_url].sort, keys.sort
    end
  end

  def test_export_all_yields_progress
    Dir.mktmpdir do |root|
      pages = (1..3).map { |i| stub_page("p#{i}", title: "P#{i}") }
      client = stub_client(Hash[pages.map { |p| [p.id, [paragraph("hi")]] }])
      path_map = stub_path_map(Hash[pages.map { |p| [p.id, p.title] }])
      progress = []
      build_vault(root: root, client: client, path_map: path_map).export_all(pages: pages) do |done, total, errors|
        progress << [done, total, errors]
      end
      assert_equal [[1, 3, 0], [2, 3, 0], [3, 3, 0]], progress
    end
  end

  def test_export_database_writes_index_with_title_heading
    Dir.mktmpdir do |root|
      db = stub_database("db1", title: "Recipes")
      path_map = stub_path_map("db1" => "Recipes")
      path = build_vault(root: root, client: nil, path_map: path_map).export_database(db)
      content = File.read(path)
      assert_includes content, "notion_id: db1"
      assert_includes content, "# Recipes"
    end
  end

  def test_export_page_creates_intermediate_directories
    Dir.mktmpdir do |root|
      page = stub_page("a", title: "Sub")
      client = stub_client("a" => [paragraph("hi")])
      path_map = stub_path_map("a" => "Notes/Section/Sub")
      build_vault(root: root, client: client, path_map: path_map).export_page(page)
      assert File.exist?(File.join(root, "Notes/Section/Sub.md"))
    end
  end

  def test_export_page_writes_rendered_body
    Dir.mktmpdir do |root|
      page = stub_page("a", title: "Hello")
      client = stub_client("a" => [paragraph("Hello world")])
      path_map = stub_path_map("a" => "Hello")
      build_vault(root: root, client: client, path_map: path_map).export_page(page)
      content = File.read(File.join(root, "Hello.md"))
      assert_includes content, "Hello world"
    end
  end

  def test_export_page_raises_when_path_map_misses
    Dir.mktmpdir do |root|
      page = stub_page("a", title: "X")
      client = stub_client("a" => [])
      path_map = stub_path_map({})
      assert_raises(RuntimeError) do
        build_vault(root: root, client: client, path_map: path_map).export_page(page)
      end
    end
  end

  private

  def build_vault(root:, client:, path_map:)
    NotionToObsidian::Vault.new(
      root: root,
      client: client,
      path_map: path_map,
      renderer: NotionToObsidian::PageRenderer.new(path_map: path_map)
    )
  end

  def paragraph(text)
    {
      "type" => "paragraph",
      "paragraph" => {
        "rich_text" => [{
          "type" => "text",
          "text" => { "content" => text, "link" => nil },
          "annotations" => {
            "bold" => false, "italic" => false, "strikethrough" => false,
            "underline" => false, "code" => false, "color" => "default"
          },
          "plain_text" => text,
          "href" => nil
        }]
      }
    }
  end

  def stub_client(blocks_by_id)
    client = Object.new
    client.define_singleton_method(:page_blocks) do |id|
      result = blocks_by_id[id]
      raise "fetch failed" if result == :raise
      result || []
    end
    client
  end

  def stub_database(id, title:)
    db = Object.new
    db.define_singleton_method(:id) { id }
    db.define_singleton_method(:title) { title }
    db
  end

  def stub_page(id, title:)
    page = Object.new
    page.define_singleton_method(:id) { id }
    page.define_singleton_method(:title) { title }
    page
  end

  def stub_path_map(paths)
    path_map = Object.new
    path_map.define_singleton_method(:lookup) { |id| paths[id] }
    path_map
  end
end
