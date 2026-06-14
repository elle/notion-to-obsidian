module NotionToObsidian
  class Database
    PERSONAL_PREFIX = "personal-".freeze

    def initialize(data, config: nil)
      @data = data
      @config = config
    end

    def folder_name
      path_segment
    end

    def id
      @data["id"]
    end

    def parent_id
      @data.dig("parent", "page_id")
    end

    def parent_type
      @data.dig("parent", "type")
    end

    def path_segment
      return sanitized_title unless personal?
      "#{PERSONAL_PREFIX}#{sanitized_title}"
    end

    def personal?
      return false if @config.nil?
      @config.personal_root?(id)
    end

    def title
      Array(@data["title"]).map { |t| t["plain_text"] }.join
    end

    private

    def sanitized_title
      cleaned = title.strip.gsub(Page::INVALID_FILENAME_CHARS, "_")
      return "Untitled" if cleaned.empty?
      cleaned
    end
  end
end
