module NotionToObsidian
  class Vault
    def initialize(root:, client:, path_map:, renderer:)
      @root = root
      @client = client
      @path_map = path_map
      @renderer = renderer
    end

    def export_all(pages:)
      errors = []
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

    def frontmatter(page)
      [
        "---",
        "notion_id: #{page.id}",
        "notion_url: https://www.notion.so/#{page.id.delete("-")}",
        "---"
      ].join("\n")
    end
  end
end
