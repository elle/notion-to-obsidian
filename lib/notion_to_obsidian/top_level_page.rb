module NotionToObsidian
  class TopLevelPage < Page
    PERSONAL_PREFIX = "personal-".freeze

    def initialize(data, config: nil)
      super(data)
      @config = config
    end

    def folder_name
      path_segment
    end

    def path_segment
      return sanitized_title unless personal?
      "#{PERSONAL_PREFIX}#{sanitized_title}"
    end

    def personal?
      return false if @config.nil?
      @config.personal_root?(id)
    end
  end
end
