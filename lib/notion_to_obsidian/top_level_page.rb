module NotionToObsidian
  class TopLevelPage < Page
    PERSONAL_PREFIX = "elle-".freeze

    def initialize(data, config: nil)
      super(data)
      @config = config
    end

    def folder_name
      if personal?
        "#{PERSONAL_PREFIX}#{sanitized_title}"
      else
        sanitized_title
      end
    end

    def personal?
      return false if @config.nil?
      @config.personal_root?(id)
    end
  end
end
