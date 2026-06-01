module NotionToObsidian
  class DatabaseRow < Page
    def database_id
      @data.dig("parent", "database_id")
    end

    def file_name
      sanitized_title
    end

    def properties
      @data["properties"] || {}
    end
  end
end
