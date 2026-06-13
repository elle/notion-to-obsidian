require "yaml"

module NotionToObsidian
  class Vault
    def initialize(root:, client:, path_map:, renderer:)
      @root = root
      @client = client
      @path_map = path_map
      @renderer = renderer
    end

    def export_all(pages:, databases: [])
      errors = []
      databases.each do |db|
        begin
          export_database(db)
        rescue => e
          errors << { id: db.id, error: e.message }
        end
      end
      pages.each_with_index do |page, index|
        begin
          export_page(page)
        rescue => e
          errors << { id: page.id, error: e.message }
        end
        yield(index + 1, pages.size, errors.size) if block_given?
      end
      errors
    end

    def export_database(database)
      relative = @path_map.lookup(database.id)
      raise "no path resolved for #{database.id}" if relative.nil? || relative.empty?

      full_path = File.join(@root, "#{relative}.md")
      FileUtils.mkdir_p(File.dirname(full_path))

      body = "# #{database.title}".strip
      File.write(full_path, "#{frontmatter(database)}\n#{body}\n")
      full_path
    end

    def export_page(page)
      relative = @path_map.lookup(page.id)
      raise "no path resolved for #{page.id}" if relative.nil? || relative.empty?

      full_path = File.join(@root, "#{relative}.md")
      FileUtils.mkdir_p(File.dirname(full_path))

      blocks = @client.page_blocks(page.id)
      body = @renderer.render(blocks)
      File.write(full_path, "#{frontmatter(page)}\n#{body}\n")
      full_path
    end

    private

    def frontmatter(object)
      data = {
        "notion_id" => object.id,
        "notion_url" => "https://www.notion.so/#{object.id.delete("-")}"
      }
      if object.is_a?(NotionToObsidian::DatabaseRow)
        data.merge!(PropertyExtractor.new(object.properties, path_map: @path_map).to_frontmatter_hash)
      end
      "#{YAML.dump(data, line_width: -1).rstrip}\n---"
    end
  end
end
