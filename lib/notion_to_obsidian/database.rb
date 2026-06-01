module NotionToObsidian
  class Database
    PERSONAL_PREFIX = "elle-".freeze

    def initialize(data, config: nil)
      @data = data
      @config = config
    end

    def folder_name
      if personal?
        "#{PERSONAL_PREFIX}#{sanitized_title}"
      else
        sanitized_title
      end
    end

    def id
      @data["id"]
    end

    def parent_type
      @data.dig("parent", "type")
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
      title.strip.gsub(Page::INVALID_FILENAME_CHARS, "_")
    end
  end
end
