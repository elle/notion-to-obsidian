module NotionToObsidian
  class Config
    DEFAULT_PATH = "personal_pages.yml".freeze

    def initialize(path = DEFAULT_PATH)
      @data = YAML.load_file(path)
    end

    def personal_ids
      @personal_ids ||= entries.select { |e| e["personal"] }.map { |e| e["id"] }.to_set
    end

    def personal_root?(id)
      personal_ids.include?(id)
    end

    private

    def entries
      (@data["pages"] || []) + (@data["databases"] || [])
    end
  end
end
