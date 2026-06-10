module NotionToObsidian
  class Page
    INVALID_FILENAME_CHARS = /[\/\\:*?"<>|\[\]]/.freeze

    def self.from_api(data, config: nil)
      case data.dig("parent", "type")
      when "workspace"
        TopLevelPage.new(data, config: config)
      when "page_id"
        ChildPage.new(data)
      when "database_id"
        DatabaseRow.new(data)
      else
        new(data)
      end
    end

    def initialize(data)
      @data = data
    end

    def id
      @data["id"]
    end

    def parent_id
      @data.dig("parent", "page_id") || @data.dig("parent", "database_id")
    end

    def parent_type
      @data.dig("parent", "type")
    end

    def path_segment
      sanitized_title
    end

    def title
      Array(title_segments).map { |t| t["plain_text"] }.join
    end

    private

    def sanitized_title
      cleaned = title.strip.gsub(INVALID_FILENAME_CHARS, "_")
      return "Untitled" if cleaned.empty?
      cleaned
    end

    def title_segments
      named_title = @data.dig("properties", "title", "title") ||
                    @data.dig("properties", "Name", "title")
      return named_title if named_title

      @data["properties"]&.each_value do |prop|
        return prop["title"] if prop["type"] == "title"
      end

      nil
    end
  end
end
